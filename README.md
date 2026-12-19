<p align="center">
  <img src="Resources/AppIcon.png" alt="iTermHere icon" width="160">
</p>

<h1 align="center">iTermHere</h1>

<p align="center">
  A Finder toolbar button for macOS: click it to open iTerm in the matching folder.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.0.12-blue" alt="Version 1.0.12">
  <img src="https://img.shields.io/badge/macOS-13%2B-blue" alt="macOS 13+">
  <img src="https://img.shields.io/badge/iTerm2-3%2B-blue" alt="iTerm2 3+">
  <img src="https://img.shields.io/badge/AppleScript-brightgreen" alt="AppleScript">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-personal%20use-lightgrey" alt="Personal-use license"></a>
</p>

<p align="center">
  <b>English</b> · <a href="README.zh-CN.md">简体中文</a>
</p>

---

## Why

- **Simple and focused.** iTermHere does one job: open iTerm from Finder and jump to the matching directory.
- **No extra extensions.** It is a regular app. Drag it onto the Finder toolbar and use it.
- **Short source, visible behavior.** The app logic lives in a short AppleScript file, so you can read exactly what it does.

## Features

Open iTerm from Finder and jump to the matching directory. It is meant to live on the Finder toolbar, so one click takes you there.

- If nothing is selected, iTerm opens in the current Finder window folder.
- If a folder is selected, iTerm opens in that folder.
- If a file is selected, iTerm opens in the folder that contains the file.
- If an `.app` is selected, iTerm opens inside that app bundle.
- If multiple items are selected and they resolve to the same directory, iTerm opens there; otherwise it falls back to the current window folder.
- Aliases and symbolic links are followed to their targets first, then handled as a folder or file.
- If no Finder window is open, or the window is a view without a real folder such as Recents, Search, or Tags, and there is no usable selection, the Desktop folder is used.

## How it works

```mermaid
%%{init: {"themeVariables": {"fontSize": "13px"}, "flowchart": {"rankSpacing": 8, "nodeSpacing": 8, "diagramPadding": 0, "padding": 2}}}%%
flowchart LR
    subgraph resolve [Resolve folder]
      direction TB
      subgraph r1 [ ]
        direction LR
        clickNode[Click iTermHere] --> readSel["Read Finder<br/>selection"] --> hasSel{"Any items<br/>selected?"}
      end
      subgraph r2 [ ]
        direction LR
        resolveEach["Resolve each<br/>selected item"] --> followAlias["Follow aliases<br/>up to 20 times"] --> aliasOk{"Alias<br/>resolved?"}
      end
      subgraph r3 [ ]
        direction LR
        realpathNode["Resolve with<br/>realpath"] --> pathOk{"Path<br/>resolved?"} --> isDir{"Directory?"}
      end
      subgraph r4 [ ]
        direction LR
        isDir2{"Directory?"}
        isDir2 -- yes --> useDir["Use that<br/>directory"]
        isDir2 -- no --> useParent["Use parent<br/>directory"]
        useDir --> sameDir{"Same<br/>directory?"}
        useParent --> sameDir
        sameDir -- no --> fallback["Fallback<br/>folder"]
      end
      r1 --> r2 --> r3 --> r4
    end

    subgraph open [Open iTerm]
      direction TB
      subgraph o1 [ ]
        direction LR
        targetDir["Target<br/>directory"] --> itermRunning{"iTerm already<br/>running?"}
      end
      subgraph o2 [ ]
        direction LR
        itermRunning2{"iTerm already<br/>running?"}
        itermRunning2 -- yes --> newWin["Create a<br/>new window"]
        itermRunning2 -- no --> waitStart["Wait for<br/>startup window"]
      end
      subgraph o3 [ ]
        direction LR
        waitStart2["Wait for<br/>startup window"] --> appeared{"Window<br/>appeared?"}
        appeared -- yes --> reuseWin["Reuse startup<br/>window"]
        appeared -- no --> newWin2["Create a<br/>new window"]
      end
      subgraph o4 [ ]
        direction LR
        waitSess["Wait for<br/>session"] --> cdQuoted["Write cd with<br/>quoted path"] --> activateEnd[Activate iTerm]
      end
      o1 --> o2 --> o3 --> o4
    end

    resolve --> open
```

- The resolved path is written to iTerm with `quoted form`, so spaces and special characters stay intact.
- If any selected item cannot be resolved, or the items resolve to different directories, the script falls back to the front Finder window folder when that window has a real folder; otherwise it uses the Desktop.

## Requirements

- macOS 13+
- [iTerm2](https://iterm2.com/) 3+
- Building uses the system tool `osacompile`
- Regenerating the icon with the Swift script also needs `swift`, `iconutil`, and Xcode Command Line Tools

## Build

```bash
./build
```

By default, the patch version is incremented, for example from `1.0.7` to `1.0.8`. You can also set a version explicitly:

```bash
./build --version 1.1.0
```

The built app is written to `dist/iTermHere.app`.

`./build` will:

1. Compile `iTermHere.applescript`
2. Write the version, bundle ID, and the committed `Resources/AppIcon.icns`
3. Apply a local ad-hoc signature (`codesign --sign -`)

`./build` uses the existing `Resources/AppIcon.icns` and does not run the Swift icon script.

To change only the app icon, replace `Resources/AppIcon.icns` with another macOS `.icns` file, then run `./build`. You do not need to replace `Resources/AppIcon.png`. That PNG is only the README preview, so it can stay unchanged.

To create the icon with this repository's Swift script:

1. Edit `Resources/render_icon.swift`
2. Run `./updateicon`
3. Run `./build`

`./updateicon` calls `Resources/render_icon.swift`, writes `Resources/AppIcon.icns`, and also updates `Resources/AppIcon.png`.

## Download

Download `iTermHere.zip` from [GitHub Releases](https://github.com/HowieFenng/iTermHere/releases), then unzip it.

The downloaded app uses a local ad-hoc signature and is not notarized. On first launch, macOS may block it. Right-click `iTermHere.app`, choose **Open**, then confirm. You can also allow it in **System Settings > Privacy & Security**.

## Install

```bash
./install
```

This installs the latest build to `~/Applications/iTermHere.app`.

## Add to the Finder toolbar

1. Install the app with `./build` and `./install`, or unzip a GitHub Release download and copy `iTermHere.app` to `~/Applications`
2. Open any Finder window
3. Choose **View > Customize Toolbar…**
4. Drag `~/Applications/iTermHere.app` onto the toolbar
5. Click iTermHere in the toolbar to open iTerm in the selected item or current folder

On first launch, macOS may ask for permission to control Finder and iTerm. Allow both.

## Release

Maintainers publish a GitHub Release with:

```bash
./release
```

`./release` rebuilds the current `VERSION`, packages `dist/iTermHere.zip`, generates notes from git commit subjects, and opens an editor so you can revise them. It then creates tag `v$VERSION` and uploads the zip as a GitHub Release asset. Release notes stay on the GitHub Release page.

To preview the build, zip, and notes without creating a tag or Release:

```bash
./release --dry-run
```

Publishing requires [GitHub CLI](https://cli.github.com/) (`gh`) installed and authenticated with `gh auth login`. If `EDITOR` is unset, the notes editor defaults to `vi`.

## Project layout

```text
.
├── iTermHere.applescript    # App source
├── Resources/
│   ├── render_icon.swift    # Local script for drawing app icons
│   ├── AppIcon.png          # 1024 preview
│   └── AppIcon.icns         # App icon
├── build                    # Build script
├── updateicon               # Regenerate icons from render_icon.swift
├── install                  # Install to ~/Applications
├── release                  # Package and publish a GitHub Release
├── VERSION                  # Current version
├── README.md                # English README
├── README.zh-CN.md          # Chinese README
└── LICENSE                  # License
```

## For other developers

- The bundle ID is `com.itermhere.app`. This is an app identifier, not a signing certificate.
- Local builds use an ad-hoc signature. You do not need the original author's Apple Developer account.
- If you modify and distribute this as your own app, change the bundle ID to avoid colliding with this project.
- Any redistribution or modification must follow [LICENSE](LICENSE).

## License

This project may be studied and used personally for free. It may not be used to develop commercial products or to provide paid services. See [LICENSE](LICENSE).
