# 双猫轮班版 · KuroCat Edition

基于 [qianyiai/KuroCat](https://github.com/qianyiai/KuroCat) v5.1.3（MIT）改造，版本号取 **5.2.0**。
给「捏捏」和「面面」两只猫做的一个版本：换猫时不再是瞬间替换，而是**新猫从左边走进来 → 两只顶额头对峙 → 旧猫走开 → 新猫就位**。

## 改了哪些地方

| 文件 | 改动 |
| --- | --- |
| `src/catEngine.ts` | 新增交接动画状态机 `playHandover / cancelHandover / drawHandoverCats`。动画期间在同一帧里用两套皮肤各画一只完整猫（尾巴+身体+爪子），分别做位移、旋转、透明度；`computePacingTier` 在动画期间强制 60fps。 |
| `src/audio.ts` | 新增 `playShiftCall()`：纯合成的一声两音节「喵——」，外加顶额头闷响，不依赖任何音频素材。 |
| `src/main.ts` | 切猫统一走 `applyCatWithHandover()`：动画进行中不打断、3D 模式下退化为瞬间切换、`shiftAnimation / shiftVoice` 开关读设置；动画到顶额头那一下才触发叫声。 |
| `src-tauri/src/config.rs` | `AppSettings` 增加 `shiftAnimation`、`shiftVoice`（默认 true），`default_render_mode` 改为 `2d`。 |
| `edition/` | 两只猫的配置、一键配置脚本、豆包安装话术、MCP 配置样例。 |
| `.github/workflows/edition-build.yml` | 推上去就自动编 Windows 安装包。 |

动画时间轴（可调）：

```
0 – 1150ms    新猫从屏幕左侧外走进来（带小跳）
1150 – 4150ms 顶额头对峙 3 秒（互相顶、轻微摇晃、叫一声）
4150 – 4970ms 旧猫向右走出画面，新猫挪向键盘位
4970 – 5390ms 新猫小跳落座
```

## 已知边界

- **交接动画只在 2D 渲染模式生效**（3D 模式仍是一键瞬间切换）。本版默认就是 2D，想玩 3D 在「外观与动效」里切。
- 大肥鱼（鲸鱼娘）不参与交接，切换它仍是瞬间替换。
- 开着隐私模式（输密码闭眼）时不播交接，避免在密码框前做大幅动作。
- 猫的形象是 KuroCat 引擎画的，不是原作者 Clack-Clack 的手绘素材；Clack-Clack 未开源，无法直接合并。

## 编译方式

### 用 GitHub Actions（推荐，免本地环境）

1. 把本目录推到自己的 GitHub 仓库（`main` 分支）。
2. Actions 会自动跑 `build-windows`，产出 `kurocat-shift-edition.zip`（安装包 + edition 配置脚本）。
3. 在 Actions 的 Artifacts 里下载；打 `v*` tag 则会自动发 Release。

### 本地编译

需要 Node.js 18+、Rust stable、Windows 上还要 WebView2（Win10/11 一般自带）。

```bash
npm ci
npm run tauri build -- --bundles nsis
# 产物：src-tauri/target/release/bundle/nsis/*-setup.exe
```

## 给朋友的安装

装好安装包后，跑 `edition/install.bat` 即可把两只猫写进去。
详细步骤见 `edition/安装说明.md`，让豆包带着装就把 `edition/给豆包.txt` 整段发过去。

## MCP

原版的 MCP 完全保留（stdio + `http://127.0.0.1:27420/mcp`），10 个工具都在。
`switch_cat` 现在会触发交接动画，所以直接跟 AI 说「换成面面」也能看到换班。
配置样例：`edition/mcp.json`。
