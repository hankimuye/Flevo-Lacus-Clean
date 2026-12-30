"""Create an opt-in entry point alongside the ordinary Web 07A static build."""
from pathlib import Path
import sys

folder = Path(sys.argv[1])
page = (folder / "index.html").read_text(encoding="utf-8")
anchor = '<script src="index.js"></script>'
if page.count(anchor) != 1 or "flevoAsset" not in page:
    raise SystemExit("Expected a static build from tools/web_static.py")
meter = Path(__file__).with_name("web_meter.html").read_text(encoding="utf-8")
(folder / "meten.html").write_text(page.replace(anchor, meter + anchor), encoding="utf-8")
