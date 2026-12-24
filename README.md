# SpotiLyrics

**A fullscreen lyrics mode for Spotify on macOS.**

SpotiLyrics follows whatever is playing in the Spotify desktop app and shows its lyrics in time with the music, over a slowly moving background made from the album art.

<p align="center">
  <img src="./assets/demo.gif" width="700">
</p>

## Features

- Fullscreen lyrics with the current line in focus and nearby lines scaled down and blurred
- Word-by-word karaoke highlighting with a soft sweep, lift and glow, when word timings exist
- Line-by-line sync or plain text as a fallback
- Click a synced line to jump to it
- Playback controls and a progress bar
- Menu bar app with no Dock icon
- Debug panel showing which lyrics record was picked and why

## Requirements

- macOS 14 or later (the animated word sweep needs macOS 15; on macOS 14 words light up one at a time)
- The Spotify desktop app

## Installation

1. Download `SpotiLyrics.zip` from the latest release.
2. Unzip it and move `SpotiLyrics.app` to **Applications**.
3. Open it. The app is not signed by Apple, so macOS will block it the first time.
4. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**. On macOS 14 you can instead right-click the app and choose **Open**.
5. When macOS asks to let SpotiLyrics control Spotify, allow it.

If you declined, enable it in **System Settings → Privacy & Security → Automation**.

## Usage

Start a track in Spotify. SpotiLyrics opens in fullscreen. Its menu bar icon (♪) lets you show the window, toggle fullscreen, turn on debug mode or quit.

| Shortcut | Action |
|---|---|
| Space | Play / pause |
| ⌃⌘F | Toggle fullscreen |
| Esc | Leave fullscreen |
| ⌘D | Debug panel |
| ⌘W | Close window |
| ⌘Q | Quit |

Fullscreen here means the window covers the whole display, including the menu bar and Dock. It does not create a separate Space.

## Where the lyrics come from

Lyrics are fetched from [LRCLIB](https://lrclib.net), a free community database. SpotiLyrics sends it the track title, artist, album and duration.

Among the versions whose duration is within 8 seconds of your track, it prefers timed lyrics over plain text and picks the most complete one. If a word-synced version is at least 95% as long as the longest, it wins.

Coverage and accuracy depend on LRCLIB contributors. Many tracks have no word timings.

## Troubleshooting

- **No lyrics:** the track may not be in LRCLIB.
- **No word highlighting:** open the debug panel and check `wordSynced`.
- **Lyrics drift:** the chosen version may come from a different edit of the track.

## Disclaimer

SpotiLyrics is an unofficial project and is not affiliated with or endorsed by Spotify. Lyrics belong to their respective rights holders.
