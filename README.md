# MTS to MP4

A tiny drag-and-drop Mac app that turns camcorder `.MTS` / `.M2TS` (AVCHD) clips into `.mp4` files that play everywhere: QuickTime, iPhone, web, editors.

Drop files or a whole folder (an SD card's `PRIVATE/AVCHD` works too) onto the app, and you get an `.mp4` next to each original.

## Features

- **Lossless and fast.** The video is copied as-is, not re-encoded, so a clip converts in seconds with no quality loss. Only the audio is converted (AC-3 → AAC) so Apple devices can play it.
- **Drag and drop.** Drop files or folders on the icon, or double-click it to pick files. Folders are searched recursively.
- **Safe.** The originals are never touched, and an existing `.mp4` is never overwritten (you get `clip (1).mp4` instead).
- **Keeps the recording date.** Each `.mp4` gets the same modified date as its source clip, so it sorts correctly in Photos and Finder.
- **Fallback.** If a clip can't be copied directly, it is re-encoded with the Mac's hardware H.264 encoder (and deinterlaced).
- **HEVC aware.** HEVC clips are tagged `hvc1` so QuickTime will open them.

## Requirements

- macOS
- [ffmpeg](https://ffmpeg.org), installed with [Homebrew](https://brew.sh):

  ```bash
  brew install ffmpeg
  ```

## Build

```bash
git clone https://github.com/Par-python/mts-to-mp4.git
cd mts-to-mp4
./build.sh
```

This creates `MTS to MP4.app` in the project folder. Drag it to `/Applications` or your Dock.

## Usage

| Do this | Get this |
| --- | --- |
| Drop `.MTS` files on the app | An `.mp4` next to each one |
| Drop a folder on the app | Every `.MTS` / `.M2TS` inside it (and its subfolders) converted |
| Double-click the app | A file picker |

A progress bar shows while it works, and a dialog lists any clips that failed. The ffmpeg error log for the last run is at `/tmp/mts2mp4.log`.

### Command line

The converter is a plain shell script, so you can also run it directly:

```bash
./src/convert.sh "/path/to/00001.MTS"
```

## How it works

```
src/
├── app.applescript   # the app: drag-and-drop, file picker, progress, dialogs
└── convert.sh        # converts one file with ffmpeg; prints the output path
build.sh              # compiles the AppleScript into an .app and bundles convert.sh
```

For each clip, `convert.sh` runs:

```bash
ffmpeg -fflags +genpts -i in.MTS -map 0:v:0 -map 0:a? -map_metadata 0 \
       -c:v copy -c:a aac -b:a 192k -movflags +faststart out.mp4
```

If that fails, it re-encodes instead: `-vf yadif -c:v h264_videotoolbox -b:v 12M`.

## License

[MIT](LICENSE)
