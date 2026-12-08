#!/usr/bin/env python3
"""把插画 PNG 导入素材库。用法: python3 tools/import_art.py <放有 PNG 的文件夹>
文件名必须是 fool_line.png / fool_color.png / card_back.png 这种格式。"""
import json, shutil, sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent / "Sources/Assets.xcassets"
src = Path(sys.argv[1]).expanduser() if len(sys.argv) > 1 else None
if not src or not src.is_dir():
    sys.exit("用法: python3 tools/import_art.py <PNG 文件夹>")

done, skipped = [], []
for png in sorted(src.glob("*.png")):
    target = root / f"{png.stem}.imageset"
    if not target.is_dir():
        skipped.append(png.name)
        continue
    for old in target.glob("*.png"):
        old.unlink()
    shutil.copy(png, target / png.name)
    contents = {"images": [{"idiom": "universal", "filename": png.name}],
                "info": {"version": 1, "author": "xcode"}}
    (target / "Contents.json").write_text(json.dumps(contents, indent=2))
    done.append(png.name)

print(f"已导入 {len(done)} 张: {', '.join(done) or '-'}")
if skipped:
    print(f"名字不匹配，已跳过: {', '.join(skipped)}")
