# ncm2mp3

Finder Quick Action for converting selected NetEase Cloud Music `.ncm` files to `.mp3`.

## Install

```bash
./install.sh
```

The installer creates:

- `~/Library/Services/NCM to MP3.workflow`
- `~/Library/Application Support/lovstudio/ncm-to-mp3/venv`
- `~/Library/Application Support/lovstudio/ncm-to-mp3/ncm2mp3.py`

It uses Python 3.12/3.11, `ncmdump-py`, and `ffmpeg`. If Homebrew is available, missing Python 3.12 or ffmpeg can be installed automatically.

## Use

In Finder, select one or more `.ncm` files, then choose `Quick Actions` or `Services` -> `NCM to MP3`.

Converted files are written next to the source files with the same base name and `.mp3` suffix.

Logs are written to:

```text
~/Library/Logs/lovstudio/ncm-to-mp3.log
```

