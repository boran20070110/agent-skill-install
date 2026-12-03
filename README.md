# agent skill一站式安装

这是一个面向 Muse 的第三方技能整合包。12 个上游项目由各自的原作者维护，本仓库从原仓库下载它们。我的原创部分是控制面板、「工作流」和「MV 制作流水线」。

## 把这段话发给 Muse

适用于能操作你的 Muse 工作区和终端的 AI。复制下面整段发给它，即可开始安装。

```text
请帮我安装 Muse 技能，并生成我的技能控制面板。
仓库 https://github.com/boran20070110/agent-skill-install

先读仓库的 GUIDE.md、README.md、skills.json 和 install.sh。
在我的 Muse 工作区检查 Git、Bash、Python 3 和 GitHub 连通性，
按 skills.json 的原地址运行 bash install.sh，安装 11 个默认技能。
遇到同名仓库时沿用清单地址。Concat 在我明确需要时再安装。

逐个检查技能文件和 Muse 加载状态，告诉我通过了哪些技能。
需要注册 X 连接器、登录、填模型 key 或付费时，停下来让我处理。

然后按 GUIDE.md 的「生成我的技能控制面板」生成一个本地网页。
每张卡写明用途和可复制的启动语，并标出当前可用状态。
面板要有「工作流」（5 步、7 个技能）和「MV 制作流水线」（3 步、3 个技能）。
生成后把页面打开给我，并告诉我文件位置及使用方法。
```

核心是做视频的完整工作流：搜素材 → 挑提示词 → 出分镜（你确认后才继续）→ 选做法（视频模型 / 纯代码）→ 生成拼接、抽帧检查。5 步，7 个 skill，一条线走完。

安装包包含做游戏（OhMyGame）、选视频提示词、搜素材等工具。旅行、生活、工作等卡片使用 Muse 自带能力，具体取决于你的 Muse 环境。

## 安装前准备

1. **Muse**：在你实际运行 Muse 的环境里安装。脚本默认把技能放进 `~/workspace/custom-skills/`，把连接器文件放进 `~/workspace/custom-connectors/`。如果 Muse 在另一台电脑或云工作区，请在那个环境执行。
2. **Git 和 Bash**：Windows 安装 [Git for Windows](https://gitforwindows.org/)，然后从开始菜单打开 **Git Bash**。macOS 和 Linux 可以在终端运行 Bash。安装时需要能访问 GitHub。
3. **Python 3**：安装 [Python 3](https://www.python.org/downloads/)。在 Bash 里输入 `git --version`、`bash --version` 和 `python3 --version`，确认都能返回版本号。Windows 上如果只有 `python --version` 可用，安装脚本也支持这个命令，前提是它运行的是 Python 3。

### 用到这些工具时再准备

| 工具 | 额外准备 |
|------|----------|
| 画叔宣传片（`huashu-motion`） | 安装本机 Chrome，供 `om` 渲染、截图和检查。 |
| 黑胶纸剧场（`paper-vinyl`） | 按 [上游说明](https://github.com/Rain-dust/paper-vinyl) 安装 Blender 5.3、FFmpeg 和 Python 3.10 或以上。 |
| OhMyGame（`ohmygame-studio`） | 运行 OhMyGame 本体需要按上游说明配置自己的模型凭据，并准备 Node.js 22.19+ 和 Bun 1.4.5+。模型 key 请在自己的环境配置。 |
| X 搜素材（`x_post_fetch`） | 脚本复制 `custom.x_thread` 的连接器文件。安装后打开连接器目录里的 `CONNECTOR.md`，按说明在 Muse 手动注册。 |
| Concat（可选） | 默认跳过。需要时先装 [Rust/Cargo](https://rustup.rs/)，再使用 `--with-concat` 从源码编译。 |

## 安装

```bash
git clone https://github.com/boran20070110/agent-skill-install.git
cd agent-skill-install
bash install.sh
```

默认安装 11 个 skill。已安装的会跳过。看到 `RESULT: OK` 后，再到 Muse 里确认技能已加载。额外依赖和连接器注册按上表完成。

想顺带装 Concat（源码编译，慢，需要 Rust）：

```bash
bash install.sh --with-concat
```

## 里面有什么（11 个 skill + 1 个可选工具）

| 卡片 | skill | 来源 |
|------|-------|------|
| X 搜素材 | x_post_fetch | [nyanshiba/muse-tan](https://github.com/nyanshiba/muse-tan) ★427 |
| GitHub 搜项目 | find-skills | [vercel-labs/skills](https://github.com/vercel-labs/skills) ★42126 |
| 广告 / 品牌片策划 | muse-video-skill | [LuoJiangYong/muse-video-skill](https://github.com/LuoJiangYong/muse-video-skill) ★279 |
| 长片拼接出片 | muse-video-prompt-skill | [masonmosen/muse-video-prompt-skill](https://github.com/masonmosen/muse-video-prompt-skill) ★460 |
| 画叔宣传片 | huashu-motion | [alchaincyf/huashu-motion](https://github.com/alchaincyf/huashu-motion) ★3433 |
| Lemo 影片风格库 | lemo-opuscar | [lemomo-ai/lemo-opuscar](https://github.com/lemomo-ai/lemo-opuscar) ★24603 |
| 剪辑已有素材 | concat | [jub0t/Concat](https://github.com/jub0t/Concat) ★24327（可选，需 Rust 编译） |
| 动画短片 / IP 故事 | muse-animated-short-film | [sonlovinbot-team/Muse-animated-short-film](https://github.com/sonlovinbot-team/Muse-animated-short-film) ★228 |
| 火柴人故事短片 | stickman-video-director | [kaomei/stickman-video-director](https://github.com/kaomei/stickman-video-director) ★9690 |
| 黑胶纸剧场 | paper-vinyl | [Rain-dust/paper-vinyl](https://github.com/Rain-dust/paper-vinyl) ★117 |
| 205 条提示词库 | muse-video-prompts | [apimodels/muse-video-prompts](https://github.com/apimodels/muse-video-prompts) ★395 |
| 做游戏工作室 | ohmygame-studio | [WhiteTowerAI/ohmygame](https://github.com/WhiteTowerAI/ohmygame) ★4987 |

AI 根据你实际安装的技能生成静态控制面板。各卡片的介绍可参考 [INTROS.md](INTROS.md)。

## 工作流（5 步 7 skill）

做视频先走「工作流」卡：

1. 搜素材（X 搜素材、GitHub 搜项目）
2. 挑提示词（muse-video-prompts，205 条）
3. 出分镜（muse-video-skill，你确认后才继续）
4. 选做法（视频模型 muse-video-prompt-skill / 纯代码 huashu-motion、Lemo-Opuscar）
5. 生成拼接 · 抽帧检查

工作流本身不是可安装的 skill，但它依赖这 7 个 skill，必须全装好才能跑。

## MV 制作流水线（3 步 3 skill）

1. 用 `muse-video-prompts` 选提示词，确定歌曲段落和画面风格。
2. 用 `muse-video-skill` 出分镜，对齐音乐节拍，请用户确认。
3. 用 `muse-video-prompt-skill` 分段生成、拼接并抽帧检查。

完整的安装、面板生成和工作流执行说明见 [GUIDE.md](GUIDE.md)。

## 手动安装

不想跑脚本也可以自己装。清单在 [`skills.json`](skills.json)（唯一事实来源）：每个 skill 的仓库地址、取哪个子目录、怎么装、依赖什么、怎么验证，全写在里面。

通用方法：从对应仓库取 skill 目录，放进 `~/workspace/custom-skills/<skill 名>/`。目录里没有 `skill.yaml` 的自己补一个（`name`、`title`、`include_in_prompt: true`）。装完确认 `SKILL.md` 在目录里。

## 注意

- **只在 Muse 里成立。** 安装路径是 Muse 的 `~/workspace/custom-skills/`，换个 agent 不认。
- **按清单安装。** `skills.json` 固定的是仓库地址，安装时拉取上游默认分支。遇到同名项目，请沿用清单中的地址。
- **尊重上游许可。** 本仓库的 MIT 许可适用于本仓库可授权的原创内容。上游项目适用各自的许可。

## 文件说明

- `README.md` — 安装条件、命令和工作流简介
- `install.sh` — 一键安装脚本
- `skills.json` — 钉死的清单（地址 + 安装方法 + 依赖）
- `GUIDE.md` — AI 可读指南
- `INTROS.md` — 50 张卡的介绍（马斯克逻辑：第一性原理，说本质，说短句）
- `LICENSE` — MIT
