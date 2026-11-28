# 双猫轮班 KuroCat

一只会跟着你敲键盘的桌面猫，但这版有**两只**：捏捏和面面轮流上班。
换猫时不再是一瞬间替换——新猫从左边走进来，两只顶额头对峙三秒（会叫一声），旧猫让位走开，新猫坐下。

基于 [qianyiai/KuroCat](https://github.com/qianyiai/KuroCat) v5.1.3（MIT 协议）改造，版本 **5.2.0**。

## 快速开始

```bash
npm ci
npm run tauri build -- --bundles nsis   # 产物在 src-tauri/target/release/bundle/nsis/
```

没有本地环境？推到 GitHub，`.github/workflows/edition-build.yml` 会自动编出 Windows 安装包。
详细说明见 **[EDITION.md](./EDITION.md)**。

## 给朋友装

1. 装 `KuroCat-x.x.x-x64-setup.exe`
2. 双击 `edition/install.bat`（写入两只猫 + 打开交接动画）
3. 右键小猫 → 外观与动效 → 猫咪品种 → 选「面面」，看它们换班

带豆包装：把 `edition/给豆包.txt` 整段发过去，它会照着剧本带人一步步装。
完整步骤见 `edition/安装说明.md`。

## 和上游的差别

- 新增换班交接动画（走入 / 顶额头 / 离开 / 落座），纯 2D 引擎内实现，同一帧画两只猫
- 新增合成的换班叫声（无额外音频素材）
- 默认 2D 渲染（3D 模式下交接退化为瞬间切换）
- 附带两只猫的配置与一键配置脚本

MCP 能力（10 个工具、stdio + 本地 HTTP）与上游完全一致，`switch_cat` 也会触发交接动画。

## 许可

上游为 MIT，本改造同样遵循 MIT，详见 [LICENSE](./LICENSE)。上游说明保留在 `README.upstream.md`。
