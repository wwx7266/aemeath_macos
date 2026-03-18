# Ameath macOS

`Ameath macOS` 是一个原生 macOS 桌宠项目。当前版本已经可以在桌面显示 Ameath 形象、播放内置 GIF 动画，并支持窗口拖拽。

## 当前状态

当前仓库完成的是第一阶段可运行原型，已具备：

- 原生 macOS App 工程，可直接在 Xcode 或命令行构建
- Ameath GIF 资源打包与播放
- 基础行为状态切换：`idle`、`wander`、`follow`、`rest`、`drag`
- 无边框悬浮桌宠窗口
- 拖拽跟手移动
- 基础设置持久化与位置保存
- 单元测试覆盖核心行为与资源加载逻辑

当前还没有完成：

- 菜单栏控制
- 设置界面
- 自动更新
- 签名、notarization 和正式发行流程

## 运行环境

- macOS 14+
- Xcode 17+

## 本地运行

### 方式一：使用 Xcode

1. 打开 `AmeathMacOS.xcodeproj`
2. 选择 `AmeathMacOS` scheme
3. 直接运行

### 方式二：使用命令行

```bash
xcodebuild -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' build
open ~/Library/Developer/Xcode/DerivedData/*/Build/Products/Debug/AmeathMacOS.app
```

## 测试

```bash
xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS'
```

## 打包 DMG

仓库内提供了一个未签名 DMG 打包脚本，用于生成可直接分发的安装包：

```bash
./scripts/build_release_dmg.sh
```

执行完成后会在 `release/AmeathMacOS.dmg` 生成安装包。DMG 内包含：

- `AmeathMacOS.app`
- `Applications` 快捷方式

说明：

- 当前产物是未签名、未 notarize 的开发版 DMG
- 真实用户分发前，仍建议补齐 Apple Developer 签名和 notarization

## 项目结构

```text
AmeathMacOS/
├── App/                # App 入口与生命周期
├── PetCore/            # 行为状态、位置、设置等核心逻辑
├── PetUI/              # 窗口、动画、GIF 解码与渲染
├── Resources/          # 动画 metadata 与 GIF 资源
AmeathMacOSTests/       # 单元测试
scripts/                # 打包与辅助脚本
docs/superpowers/       # 设计文档与实现计划
```

## 资源说明

当前项目内已经打包 GIF 动画资源，位于 `AmeathMacOS/Resources/GIFs`。运行时会根据动作状态加载对应资源并按 GIF 帧延迟播放。

## 已知限制

- 当前发布脚本默认输出未签名 DMG
- 首次运行时，macOS 可能因 Gatekeeper 提示需要手动放行
- 目前桌宠行为还处于原型阶段，尚未接入更完整的交互和系统集成
