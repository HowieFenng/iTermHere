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
flowchart TD
    clickNode[Click iTermHere] --> readSel[Read Finder selection]
    readSel --> hasSel{Any items selected?}
    hasSel -- no --> fallback[Fallback folder]
    hasSel -- yes --> resolveEach[Resolve each selected item]
    resolveEach --> followAlias[Follow aliases up to 20 times]
    followAlias --> aliasOk{Alias resolved?}
    aliasOk -- no --> fallback
    aliasOk -- yes --> realpathNode[Resolve with realpath]
    realpathNode --> pathOk{Path resolved?}
    pathOk -- no --> fallback
    pathOk -- yes --> isDir{Directory?}
    isDir -- yes --> useDir[Use that directory]
    isDir -- no --> useParent[Use parent directory]
    useDir --> sameDir{All items resolve to the same directory?}
    useParent --> sameDir
    sameDir -- no --> fallback
    sameDir -- yes --> targetDir[Use that directory]
    fallback --> hasWin{Front Finder window has a real folder?}
    hasWin -- yes --> winDir[Use window folder]
    hasWin -- no --> deskDir[Use Desktop]
    winDir --> targetDir
    deskDir --> targetDir
    targetDir --> itermRunning{iTerm already running?}
    itermRunning -- yes --> newWin[Create a new window]
    itermRunning -- no --> waitStart[Wait for startup window]
    waitStart --> appeared{Window appeared?}
    appeared -- yes --> reuseWin[Reuse startup window]
    appeared -- no --> newWin
    newWin --> waitSess[Wait for session]
    reuseWin --> waitSess
    waitSess --> cdQuoted["Write cd with quoted path"]
    cdQuoted --> activateEnd[Activate iTerm]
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

## Install

```bash
./install
```

This installs the latest build to `~/Applications/iTermHere.app`.

## Add to the Finder toolbar

1. Run `./build` and `./install`
2. Open any Finder window
3. Choose **View > Customize Toolbar…**
4. Drag `~/Applications/iTermHere.app` onto the toolbar
5. Click iTermHere in the toolbar to open iTerm in the selected item or current folder

On first launch, macOS may ask for permission to control Finder and iTerm. Allow both.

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
