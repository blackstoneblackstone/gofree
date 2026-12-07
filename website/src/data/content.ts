export const RELEASE_URL =
  "https://github.com/blackstoneblackstone/gofree/releases/latest";
export const REPO_URL = "https://github.com/blackstoneblackstone/gofree";
export const QUARANTINE_CMD = 'xattr -dr com.apple.quarantine "/Applications/gofree.app"';

export interface FeatureTab {
  id: string;
  label: string;
  title: string;
  summary: string;
  image: string;
  alt: string;
  points: { title: string; detail: string }[];
}

export const FEATURE_TABS: FeatureTab[] = [
  {
    id: "calendar",
    label: "万年历与黄历",
    title: "常驻菜单栏的离线万年历与 17 项传统黄历",
    summary:
      "顶部每分钟自动刷新日期与星期。展开即可查看公历、农历、24 节气、法定休班角标，以及基于 Open-Meteo 的城市天气与系统日程。",
    image: "/images/feature-calendar.webp",
    alt: "gofree 离线万年历与传统黄历界面截图",
    points: [
      {
        title: "7×6 月历与两月放大",
        detail: "纯本地算法秒级翻月，内置国务院办公厅放假调休安排与节气提示。",
      },
      {
        title: "17 项传统黄历详情",
        detail: "生肖、星座、立春干支、星宿、五行、冲煞与彭祖百忌按日展开。",
      },
      {
        title: "实况天气与系统日程",
        detail: "免 Key 读取 Open-Meteo 预报与历史天气，可选联动 macOS 日历。",
      },
    ],
  },
  {
    id: "market",
    label: "美股财经日历",
    title: "标普 500 财报与宏观数据，直接换算北京时间",
    summary:
      "自动过滤标普 500 成分股财报，整合 CPI、PCE、非农与 FOMC 议息决议等关键节点，悬停任意指标即可查看含义与市场影响。",
    image: "/images/feature-market.webp",
    alt: "gofree 美股财经日历界面截图",
    points: [
      {
        title: "大公司财报追踪",
        detail: "清晰区分盘前与盘后发布时间，附带每股收益 EPS 一致预期。",
      },
      {
        title: "五星级宏观指标",
        detail: "覆盖 CPI、PCE、非农与议息日程，悬停即看通俗解析。",
      },
      {
        title: "休市与四巫日标记",
        detail: "内置纽交所休市、提前收盘与月度及四巫日期权到期提醒。",
      },
    ],
  },
  {
    id: "divine",
    label: "高岛易断 · 3D 占卦",
    title: "三种古法起卦与 Blender 3D 仪轨，结合原问题 AI 研判",
    summary:
      "收录《周易》六十四卦与《高岛易断》全本，调用系统真随机数起卦，并支持接入兼容 OpenAI 的本机或云端大模型切题解卦。",
    image: "/images/feature-divine.webp",
    alt: "gofree 占一事与高岛易断 3D 占卦界面截图",
    points: [
      {
        title: "高岛略筮 / 铜钱 / 大衍",
        detail: "完整还原三变、三枚铜钱与十八变古法概率分布，支持 360 度旋转 3D 仪轨。",
      },
      {
        title: "《高岛易断》切题取断",
        detail: "按问营商、功名、出行、时运等门类精准匹配卦断与爻断。",
      },
      {
        title: "一事不二占与往占簿",
        detail: "相近问法自动提示，每次起卦落盘本机，随时回看推演。",
      },
    ],
  },
  {
    id: "music",
    label: "工作专注音乐",
    title: "YouTube 链接一键离线入库，彻底告别浏览器分心",
    summary:
      "贴入适合心流的白噪音、双耳节拍或 Lo-Fi 长视频链接，自动调用本机工具提取高音质音频并离线管理，菜单栏单行即可随手播停。",
    image: "/images/feature-focus-music.webp",
    alt: "gofree 工作专注音乐播放器界面截图",
    points: [
      {
        title: "链接解析离线缓存",
        detail: "调用本机 yt-dlp 与 ffmpeg 提取 m4a 音频，一次入库永久离线播放。",
      },
      {
        title: "多格式歌单自动建索引",
        detail: "支持 m4a、mp3、flac、wav、aiff 等常见本地音频自动扫描。",
      },
      {
        title: "三种循环与独立音量",
        detail: "列表循环、单曲循环与随机播放一键切换，进度与音量自动记忆。",
      },
    ],
  },
];

export interface RestModeItem {
  id: string;
  title: string;
  tag: string;
  summary: string;
  video: string;
  duration: string;
}

export const REST_MODES: RestModeItem[] = [
  {
    id: "chin-rest",
    title: "留在工位 · 隐形休息",
    tag: "0 破绽工位放松",
    summary:
      "托腮按压眉头太阳穴、桌下勾脚尖与肌肉松绑、降噪耳机听环境音或低耗能切换，外人看来你在深思，实际上大脑在悄悄降频。",
    video: "/videos/chin-rest.mp4",
    duration: "2 分钟",
  },
  {
    id: "restroom",
    title: "离开工位 · 断电 3 分钟",
    tag: "每隔 1.5 小时离座",
    summary:
      "不带手机去洗手间闭眼慢呼吸、挑最远的饮水机慢慢接水、去楼梯间伸展或下楼晒两分钟太阳，空间一换紧绷感立刻退散。",
    video: "/videos/restroom.mp4",
    duration: "3 分钟",
  },
  {
    id: "nsdr",
    title: "午休 NSDR · 深度回血",
    tag: "20 分钟科学恢复",
    summary:
      "四阶段非睡眠深度休息配合内置 528Hz Yoga Nidra 中文引导语音，替代压手臂趴睡，醒来清醒不昏沉。",
    video: "/videos/nsdr.mp4",
    duration: "20 分钟",
  },
];
