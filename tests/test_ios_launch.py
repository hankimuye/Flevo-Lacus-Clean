"""Check native launch layout and a failed update without an Xcode installation."""
from io import BytesIO
from pathlib import Path
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import export_ios as ios

TEMPLATE = b"""<document><viewController><view key="view" id="root">
<subviews><imageView image="SplashImage" contentMode="scaleAspectFit" id="title"
translatesAutoresizingMaskIntoConstraints="NO"/></subviews>
<constraints/></view></viewController><resources><image name="SplashImage"/></resources></document>"""


class LaunchTests(unittest.TestCase):
    def test_pinned_stripes_behind_unscaled_title(self):
        xml = ios.launch_storyboard(BytesIO(TEMPLATE))
        doc = ET.fromstring(xml)
        stripes, title = doc.findall(".//subviews/imageView")
        self.assertEqual((stripes.get("image"), stripes.get("contentMode")), (ios.STRIPES, "scaleToFill"))
        self.assertEqual(title.attrib, ET.fromstring(TEMPLATE).find(".//imageView").attrib)
        self.assertIsNotNone(doc.find(f"resources/image[@name='{ios.STRIPES}']"))
        edges = {c.get("firstAttribute") for c in doc.findall(".//constraint")
                 if c.get("firstItem") == stripes.get("id") and c.get("secondItem") == "root"
                 and c.get("firstAttribute") == c.get("secondAttribute")}
        self.assertEqual(edges, {"top", "bottom", "leading", "trailing"})
        self.assertIsNone(ios.launch_storyboard(BytesIO(xml)))
        with self.assertRaises(SystemExit):
            ios.launch_storyboard(BytesIO(TEMPLATE.replace(b"SplashImage", b"CustomLogo")))

    def test_rollback_on_missing_pack(self):
        with tempfile.TemporaryDirectory() as work:
            root = Path(work)
            story = root / "Launch Screen.storyboard"
            story.write_bytes(TEMPLATE)
            update = root / "new.storyboard"
            update.write_bytes(ios.launch_storyboard(story))
            asset = root / "Contents.json"
            asset.write_text("{}")
            changes = [(asset, root / "images" / asset.name), (update, story),
                       (root / "missing.pck", root / "FlevoLacus.pck")]
            with self.assertRaises(FileNotFoundError):
                ios.install_resources(changes, root / "previous")
            self.assertEqual(story.read_bytes(), TEMPLATE)
            self.assertFalse((root / "images" / asset.name).exists())


if __name__ == "__main__":
    unittest.main()
