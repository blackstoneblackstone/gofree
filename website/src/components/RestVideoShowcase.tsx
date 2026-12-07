import { useEffect, useRef, useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "motion/react";
import { ArrowCounterClockwise, Pause, Play } from "@phosphor-icons/react";
import { REST_MODES } from "../data/content";
import { TiltSpotlightCard } from "./MotionPrimitives";

interface SimLogEntry {
  id: number;
  label: string;
  tone: "lime" | "orange" | "muted";
  time: string;
}

export function RestVideoShowcase() {
  const [selectedId, setSelectedId] = useState(REST_MODES[0].id);
  const [paused, setPaused] = useState(false);
  const [simSeconds, setSimSeconds] = useState(30);
  const [simRunning, setSimRunning] = useState(true);
  const [simLogs, setSimLogs] = useState<SimLogEntry[]>([
    { id: 1, label: "小歇弹窗已就绪", tone: "muted", time: "刚刚" },
  ]);

  const videoRef = useRef<HTMLVideoElement | null>(null);
  const reduce = useReducedMotion();
  const active = REST_MODES.find((m) => m.id === selectedId) ?? REST_MODES[0];

  useEffect(() => {
    if (!simRunning) return;
    const timer = window.setInterval(() => {
      setSimSeconds((prev) => {
        if (prev <= 1) {
          setSimRunning(false);
          setSimLogs((logs) => [
            {
              id: Date.now(),
              label: "30s 未点击，自动隐藏并记为「超时忙死了」",
              tone: "orange",
              time: "自动记录",
            },
            ...logs.slice(0, 2),
          ]);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);
    return () => window.clearInterval(timer);
  }, [simRunning]);

  const recordSimAction = (label: string, tone: SimLogEntry["tone"]) => {
    setSimRunning(false);
    setSimLogs((logs) => [
      { id: Date.now(), label, tone, time: "刚刚" },
      ...logs.slice(0, 2),
    ]);
  };

  const resetSimulator = () => {
    setSimSeconds(30);
    setSimRunning(true);
    setSimLogs((logs) => [
      { id: Date.now(), label: "重新弹出小歇提醒 (30s 倒计时)", tone: "muted", time: "刚刚" },
      ...logs.slice(0, 2),
    ]);
  };

  const handleTogglePlay = () => {
    const el = videoRef.current;
    if (!el) return;
    if (el.paused) {
      el.play().catch(() => {});
      setPaused(false);
    } else {
      el.pause();
      setPaused(true);
    }
  };

  const progress = simSeconds / 30;
  const circumference = 2 * Math.PI * 16;

  return (
    <section
      id="ai-rest"
      className="mx-auto max-w-[1280px] px-4 py-16 sm:px-6 lg:px-8 lg:py-22"
    >
      <div className="grid grid-cols-1 items-start gap-10 lg:grid-cols-12">
        <motion.div
          initial={reduce ? false : { opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.25 }}
          transition={{ type: "spring", stiffness: 110, damping: 20 }}
          className="space-y-4 lg:col-span-6"
        >
          <TiltSpotlightCard
            spotlightColor="rgba(156, 238, 66, 0.10)"
            maxTilt={3}
            className="rounded-2xl border border-white/[0.1] bg-[#13131C] p-3 shadow-[0_24px_60px_-22px_rgba(0,0,0,0.85)]"
          >
            <div className="overflow-hidden rounded-xl bg-[#0B0B10]">
              <AnimatePresence mode="wait">
                <motion.video
                  ref={videoRef}
                  key={active.id}
                  src={active.video}
                  preload="metadata"
                  autoPlay={!reduce}
                  loop
                  muted
                  playsInline
                  initial={reduce ? false : { opacity: 0.35, scale: 1.02 }}
                  animate={{ opacity: 1, scale: 1 }}
                  exit={reduce ? undefined : { opacity: 0.35 }}
                  transition={{ duration: 0.28 }}
                  onPlay={() => setPaused(false)}
                  onPause={() => setPaused(true)}
                  className="block aspect-video w-full object-cover"
                />
              </AnimatePresence>
            </div>

            <div className="mt-3 flex items-center justify-between px-1">
              <div>
                <p className="text-[13.5px] font-bold text-[#F7F7FA]">
                  {active.title}
                </p>
                <p className="text-[12px] text-[#9E9EA9]">
                  {active.tag} · 建议时长 {active.duration}
                </p>
              </div>

              <button
                type="button"
                onClick={handleTogglePlay}
                className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-xl border border-white/10 bg-[#1A1A26] px-3 py-1.5 text-[12.5px] font-semibold text-[#F7F7FA] transition-colors hover:border-white/20 hover:bg-[#232334]"
              >
                {paused ? (
                  <>
                    <Play size={13} weight="fill" aria-hidden="true" />
                    <span>播放演示</span>
                  </>
                ) : (
                  <>
                    <Pause size={13} weight="fill" aria-hidden="true" />
                    <span>暂停演示</span>
                  </>
                )}
              </button>
            </div>
          </TiltSpotlightCard>

          <div className="rounded-2xl border border-white/[0.08] bg-[#13131C] p-4">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div className="flex items-center gap-3">
                <div className="relative flex h-10 w-10 items-center justify-center">
                  <svg className="h-10 w-10 -rotate-90" viewBox="0 0 40 40">
                    <circle
                      cx="20"
                      cy="20"
                      r="16"
                      fill="none"
                      stroke="rgba(255,255,255,0.08)"
                      strokeWidth="3"
                    />
                    <motion.circle
                      cx="20"
                      cy="20"
                      r="16"
                      fill="none"
                      stroke={simSeconds === 0 ? "#FF5A1F" : "#9CEE42"}
                      strokeWidth="3"
                      strokeLinecap="round"
                      strokeDasharray={circumference}
                      animate={{
                        strokeDashoffset: circumference * (1 - progress),
                      }}
                      transition={{ duration: 0.4, ease: "linear" }}
                    />
                  </svg>
                  <span className="absolute font-mono text-[10.5px] font-bold text-[#F7F7FA]">
                    {simSeconds}s
                  </span>
                </div>
                <div>
                  <p className="text-[13px] font-bold text-[#F7F7FA]">
                    30 秒无操作自动隐身体验
                  </p>
                  <p className="text-[11.5px] text-[#9E9EA9]">
                    {simRunning
                      ? "停留 30 秒不点将自动隐藏并记为「忙死了」"
                      : "已触发记录，可点击右侧按钮或重测"}
                  </p>
                </div>
              </div>

              <div className="flex flex-wrap items-center gap-1.5">
                <button
                  type="button"
                  onClick={() => recordSimAction("点击「开始休息」· 已记录", "lime")}
                  className="rounded-lg bg-[#9CEE42]/15 px-2.5 py-1 text-[11.5px] font-semibold text-[#9CEE42] transition-transform active:scale-95"
                >
                  开始休息
                </button>
                <button
                  type="button"
                  onClick={() => recordSimAction("点击「忙死了」· 已跳过并记录", "orange")}
                  className="rounded-lg bg-[#FF5A1F]/15 px-2.5 py-1 text-[11.5px] font-semibold text-[#FF5A1F] transition-transform active:scale-95"
                >
                  忙死了
                </button>
                <button
                  type="button"
                  onClick={() => setSimSeconds(2)}
                  className="rounded-lg border border-white/10 bg-white/[0.04] px-2.5 py-1 text-[11.5px] font-medium text-[#9E9EA9] transition-colors hover:text-[#F7F7FA]"
                >
                  跳到最后 2s
                </button>
                <button
                  type="button"
                  aria-label="重置 30 秒演示"
                  onClick={resetSimulator}
                  className="inline-flex h-7 w-7 items-center justify-center rounded-lg border border-white/10 bg-white/[0.04] text-[#9E9EA9] transition-colors hover:text-[#F7F7FA]"
                >
                  <ArrowCounterClockwise size={13} weight="bold" />
                </button>
              </div>
            </div>

            <div className="mt-3 space-y-1.5">
              <AnimatePresence initial={false}>
                {simLogs.map((log) => (
                  <motion.div
                    key={log.id}
                    initial={reduce ? false : { opacity: 0, y: -8, scale: 0.98 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={reduce ? undefined : { opacity: 0, height: 0 }}
                    transition={{ type: "spring", stiffness: 240, damping: 24 }}
                    className="flex items-center justify-between rounded-lg bg-[#1A1A26] px-3 py-1.5 text-[11.5px]"
                  >
                    <span
                      className={
                        log.tone === "lime"
                          ? "font-semibold text-[#9CEE42]"
                          : log.tone === "orange"
                            ? "font-semibold text-[#FF5A1F]"
                            : "text-[#9E9EA9]"
                      }
                    >
                      {log.label}
                    </span>
                    <span className="font-mono text-[10.5px] text-[#6D6D7A]">
                      {log.time}
                    </span>
                  </motion.div>
                ))}
              </AnimatePresence>
            </div>
          </div>
        </motion.div>

        <div className="lg:col-span-6">
          <motion.div
            initial={reduce ? false : { opacity: 0, y: 16 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, amount: 0.35 }}
            transition={{ type: "spring", stiffness: 120, damping: 22 }}
          >
            <h2 className="text-3xl font-bold tracking-tight text-[#F7F7FA] sm:text-4xl">
              定时提醒你，把紧绷的弦松下来
            </h2>
            <p className="mt-3 max-w-[58ch] text-[15.5px] leading-relaxed text-[#9E9EA9]">
              默认每 45 分钟交替提醒工位隐形休息与离座断电。投屏或会议共享屏幕期间自动顺延不打扰；弹窗停留 30 秒未操作将自动隐藏并默认记为「忙死了」，每次动作都会留痕。
            </p>
          </motion.div>

          <div className="mt-6 flex flex-col gap-3">
            {REST_MODES.map((mode) => {
              const isSelected = mode.id === active.id;
              return (
                <motion.button
                  key={mode.id}
                  type="button"
                  whileHover={reduce ? undefined : { x: 4 }}
                  whileTap={reduce ? undefined : { scale: 0.99 }}
                  transition={{ type: "spring", stiffness: 300, damping: 24 }}
                  onClick={() => {
                    setSelectedId(mode.id);
                    setPaused(false);
                  }}
                  className={`relative w-full overflow-hidden rounded-2xl border p-4 text-left transition-colors ${
                    isSelected
                      ? "border-[#FF5A1F]/45 bg-[#1A1A26]"
                      : "border-white/[0.08] bg-[#13131C] hover:border-white/[0.15]"
                  }`}
                >
                  {isSelected && (
                    <motion.span
                      layoutId="restModeBar"
                      transition={{ type: "spring", stiffness: 350, damping: 28 }}
                      className="absolute top-3 bottom-3 left-0 w-[3px] rounded-r-full bg-[#FF5A1F]"
                    />
                  )}
                  <div className="flex items-center justify-between gap-3">
                    <span className="text-[15px] font-bold text-[#F7F7FA]">
                      {mode.title}
                    </span>
                    <span
                      className={`shrink-0 rounded-full px-2.5 py-0.5 font-mono text-[11px] font-semibold ${
                        isSelected
                          ? "bg-[#FF5A1F]/15 text-[#FF7238]"
                          : "bg-white/[0.06] text-[#9E9EA9]"
                      }`}
                    >
                      {mode.duration}
                    </span>
                  </div>
                  <p className="mt-1.5 text-[13.5px] leading-relaxed text-[#9E9EA9]">
                    {mode.summary}
                  </p>
                </motion.button>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}
