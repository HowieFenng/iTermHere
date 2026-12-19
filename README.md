# iTermHere

[中文](README.zh.md)

Open iTerm in the current Finder folder. It is meant to live on the Finder toolbar, so one click takes you to the current directory.

If no Finder window is open, the Desktop folder is used.

## Requirements

- macOS
- [iTerm2](https://iterm2.com/)
- Building uses the system tools `osacompile`, `iconutil`, and `swift`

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

1. Generate the app icon
2. Compile `iTermHere.applescript`
3. Write the version, bundle ID, and icon
4. Apply a local ad-hoc signature (`codesign --sign -`)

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
5. Click iTermHere in the toolbar to open iTerm in the current folder

On first launch, macOS may ask for permission to control Finder and iTerm. Allow both.

## Project layout

```text
.
├── iTermHere.applescript    # App source
├── Resources/
│   ├── render_icon.swift    # Icon drawing script
│   ├── AppIcon.png          # 1024 preview
│   └── AppIcon.icns         # App icon
├── build                    # Build script
├── install                  # Install to ~/Applications
├── VERSION                  # Current version
├── README.md                # Chinese README
├── README.en.md             # English README
└── LICENSE                  # License
```

## For other developers

- The bundle ID is `com.itermhere.app`. This is an app identifier, not a signing certificate.
- Local builds use an ad-hoc signature. You do not need the original author's Apple Developer account.
- If you modify and distribute this as your own app, change the bundle ID to avoid colliding with this project.
- Any redistribution or modification must follow [LICENSE](LICENSE).

## License

This project may be studied and used personally for free. It may not be used to develop commercial products or to provide paid services. See [LICENSE](LICENSE).
