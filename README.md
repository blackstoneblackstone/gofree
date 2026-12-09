<div align="center">

<img src="design/icon-1024.png" width="88" height="88" alt="gofree icon" />

# gofree

**工作的目的是获得自由 · 原生 macOS 菜单栏万年历、美股财经、《高岛易断》、AI 真人分步休息与身心充电工具**

[![Website](https://img.shields.io/badge/Website-gofree.blackstones.xyz-FF5A1F)](https://gofree.blackstones.xyz)
[![macOS](https://img.shields.io/badge/macOS-15.0%2B-000000?logo=apple&logoColor=white)](https://github.com/blackstoneblackstone/gofree/releases/latest)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Native-3B6CF5?logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![Release](https://img.shields.io/github/v/release/blackstoneblackstone/gofree?color=22C55E&label=Release)](https://github.com/blackstoneblackstone/gofree/releases/latest)
[![Build](https://img.shields.io/github/actions/workflow/status/blackstoneblackstone/gofree/release.yml?branch=main&label=DMG%20Build)](https://github.com/blackstoneblackstone/gofree/actions)

[官方网站](https://gofree.blackstones.xyz) · [下载最新 DMG](https://github.com/blackstoneblackstone/gofree/releases/latest) · [功能亮点](#功能亮点) · [安装说明](#安装与使用) · [本地构建](#本地构建与开发)

</div>

---

`gofree` 是一款纯原生 SwiftUI 打造的 macOS 菜单栏应用（无 Electron，支持浅色 / 深色模式自适应）。点开菜单栏即可一屏看完 **农历黄历、法定休班、实时天气、美股财报与宏观数据**，并内置以 **《高岛易断》** 为核心的「占一事」易占与 AI 解卦、带 **Google AI 真人分步无缝循环视频演示** 的「歇一下」定时休息，以及 **20 分钟午休 NSDR、易筋经十二式跟练与专注音乐**。

<p align="center">
  <img src="design/feature-hero-16x9.png" width="880" alt="gofree 全功能总览（真实界面）" />
</p>

## 功能亮点

### 1. 离线万年历与传统黄历

<p align="center">
  <img src="design/feature-calendar-16x9.png" width="840" alt="离线万年历与传统黄历功能介绍" />
</p>

- **菜单栏常驻**：顶部显示今日日期与星期（如 `11/26 周四`），每分钟自动刷新。
- **7×6 月历与两月放大视图**：公历、农历、24 节气、传统与公历节日一目了然，翻月纯本地计算、零延迟。
- **法定休 / 班角标**：内置国务院办公厅放假调休安排，并按需联网拉取后续年份数据。
- **17 项黄历详情**：生肖、星座、干支（立春换年）、星宿、五行、冲煞、彭祖百忌、胎神占方、六曜、十二神等。
- **天气与系统日程**：内置 Open-Meteo 天气（支持自定义城市、实况/预报/历史缓存），可选接入 macOS EventKit 系统日程。

### 2. 美股财经日历（S&P 500 过滤）

<p align="center">
  <img src="design/feature-market-16x9.png" width="840" alt="美股财经日历功能介绍" />
</p>

- **大公司财报**：自动过滤标普 500 成分股，展示盘前/盘后与 EPS 预期。
- **重要宏观经济数据**：覆盖 CPI、PCE、非农、FOMC 议息决议等关键事件（北京时间 + 五星级重要度），**悬停任意指标可查看含义与对美股的影响**。
- **休市、提前收盘与期权到期**：内置纽交所官方休市、提前收盘（13:00 ET 换算北京时间）与月度/四巫日期权到期标记。

### 3. 「占一事」·《高岛易断》与 AI 解卦

<p align="center">
  <img src="design/feature-divine-16x9.png" width="840" alt="高岛易断与 AI 解卦功能介绍" />
</p>

- **三种古法起卦**：
  - **高岛略筮（默认）**：《高岛易断》所用三变筮法（四十九策分二挂一，定下卦、上卦与唯一动爻），直对高岛六爻断语。
  - **三枚铜钱** & **大衍之数（十八变）**：完整模拟古法概率分布，全程调用系统真随机数 `SystemRandomNumberGenerator`。
- **Blender 3D 仪轨动效**：起卦准备、静心默念与动态起卦阶段分别展示 **现代八卦浑天仪**、**四十九策聚光仪** 与 **三枚外圆内方古铜钱** 真 3D 模型（`.usdz`），支持鼠标拖拽 360° 旋转，浅色 / 深色双主题自适应。
- **《高岛易断》切题取断**：自动解析 64 卦卦断与 384 爻断，按所问事项精准匹配「问营商 / 商业 / 功名 / 家宅 / 婚姻 / 疾病 / 讼事 / 出行 / 时运」等门类，并可一键展开完整断例与《周易》卦爻辞、《彖传》。
- **AI 结合原问题解卦**：支持配置任意 OpenAI 兼容接口（Base URL / 模型名 / API Key 仅存本机），紧扣你问的具体问题与《高岛易断》原典给出平实直白的判断，且左栏结论印鉴与 AI 研判自动同步。
- **一事不二占 & 往占记录**：重复或相近问法自动提醒，所有往占自动落盘本机，随时点击回看。

### 4. 「歇一下」定时休息提醒（AI 真人分步视频演示 + 分步引导）

<p align="center">
  <img src="design/feature-rest-reminder-16x9.png" width="840" alt="定时休息提醒功能介绍" />
</p>

- **两类共 7+1 套职场友好休息方式**：
  - **一、留在工位：0 破绽的「隐形休息」**：「托腮/扶额」伪装深思、桌子底下的肌肉松绑（勾脚尖/绷脚背）、戴降噪耳机只听环境音、切去低耗能伪装任务。
  - **二、离开工位：用「合理借口」彻底断电 3 分钟**：不带手机去洗手间（最管用）、刻意把接水拉长到 3 分钟、借拿快递/接电话去楼梯间伸懒腰或下楼晒太阳。
  - **下午犯困急救组合**：「不带手机去洗手间闭眼 2 分钟 + 冷水冲手腕」，下午时段（13:00–18:00）自动高亮提示。
- **21 段 Google AI 真人分步无缝循环短片（`.mp4`）**：基于 `gemini-nano-banana-2.1` 定妆参考与 `gemini-omni-1.2-flash` 为每个休息步骤生成独立实景动作短片（全场景保持统一人物形象与穿搭）；静态呼吸/拉伸动作采用正反无缝往返闭环，单向走动/流水动作采用柔和画面叠化，配合 `AVMutableComposition` 长轨道连续合成实现零卡顿循环。**默认静音播放**（右上角支持一键开启环境音），浮窗收起或遮挡时自动暂停解码零耗电。
- **分步倒计时与短片实时联动**：每项休息拆分为 3 个可执行步骤，未开始时点击任意步骤或左上角步骤胶囊即可切换预览对应短片；点击「开始休息」后，右上角非抢焦点浮窗随倒计时自动推进第 1 → 2 → 3 步并同步切换对应步骤视频。
- **智能交替策略与贴心控制**：默认每 45 分钟提醒一次，工位隐形休息与离座断电交替触发（每隔 1–1.5 小时离座断电一次），也可切换仅留在工位 / 仅离开工位；支持电脑休眠唤醒后自动重置计时、仅工作时段（9:00–19:00）、轻柔提示音与 10 分钟稍后提醒。
- **投屏 / 共享屏幕时不自动弹出**：无需录屏权限即可检测屏幕镜像、AirPlay 投屏、会议软件共享屏幕（飞书 / 腾讯会议 / Zoom / 钉钉 / Teams / 微信）及 Keynote / PowerPoint 全屏演示；投屏期间定时到点自动顺延 5 分钟不弹出，主动打开时仍正常展示。
- **30 秒无操作自动隐身与行为记录**：小歇弹窗停留 30 秒未点击会自动隐藏并默认记为「超时忙死了」，同时将每次开始、提前完成、延后、换一个、取消与超时操作持久化写入 `rest_history.json`，可在「定时休息」工作台查看今日统计与历史记录。

### 5. 「午休 NSDR」· 20 分钟非睡眠深度休息

<p align="center">
  <img src="design/feature-lunch-nap-16x9.png" width="840" alt="午休 NSDR 非睡眠深度休息功能介绍" />
</p>

- **20 分钟四阶段科学恢复节律**：针对午后趴睡容易压迫手臂、睡太久醒来昏沉（睡眠惯性）的痛点，按 **「靠椅平躺 · 戴上耳机（2 分钟）→ 放慢呼吸 · 神经降频（3 分钟）→ 全身扫描 · 深度放空（12 分钟）→ 轻柔唤醒 · 元气回血（3 分钟）」** 自动推进，实时高亮当前所处阶段与进度条。
- **内置离线 528Hz Yoga Nidra 引导音频**：随包内置完整 20 分钟《Yoga Nidra NSDR 深度大休息》中文引导语音与 528Hz 舒缓背景音（免联网即开即听），支持进度跟随、独立静音切换（只想静躺计时可随时关音）与无级音量记忆。
- **横向双栏工作台 + 4 阶段 AI 真人视频舞台**：左栏与「歇一下」共用同一人物形象，为 4 个午休阶段配备独立无缝循环实景短片（未开始时可点击任意阶段预览，进行中随阶段自动切换）及音频控制卡，右栏展示大字号圆环倒计时与四阶段指引。
- **每日午休定时提醒与防打扰联动**：底部支持一键预设 `12:00 / 12:30 / 13:00 / 13:30`（或自定义时间）每日自动弹出午休窗口；午休进行期间自动静默「歇一下」工位休息弹窗，避免打断深度修复，并自动记录今日已完成次数。

### 6. 「易筋经十二式」· 双视角古法导引跟练

<p align="center">
  <img src="design/feature-yijinjing-16x9.png" width="840" alt="易筋经十二式跟练功能介绍" />
</p>

- **完整十二式传统功法与久坐针对调理**：完整收录 **韦驮献杵第一/二/三势、摘星换斗势、倒拽九牛尾势、出爪亮翅势、九鬼拔马刀势、三盘落地势、青龙探爪势、卧虎扑食势、打躬势、掉尾势**，每式均附有功效标签（静心调息、开胸展背、松解肩胛、松解颈椎、强腰壮肾、活络督脉等）、详细动作拆解与呼吸配合要诀。
- **「实拍动图 / Blender 3D 自由视角」双模式一键切换**：左栏既可查看 12 式真人动态示范动图（`.gif` / `.jpg`），也可一键切换为 12 套 Blender 建模导出的 3D 招式人偶（`.usdz`），支持 360° 拖拽旋转观察手位、步型与转体角度。
- **离屏中文语音口令播报 + 4–6 呼吸节拍引导**：调用 macOS 原生 `AVSpeechSynthesizer` 在每一式开始时自动播报招式名称与核心动作口令，站离座位跟练时无需紧盯电脑屏幕；同时内置「吸气 4 秒 · 呼气 6 秒」实时呼吸节律提示。
- **灵活时长与自动连练**：支持将单式时长设为 **30 秒 / 60 秒 / 90 秒**（整套跟练约 6 / 12 / 18 分钟），既可一键整套自动连练（进行期间同样自动静默工位提醒弹窗），也可点击右侧十二式网格任意单练某几式缓解肩颈腰背酸胀。

### 7. 「工作专注音乐」· YouTube 一键入库与离线歌单

<p align="center">
  <img src="design/feature-focus-music-16x9.png" width="840" alt="工作专注音乐功能介绍" />
</p>

- **YouTube 链接一键解析离线下载**：遇到适合进入心流的白噪音、双耳节拍（Binaural Beats）、雨声或 Lo-Fi 长视频，直接粘贴 YouTube 链接即可调用本机 `yt-dlp` + `ffmpeg` 自动提取最高音质音频（`.m4a`）并读取标题、频道与时长落盘本机，一次下载永久离线零流量播放，彻底告别网页标签页广告与分心推荐。
- **多格式本地音频管理**：支持直接导入或向曲库目录放入 `m4a / mp3 / aac / wav / flac / aiff / caf` 音频文件，启动或刷新时自动扫描建索引，支持一键定位曲库文件夹与单曲移除。
- **三种循环模式与全功能播放控制**：支持 **列表循环、单曲循环、随机播放** 一键切换，提供实时播放进度条拖拽跳转、上一曲/下一曲切换与独立音量持久化记忆。
- **菜单栏内嵌快捷条 + 独立播放器窗口**：主日历弹窗内直接内嵌单行音乐快捷控制条，无需打开独立窗口即可随时一键播停当前专注曲目。

## 安装与使用

> 系统要求：**macOS 15.0（Sequoia）及以上**（Apple Silicon / Intel 通用）

1. 前往 [Releases 页面](https://github.com/blackstoneblackstone/gofree/releases/latest) 下载最新的 `gofree-v*-universal.dmg`。
2. 双击打开 DMG，将 `gofree.app` 拖入 `Applications` 文件夹。
3. **首次打开说明**：本项目采用 ad-hoc 签名（未经过付费 Apple 开发者账号公证），首次启动如遇系统 Gatekeeper 拦截，任选以下一种方式放行即可：
   - 打开「系统设置 → 隐私与安全性」，在底部找到 `gofree`，点击「仍要打开」；
   - 或在终端执行：
     ```bash
     xattr -dr com.apple.quarantine "/Applications/gofree.app"
     ```

## 本地构建与开发

```bash
# 1. 克隆仓库
git clone https://github.com/blackstoneblackstone/gofree.git
cd gofree

# 2. 生成 Xcode 工程并编译 Release 版（需 Xcode 16+，可选 brew install xcodegen）
./tools/build.sh

# 3. 打包成 DMG（输出到 dist/gofree.dmg）
./tools/package_dmg.sh

# 4. 运行 228 项内置自检
./build/Build/Products/Release/gofree.app/Contents/MacOS/gofree --selftest
```

### 常用命令行调试入口

```bash
# 命令行起一卦（支持 takashima / coins / yarrow）
gofree --divine "这周要不要加仓" --method takashima

# 用已配置的大模型测试解卦
gofree --llm "年底前跳槽机会怎么样" --seed 12

# 查询某日美股事件或天气
gofree --market 2026-11-26
gofree --weather 杭州 2026-11-26

# 截取定时休息 / 午休 NSDR / 易筋经 / 专注音乐预览图（TC_PREVIEW_DARK=1 切深色模式）
TC_PREVIEW_REST_POPUP=1 TC_PREVIEW_DARK=0 gofree --preview /tmp/rest-light.png 2026-12 2
TC_PREVIEW_NAP=1 TC_PREVIEW_NAP_ACTIVE=1 TC_PREVIEW_DARK=1 gofree --preview /tmp/nap-dark.png 2026-12 2
TC_PREVIEW_YIJINJING=1 TC_PREVIEW_DARK=0 gofree --preview /tmp/yjj-light.png 2026-12 2
TC_PREVIEW_MUSIC=1 TC_PREVIEW_DARK=0 gofree --preview /tmp/music-light.png 2026-12 2

# 使用 Google Gemini API 重新生成「歇一下」21 段分步视频并烘焙无缝循环（需配置 GEMINI_API_KEY）
python3 tools/generate_rest_videos.py
swift tools/bake_smooth_loops.swift <raw_dir> Resources/RestVideos

# 使用本机 Blender 重新生成 3D 模型（占一事 / 午休 / 易筋经）
/Applications/Blender.app/Contents/MacOS/Blender --background --python tools/generate_divine_3d.py
/Applications/Blender.app/Contents/MacOS/Blender --background --python tools/generate_yijinjing_3d.py
```

## 项目结构

```text
Sources/
├── App.swift                   # 菜单栏入口与窗口调度
├── AlmanacEngine.swift         # 农历、节气、黄历本地计算
├── MarketCalendar.swift        # 美股财报、宏观事件、休市与期权到期
├── WeatherService.swift        # Open-Meteo 天气与本地缓存
├── LLMClient.swift             # OpenAI 兼容模型客户端
├── RestReminder.swift          # 定时休息调度、分步引导与 7+1 套休息方案
├── LunchNap.swift              # 20 分钟 NSDR 午休引导与定时提醒
├── YiJinJing.swift             # 易筋经十二式自动跟练与语音口令播报
├── FocusMusic.swift            # 工作专注音乐歌单管理与循环播放
├── ScreenSharingDetector.swift # 投屏 / 镜像 / 共享屏幕 / 全屏演示检测
├── IChing/                     # 起卦引擎、高岛易断解析与切题匹配、AI 提示词
└── Views/                      # SwiftUI 界面、AVFoundation 分步视频播放器与 SceneKit 3D 舞台
Resources/
├── iching.json                 # 六十四卦《周易》原文与《高岛易断》全本
├── Holidays.json               # 中国法定节假日与调休数据
├── sp500.txt                   # 标普 500 成分股过滤列表
├── RestVideos/                 # 25 段 Google AI 生成的无缝循环休息与午休短片（.mp4）
├── RestAudio/                  # 20 分钟 528Hz NSDR 深度休息引导音频（.m4a）
├── DivineModels/               # 3 套 Blender 导出的占卦 3D 模型（.usdz）
├── YiJinJingModels/            # 12 套易筋经招式 3D 模型（.usdz）与实拍动图（YiJinJingPhotos/）
└── RestModels/                 # 午休与备用 Blender 3D 动画模型（.usdz）
Vendor/LunarSwift/              # 内置 MIT 农历算法库
tools/                          # 构建、DMG 打包、Google AI 视频生成与循环烘焙、Blender 3D 脚本
website/                        # Obsidian 暗色动效官网落地页（https://gofree.blackstones.xyz）、Cloud Run 与 Cloudflare 代理配置
.github/workflows/release.yml   # 合并 main 自动编译自检并发布 DMG
```

## 数据来源与致谢

- **农历与黄历算法**：[6tail/lunar-swift](https://github.com/6tail/lunar-swift)（MIT License）
- **法定节假日**：国务院办公厅放假通知 / [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn)
- **天气数据**：[Open-Meteo](https://open-meteo.com/)（免 Key）
- **《周易》与《高岛易断》**：[中文维基文库《周易》](https://zh.wikisource.org/wiki/周易) 与高岛嘉右卫门《高岛易断》（公有领域古籍）

## 贡献者

感谢所有参与构建、设计与完善 `gofree` 的贡献者（详见 [CONTRIBUTING.md](CONTRIBUTING.md)）：

- [@blackstoneblackstone](https://github.com/blackstoneblackstone) — 项目发起与维护者
- [Google Antigravity](https://github.com/google-antigravity) — AI 协同开发、设计与部署伙伴

## 开源协议

本项目基于 **MIT License** 开源，欢迎提 Issue 与 PR。

> 免责声明：占卦与财经事件数据仅供日常参考与学习研究，不构成任何投资、医疗或法律建议。
