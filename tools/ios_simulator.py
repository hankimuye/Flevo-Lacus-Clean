"""Smoke-test one new iPhone and one new iPad simulator, leaving existing devices alone."""
import argparse
import json
from pathlib import Path
import platform
import plistlib
import subprocess
import sys
import tempfile
import time
import uuid


def sim(*args, timeout=90, check=True):
    return subprocess.run(["xcrun", "simctl", *args], check=check, timeout=timeout,
                          text=True, stdout=subprocess.PIPE).stdout.strip()


def select_model(inventory, family):
    runtimes = [r for r in inventory["runtimes"]
                if r.get("isAvailable") and ".SimRuntime.iOS-" in r["identifier"]]
    for runtime in sorted(runtimes, key=lambda r: tuple(map(int, r["version"].split("."))), reverse=True):
        rid = runtime["identifier"]
        supported = runtime.get("supportedDeviceTypes") or []
        models = [d["identifier"] for d in supported if isinstance(d, dict) and d.get("identifier")]
        if not models:
            models = [d["deviceTypeIdentifier"] for d in inventory["devices"].get(rid, [])
                      if d.get("deviceTypeIdentifier") and d.get("isAvailable")]
        candidates = [m for m in models if m.split(".")[-1].startswith(family)]
        if candidates:
            preferred = ("iPhone-16", "iPhone-15", "iPad-A16", "iPad-Air", "iPad-Pro-11")
            return rid, next((m for m in candidates if m.split(".")[-1].startswith(preferred)), candidates[0])
    raise RuntimeError(f"No installed iOS runtime with a compatible {family} model.")


def capture(inventory, family, app, bundle, output):
    runtime, model = select_model(inventory, family)
    print(f"Testing {model} on {runtime}", flush=True)
    name = f"FlevoLacus-{family}-{uuid.uuid4().hex[:8]}"
    # Only ever point state-changing commands at this newly created UDID.
    udid = str(uuid.UUID(sim("create", name, model, runtime))).upper()
    try:
        sim("bootstatus", udid, "-b", timeout=240)
        sim("install", udid, app)
        log = output / f"{family}.log"
        with log.open("wb") as stream:
            # --console stays attached until the app exits. A launch failure
            # or crash therefore ends the child process before the screenshot.
            proc = subprocess.Popen(["xcrun", "simctl", "launch", "--console", udid, bundle],
                                    stdout=stream, stderr=subprocess.STDOUT)
            try:
                start = time.monotonic()
                while proc.poll() is None and time.monotonic() - start < 35:
                    time.sleep(1)
                    if b"FLEVO_IOS_READY" in log.read_bytes():
                        time.sleep(3)
                        break
                sim("io", udid, "screenshot", output / f"{family}.png")
                if proc.poll() is not None:
                    raise RuntimeError(f"{family} exited early. See {log.name}.")
                ready = b"FLEVO_IOS_READY" in log.read_bytes()
                print(f"{family}: alive for {time.monotonic()-start:.1f}s, first draw marker={ready}")
                if not ready:
                    raise RuntimeError(f"{family} failed to display the viewer. See {log.name}.")
            finally:
                if proc.poll() is None:
                    proc.terminate()
                    try:
                        proc.wait(timeout=10)
                    except subprocess.TimeoutExpired:
                        proc.kill()
                        proc.wait()
    finally:
        try:
            sim("shutdown", udid, check=False)
        finally:
            sim("delete", udid)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if sys.platform != "darwin" or platform.machine() != "arm64":
        parser.error("Use an Apple Silicon Mac with Xcode and an installed iOS Simulator runtime.")
    info = plistlib.loads((args.app / "Info.plist").read_bytes())
    if info.get("DTPlatformName") != "iphonesimulator":
        parser.error("Pass the Release-iphonesimulator app.")
    args.output.mkdir(parents=True, exist_ok=True)
    inventory = json.loads(sim("list", "--json"))
    failures = []
    with tempfile.TemporaryDirectory() as tmp:
        # Give only this disposable copy a local ad-hoc signature. No Apple ID,
        # developer certificate or provisioning profile is used.
        app = Path(tmp) / args.app.name
        subprocess.run(["ditto", args.app, app], check=True)
        subprocess.run(["codesign", "--force", "--sign", "-", "--timestamp=none", app], check=True)
        for family in ("iPhone", "iPad"):
            try:
                capture(inventory, family, app, info["CFBundleIdentifier"], args.output.resolve())
            except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
                print(f"{family}: {exc}", file=sys.stderr)
                failures.append(family)
    if failures:
        raise SystemExit("Failed simulator checks: " + ", ".join(failures))


if __name__ == "__main__":
    main()
