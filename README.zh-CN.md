<p align="center">
  <img src="Resources/AppIcon.png" alt="iTermHere 图标" width="160">
</p>

<h1 align="center">iTermHere</h1>

<p align="center">
  放在 Finder 工具栏上的 macOS 小按钮：点一下，就在对应文件夹打开 iTerm。
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.0.12-blue" alt="版本 1.0.12">
  <img src="https://img.shields.io/badge/macOS-13%2B-blue" alt="macOS 13+">
  <img src="https://img.shields.io/badge/iTerm2-3%2B-blue" alt="iTerm2 3+">
  <img src="https://img.shields.io/badge/AppleScript-brightgreen" alt="AppleScript">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-personal%20use-lightgrey" alt="个人使用许可"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>简体中文</b>
</p>

---

## Why

- **简单直接。** iTermHere 只做一件事：从 Finder 打开 iTerm，并进入对应目录。
- **不依赖额外扩展。** 它是普通 App，拖到 Finder 工具栏即可使用。
- **源码短，行为可见。** 应用逻辑集中在一份很短的 AppleScript 里，可以直接读出它做什么。

## 功能

在 Finder 中打开 iTerm，并定位到对应目录。适合放到 Finder 工具栏里，点一下就能进入。

- 未选中任何项目时，进入当前 Finder 窗口的文件夹。
- 选中文件夹时，进入该文件夹。
- 选中文件时，进入该文件所在的文件夹。
- 选中 `.app` 时，进入该应用包内部。
- 同时选中多项时，如果它们解析到同一目录，就进入该目录；否则回退到当前窗口文件夹。
- 别名和符号链接会先跟随到目标，再按上面的文件夹或文件规则处理。
- 如果当前没有打开的 Finder 窗口，或窗口是「最近使用」、搜索、标签等没有真实目录的视图，并且没有可用的选中项，会使用桌面文件夹。

## 工作原理

```mermaid
%%{init: {"themeVariables": {"fontSize": "13px"}, "flowchart": {"rankSpacing": 8, "nodeSpacing": 8, "diagramPadding": 0, "padding": 2}}}%%
flowchart LR
    subgraph resolve [解析目录]
      direction TB
      subgraph r1 [ ]
        direction LR
        clickNode[点击 iTermHere] --> readSel[读取 Finder 选中项] --> hasSel{"有选中项?"}
      end
      subgraph r2 [ ]
        direction LR
        resolveEach[逐项解析选中项] --> followAlias["最多跟随<br/>20 层别名"] --> aliasOk{"别名已解析?"}
      end
      subgraph r3 [ ]
        direction LR
        realpathNode["用 realpath<br/>解析"] --> pathOk{"路径已解析?"} --> isDir{"是目录?"}
      end
      subgraph r4 [ ]
        direction LR
        isDir2{"是目录?"}
        isDir2 -- 是 --> useDir[使用该目录]
        isDir2 -- 否 --> useParent[使用父目录]
        useDir --> sameDir{"同一目录?"}
        useParent --> sameDir
        sameDir -- 否 --> fallback[回退目录]
      end
      r1 --> r2 --> r3 --> r4
    end

    subgraph open [打开 iTerm]
      direction TB
      subgraph o1 [ ]
        direction LR
        targetDir[目标目录] --> itermRunning{"iTerm<br/>已在运行?"}
      end
      subgraph o2 [ ]
        direction LR
        itermRunning2{"iTerm<br/>已在运行?"}
        itermRunning2 -- 是 --> newWin[新建窗口]
        itermRunning2 -- 否 --> waitStart[等待启动窗口]
      end
      subgraph o3 [ ]
        direction LR
        waitStart2[等待启动窗口] --> appeared{"窗口已出现?"}
        appeared -- 是 --> reuseWin[复用启动窗口]
        appeared -- 否 --> newWin2[新建窗口]
      end
      subgraph o4 [ ]
        direction LR
        waitSess[等待 session] --> cdQuoted["写入带 quoted form<br/>的 cd"] --> activateEnd[激活 iTerm]
      end
      o1 --> o2 --> o3 --> o4
    end

    resolve --> open
```

- 解析出的路径会用 `quoted form` 写入 iTerm，因此空格和特殊字符能保持原样。
- 任一选中项无法解析，或多项落到不同目录时，脚本会回退：前台 Finder 窗口有真实目录时用该窗口目录，否则使用桌面。

## 环境要求

- macOS 13+
- [iTerm2](https://iterm2.com/) 3+
- 构建时需要系统自带的 `osacompile`
- 使用 Swift 脚本重新生成图标时，还需要 `swift`、`iconutil` 和 Xcode Command Line Tools

## 构建

```bash
./build
```

默认会在当前版本号上增加修订号，例如 `1.0.7` 变为 `1.0.8`。也可以指定版本：

```bash
./build --version 1.1.0
```

构建结果位于 `dist/iTermHere.app`。

`./build` 会：

1. 编译 `iTermHere.applescript`
2. 写入版本号、Bundle ID，以及已提交的 `Resources/AppIcon.icns`
3. 使用本地临时签名（`codesign --sign -`）

`./build` 使用现成的 `Resources/AppIcon.icns`，不会运行 Swift 图标脚本。

如果只更换 App 图标，替换 `Resources/AppIcon.icns` 为另一个 macOS `.icns` 文件，然后运行 `./build`。不需要替换 `Resources/AppIcon.png`。这张 PNG 只用于 README 预览，可以保持原样。

如果要用本仓库的 Swift 脚本制作图标：

1. 编辑 `Resources/render_icon.swift`
2. 运行 `./updateicon`
3. 运行 `./build`

`./updateicon` 会调用 `Resources/render_icon.swift`，写出 `Resources/AppIcon.icns`，并同时更新 `Resources/AppIcon.png`。

## 下载

从 [GitHub Releases](https://github.com/HowieFenng/iTermHere/releases) 下载 `iTermHere.zip`，然后解压。

下载的 App 使用本地临时签名，未经公证。第一次打开时，macOS 可能会拦截。请右键点击 `iTermHere.app`，选择 **打开**，然后确认。也可以在 **系统设置 > 隐私与安全性** 中允许打开。

## 安装

```bash
./install
```

会把最新构建的 App 安装到 `~/Applications/iTermHere.app`。

## 放到 Finder 工具栏

1. 用 `./build` 和 `./install` 安装，或解压 GitHub Release 下载包后把 `iTermHere.app` 复制到 `~/Applications`
2. 打开任意 Finder 窗口
3. 选择 **显示 > 自定工具栏…**
4. 把 `~/Applications/iTermHere.app` 拖到工具栏
5. 点击工具栏中的 iTermHere，即可按当前选中项或当前文件夹打开 iTerm

第一次运行时，macOS 可能会询问是否允许控制 Finder 和 iTerm，需要选择允许。

## 发布

维护者可以用下面的命令发布 GitHub Release：

```bash
./release
```

`./release` 会按当前 `VERSION` 重新构建，打包 `dist/iTermHere.zip`，根据 git commit 标题生成说明，并打开编辑器供修改。然后创建 tag `v$VERSION`，把 zip 作为 GitHub Release 附件上传。发布说明只保留在 GitHub Release 页面。

如果只想预览构建、zip 和说明，而不创建 tag 或 Release：

```bash
./release --dry-run
```

真正发布前需要安装 [GitHub CLI](https://cli.github.com/)（`gh`），并执行 `gh auth login` 完成登录。如果没有设置 `EDITOR`，说明编辑器默认使用 `vi`。

## 项目结构

```text
.
├── iTermHere.applescript    # App 源码
├── Resources/
│   ├── render_icon.swift    # 开发时绘制 App 图标的脚本
│   ├── AppIcon.png          # 1024 预览图
│   └── AppIcon.icns         # App 图标
├── build                    # 构建脚本
├── updateicon               # 用 render_icon.swift 重新生成图标
├── install                  # 安装到 ~/Applications
├── release                  # 打包并发布 GitHub Release
├── VERSION                  # 当前版本号
├── README.md                # 英文说明
├── README.zh-CN.md          # 中文说明
└── LICENSE                  # 许可协议
```

## 给其他开发者

- Bundle ID 是 `com.itermhere.app`，这是 App 标识，不是签名证书。
- 本地构建使用临时签名，不需要原作者的 Apple 开发者账号。
- 如果要修改后作为自己的 App 分发，请改成你自己的 Bundle ID，避免和本项目冲突。
- 分发或修改本项目时，必须遵守 [LICENSE](LICENSE)。

## 许可

本项目允许免费学习和个人使用，不允许用于开发商业产品或提供收费服务。详见 [LICENSE](LICENSE)。
