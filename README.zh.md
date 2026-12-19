# iTermHere

[English](README.md)

在 Finder 当前文件夹中打开 iTerm。适合放到 Finder 工具栏里，点一下就能进入当前目录。

如果当前没有打开的 Finder 窗口，会使用桌面文件夹。

## 环境要求

- macOS
- [iTerm2](https://iterm2.com/)
- 构建时需要系统自带的 `osacompile`、`iconutil`、`swift`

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

1. 生成 App 图标
2. 编译 `iTermHere.applescript`
3. 写入版本号、Bundle ID 和图标
4. 使用本地临时签名（`codesign --sign -`）

## 安装

```bash
./install
```

会把最新构建的 App 安装到 `~/Applications/iTermHere.app`。

## 放到 Finder 工具栏

1. 先完成 `./build` 和 `./install`
2. 打开任意 Finder 窗口
3. 选择 **显示 > 自定工具栏…**
4. 把 `~/Applications/iTermHere.app` 拖到工具栏
5. 点击工具栏中的 iTermHere，即可在当前文件夹打开 iTerm

第一次运行时，macOS 可能会询问是否允许控制 Finder 和 iTerm，需要选择允许。

## 项目结构

```text
.
├── iTermHere.applescript    # App 源码
├── Resources/
│   ├── render_icon.swift    # 图标绘制脚本
│   ├── AppIcon.png          # 1024 预览图
│   └── AppIcon.icns         # App 图标
├── build                    # 构建脚本
├── install                  # 安装到 ~/Applications
├── VERSION                  # 当前版本号
├── README.md                # 中文说明
├── README.en.md             # English README
└── LICENSE                  # 许可协议
```

## 给其他开发者

- Bundle ID 是 `com.itermhere.app`，这是 App 标识，不是签名证书。
- 本地构建使用临时签名，不需要原作者的 Apple 开发者账号。
- 如果要修改后作为自己的 App 分发，请改成你自己的 Bundle ID，避免和本项目冲突。
- 分发或修改本项目时，必须遵守 [LICENSE](LICENSE)。

## 许可

本项目允许免费学习和个人使用，不允许用于开发商业产品或提供收费服务。详见 [LICENSE](LICENSE)。
