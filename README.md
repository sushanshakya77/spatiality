<p align="center"><img src="docs/images/icon.png" width="128" alt="spatiality. icon: an S made of two ears, each with a dot of sound"></p>

<h1 align="center">spatiality.</h1>

<p align="center">
  Even with AirPods on a Mac, the Spotify app and many others play in plain stereo.<br>
  <b>spatiality. makes them spatial.</b>
</p>

<p align="center">
  <a href="https://spatiality.sushanshakya.com.np">Website</a> ·
  <a href="#install">Install</a> ·
  <a href="#how-to-use-it">How to use it</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="docs/TROUBLESHOOTING.md">Troubleshooting</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

<p align="center">
  <a href="https://github.com/sushanshakya77/spatiality/releases"><img src="https://img.shields.io/github/v/release/sushanshakya77/spatiality?label=release&color=0E4A56" alt="Latest release"></a>
  <a href="https://github.com/sushanshakya77/spatiality/releases"><img src="https://img.shields.io/github/downloads/sushanshakya77/spatiality/total?color=0E4A56" alt="Downloads"></a>
  <a href="https://github.com/sushanshakya77/spatiality/actions/workflows/ci.yml"><img src="https://github.com/sushanshakya77/spatiality/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI status"></a>
  <a href="#requirements"><img src="https://img.shields.io/badge/macOS-26%2B%20Apple%20silicon-black" alt="macOS 26 or later on Apple silicon"></a>
  <a href="LICENSE.md"><img src="https://img.shields.io/badge/license-Apache--2.0-FF6A3D" alt="Apache License 2.0"></a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/panel-dark.png">
    <img src="docs/images/panel-light.png" width="404" alt="The menu bar panel with the tiles Off, Fixed and Head Tracked, and Spotify playing as spatial audio">
  </picture>
</p>

## Why

macOS plays spatial audio on AirPods in Music, TV, Safari, Podcasts and QuickTime Player. The Spotify app, Chrome, Firefox and many others bring their own player and stay in plain stereo. spatiality. takes that stereo and turns it into spatial audio.

| On a Mac with | You get |
|---|---|
| AirPods or Beats that support it | Off, Fixed and Head Tracked, in the panel and in Control Center |
| Other headphones | Off and Fixed, in the panel |
| Speakers | Your sound, unchanged |

It is a Mac app. It does not run on an iPhone, iPad, PC or Intel Mac.

## What it does

- **Almost any Mac app.** Turns the ordinary stereo of Spotify, YouTube in Chrome and other music apps, browsers and players into spatial audio on your headphones.
- **Head tracking.** The sound stays in place when you turn your head. It needs AirPods or Beats that support it.
- **Off, Fixed or Head Tracked.** Choose it in the menu bar panel. The mode also appears under Sound in Control Center, and both places stay in step.
- **A switch for each app.** Turn single apps off. Calls, audio production apps and apps that already play spatial audio are left alone by themselves.
- **Short delay.** Videos stay in sync.
- **Out of the way.** On the speakers of your Mac or display it does nothing, and when nothing plays it lets go of your headphones.

## Install

### Homebrew

```sh
brew install --cask sushanshakya77/tap/spatiality
```

The cask removes the mark that macOS puts on downloads, so the app opens without the warning described below. If you would rather see that warning, use the disk image.

### Disk image

1. Download [Spatiality.dmg](https://github.com/sushanshakya77/spatiality/releases/latest/download/Spatiality.dmg) and drag the app to Applications.
2. Open it. macOS says it could not verify the app. Click **Done**.
3. Open **System Settings > Privacy & Security**, scroll down and click **Open Anyway** next to Spatiality.

You do this once. macOS warns because the app is not notarized, which needs a paid Apple developer account. Every release comes with a SHA-256 checksum, and you can [build it yourself](#build-from-source).

### First start

macOS asks for two permissions:

- **System audio recording**, to receive the sound of other apps. Without it, everything keeps playing normally.
- **Motion**, only for Head Tracked.

## Requirements

- A Mac with Apple silicon (M1 or later) and macOS 26 or later
- Any headphones for Off and Fixed. Head tracking and the Control Center menu need AirPods or Beats that support them

Tested on macOS 27.0 with AirPods Pro. Other headphones should work but have not been tried yet, so reports about them and about other macOS versions are very welcome.

## How to use it

Click the **S** in the menu bar and choose a tile:

| Mode | Sound |
|---|---|
| **Off** | The original stereo |
| **Fixed** | Around you, and moves with your head |
| **Head Tracked** | Around you, and stays in place when you turn |

You can choose the same modes in Control Center under Sound while something plays. Recenter, Open at Login and Quit are in the **•••** menu.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/unavailable-dark.png">
    <img src="docs/images/unavailable-light.png" width="404" alt="The panel on speakers: it asks for headphones and shows the tiles as not available">
  </picture>
</p>

## Privacy

The sound is processed on your Mac while it plays. Nothing is recorded or stored, and the app has no network code, no account and no analytics.

## Good to know

- The Control Center menu uses **undocumented macOS features**. A macOS update can break it. The tiles in the panel should then still work.
- It makes spatial audio from stereo. It does not unlock Dolby Atmos in apps that lack it.
- Do not run it together with a similar app. Both would process the same sound.
- There are no automatic updates. Use `brew upgrade`, or watch the releases of this repository.

## Build from source

You need Xcode 26 or later.

```sh
git clone https://github.com/sushanshakya77/spatiality.git
cd spatiality
./scripts/test.sh
./scripts/build.sh install
```

`install` puts the app in Applications and opens it. Without it, the app is in `build/`. No Apple developer account is needed. [CONTRIBUTING.md](CONTRIBUTING.md) has the details.

## Contributing

Bug reports, ideas and pull requests are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md). Please report security problems [in private](SECURITY.md).

## License

[Apache License 2.0](LICENSE.md). [NOTICE](NOTICE) lists what was changed.

spatiality. is an independent project, not affiliated with or endorsed by Apple, Spotify or Google. AirPods, Beats, Mac and macOS are trademarks of Apple Inc.
