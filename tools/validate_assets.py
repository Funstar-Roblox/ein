import argparse
from pathlib import Path
from PIL import Image

EXPECTED = {
    "promotion/experience-icon.png": (512, 512),
    "promotion/thumbnail-main.png": (1920, 1080),
    "promotion/thumbnail-progression.png": (1920, 1080),
    "promotion/thumbnail-friends.png": (1920, 1080),
    "promotion/thumbnail-shop.png": (1920, 1080),
    "game-passes/double-money.png": (512, 512),
    "game-passes/vip-tag.png": (512, 512),
    "game-passes/exclusive-items.png": (512, 512),
    "banners/banner-main.png": (1920, 1080),
    "banners/banner-attractions.png": (1920, 1080),
    "banners/banner-friends.png": (1920, 1080),
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1] / "assets")
    args = parser.parse_args()

    for relative, expected_size in EXPECTED.items():
        path = args.root / relative
        assert path.is_file(), f"Missing asset: {path}"
        assert path.stat().st_size > 10000, f"Asset is unexpectedly small: {path}"
        with Image.open(path) as image:
            assert image.format == "PNG", f"Not a PNG: {path}"
            assert image.size == expected_size, f"Wrong size for {path}: {image.size}"
            if expected_size == (1920, 1080):
                assert path.stat().st_size < 3 * 1024 * 1024, f"16:9 image exceeds 3 MB: {path}"
            image.verify()
        with Image.open(path) as image:
            assert image.mode in {"RGB", "RGBA"}, f"Unsupported color mode for {path}: {image.mode}"
        print(f"Validated {relative} {expected_size[0]}x{expected_size[1]}")

    license_path = args.root / "fonts/OFL.txt"
    if license_path.exists():
        assert "SIL OPEN FONT LICENSE" in license_path.read_text(), "Missing Montserrat OFL license"
        assert (args.root / "fonts/Montserrat.ttf").stat().st_size > 100000, "Missing Montserrat font"

    print(f"Validated {len(EXPECTED)} promotional assets")


if __name__ == "__main__":
    main()
