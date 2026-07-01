# PicUploader

一个自用的 macOS 菜单栏上传工具。把文件拖到菜单栏弹窗，或复制文件/图片后在弹窗里按 `⌘V`，自动上传到七牛云，并把 CDN 地址复制到剪贴板。

项目目标是克制、够用、原生：只做个人上传工具需要的核心流程，不做多图床、历史记录、图像处理、快捷键系统或复杂日志。

## 功能

- 原生 macOS 菜单栏应用
- 拖拽文件上传到七牛云
- 在弹窗中按 `⌘V` 粘贴上传
  - 支持 Finder 中复制的本地文件
  - 支持剪贴板中的图片数据，会临时转为 PNG 上传
- 上传成功后自动复制 CDN URL
- 多文件上传后复制多行 URL
- 自动生成安全对象名，避免中文、空格、重名覆盖等问题
- Secret Key 存入 macOS Keychain
- 其它配置存入 UserDefaults
- 支持登录时自动启动

## 系统要求

- macOS 13 或更新版本
- Swift 5.10 或更新版本，用于开发构建

## 快速运行

当前目录已经包含打包好的 App：

```bash
open /Users/guoli/Projects/pic/PicUploader.app
```

如果之前运行过旧版本，可以先关闭再打开：

```bash
pkill PicUploader
open /Users/guoli/Projects/pic/PicUploader.app
```

运行后不会出现在 Dock。请看屏幕右上角菜单栏，应出现 `Pic`。

## 使用方式

### 1. 配置七牛云

点击菜单栏里的 `Pic`，打开弹窗，进入「设置」。

需要填写：

- Access Key
- Secret Key
- Bucket
- 上传节点，默认可用：`https://up.qiniup.com`
- CDN 域名，例如：`https://cdn.example.com`
- 对象路径前缀，可选，例如：`uploads`

Secret Key 保存后不会明文展示。

### 2. 拖拽上传

把文件拖到弹窗里的虚线区域。上传成功后，CDN URL 会自动复制到剪贴板。

### 3. 粘贴上传

先在本地复制文件或图片，然后打开 PicUploader 弹窗，按：

```text
Command + V
```

支持：

- Finder 中复制的一个或多个文件
- 剪贴板中的图片数据

如果剪贴板只有文本，会提示没有可上传内容。

### 4. 多文件上传

一次拖入或粘贴多个文件时，会顺序上传。成功后剪贴板内容是一行一个 URL：

```text
https://cdn.example.com/uploads/2026/07/01/093530-a1b2c3d4.png
https://cdn.example.com/uploads/2026/07/01/093531-e5f6g7h8.jpg
```

### 5. 登录时自动启动

在设置页打开「登录时自动启动」。

这个功能使用 macOS 原生登录项接口。建议从 `PicUploader.app` 运行后再开启，而不是从 `.build` 里的裸可执行文件运行。

## 对象名规则

默认不会保留原始文件名，只保留扩展名。

对象名格式：

```text
<前缀>/<yyyy>/<MM>/<dd>/<HHmmss>-<随机8位>.<扩展名>
```

示例：

```text
uploads/2026/07/01/093530-a1b2c3d4.png
```

这样可以减少：

- 中文路径编码问题
- 空格和特殊字符问题
- 文件名泄露
- 重名覆盖

## 开发

### 构建 Debug

```bash
swift build
```

### 运行测试

```bash
swift test
```

### 构建 Release

```bash
swift build -c release
```

### 重新打包 App

```bash
swift build -c release
cp .build/release/PicUploader PicUploader.app/Contents/MacOS/PicUploader
chmod +x PicUploader.app/Contents/MacOS/PicUploader
```

## 项目结构

```text
Package.swift
Sources/
  PicUploader/
    PicUploaderMain.swift
    AppDelegate.swift
    Services/
      LaunchAtLoginService.swift
    Views/
      DropZoneView.swift
      MenuBarPopoverView.swift
      PasteShortcutView.swift
      SettingsView.swift
  PicUploaderCore/
    Models/
      QiniuConfig.swift
      UploadItem.swift
    Services/
      ClipboardService.swift
      ConfigStore.swift
      KeychainStore.swift
      ObjectKeyGenerator.swift
      PasteboardImportService.swift
      QiniuTokenSigner.swift
      QiniuUploadService.swift
      UploadError.swift
    ViewModels/
      UploadViewModel.swift
Tests/
  PicUploaderTests/
```

## 设计取舍

这个工具是个人自用版本，所以刻意不做这些功能：

- 多图床
- 上传历史
- 图像压缩、裁剪、转格式
- Markdown/HTML/BBCode 链接格式
- 全局快捷键
- 通知中心配置
- 日志页面
- 自动更新

后续如果真的需要，可以按实际使用痛点逐个加，不提前做大而全。
