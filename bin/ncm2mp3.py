#!/usr/bin/env python3
from __future__ import annotations

import argparse
import pathlib
import shutil
import subprocess
import sys
import tempfile
import traceback

from ncmdump import NeteaseCloudMusicFile


LOG_PATH = pathlib.Path.home() / "Library/Logs/lovstudio/ncm-to-mp3.log"


def log(message: str) -> None:
    LOG_PATH.parent.mkdir(parents=True, exist_ok=True)
    with LOG_PATH.open("a", encoding="utf-8") as handle:
        handle.write(message + "\n")


def convert_one(source: pathlib.Path, ffmpeg: pathlib.Path) -> pathlib.Path:
    target = source.with_suffix(".mp3")
    with tempfile.TemporaryDirectory(prefix="ncm-to-mp3-") as temp_dir:
        temp_base = pathlib.Path(temp_dir) / source.stem
        ncm_file = NeteaseCloudMusicFile(source).decrypt()
        decoded = pathlib.Path(ncm_file.dump_music(temp_base.with_suffix(".mp3")))

        if decoded.suffix.lower() == ".mp3":
            shutil.copyfile(decoded, target)
        else:
            subprocess.run(
                [
                    str(ffmpeg),
                    "-hide_banner",
                    "-loglevel",
                    "error",
                    "-y",
                    "-i",
                    str(decoded),
                    "-map_metadata",
                    "0",
                    "-id3v2_version",
                    "3",
                    "-codec:a",
                    "libmp3lame",
                    "-q:a",
                    "2",
                    str(target),
                ],
                check=True,
            )

    return target


def main() -> int:
    parser = argparse.ArgumentParser(description="Convert .ncm files to .mp3.")
    parser.add_argument("--ffmpeg", required=True, help="Absolute path to ffmpeg.")
    parser.add_argument("files", nargs="*", help="Files selected in Finder.")
    args = parser.parse_args()

    ffmpeg = pathlib.Path(args.ffmpeg)
    ok = 0
    failed = 0
    skipped = 0

    for raw_file in args.files:
        source = pathlib.Path(raw_file)
        if source.suffix.lower() != ".ncm":
            skipped += 1
            continue

        try:
            target = convert_one(source, ffmpeg)
            ok += 1
            log(f"OK: {source} -> {target}")
        except Exception:
            failed += 1
            log(f"FAILED: {source}")
            log(traceback.format_exc().rstrip())

    print(f"{ok} converted, {failed} failed, {skipped} skipped")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

