import { useCallback, useEffect, useRef, useState } from "react";
import {
  AnimatePresence,
  motion,
  useReducedMotion,
  useScroll,
  useTransform,
} from "motion/react";
import { ArrowUpRight, DownloadSimple } from "@phosphor-icons/react";
import { RELEASE_URL, REPO_URL } from "../data/content";
import { MagneticButton, TiltSpotlightCard } from "./MotionPrimitives";

const ESC_MESSAGES = [
  "已切断后台焦虑 · 深吸一口气，松开紧咬的牙关",
  "工位隐形休息就绪 · 外人看来你在深思，其实在放空",
  "30 秒无操作自动隐身 · 默契记为「忙死了」不打扰",
  "离座断电 3 分钟 · 去最远饮水机接一杯水看窗外",
];

export function Hero() {
  const reduce = useReducedMotion();
  const stageRef = useRef<HTMLDivElement | null>(null);
  const [escCount, setEscCount] = useState(0);
  const [pressed, setPressed] = useState(false);

  const { scrollYProgress } = useScroll({
    target: stageRef,
    offset: ["start end", "end start"],
  });
  const parallaxY = useTransform(scrollYProgress, [0, 1], reduce ? [0, 0] : [18, -26]);

  const triggerEsc = useCallback(() => {
    setPressed(true);
    setEscCount((c) => c + 1);
    window.setTimeout(() => setPressed(false), 180);
  }, []);

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        triggerEsc();
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [triggerEsc]);

  const statusText =
    escCount === 0
      ? "点击左侧 ESC 键帽（或按键盘 Escape），切换放松状态"
      : ESC_MESSAGES[(escCount - 1) % ESC_MESSAGES.length];

  return (
    <section
      ref={stageRef}
      className="relative mx-auto max-w-[1280px] px-4 pt-10 pb-14 sm:px-6 lg:px-8 lg:pt-14 lg:pb-20"
    >
      <div
        aria-hidden="true"
        className="pointer-events-none absolute -top-20 left-1/2 h-[420px] w-[720px] -translate-x-1/2 rounded-full bg-[radial-gradient(ellipse_at_center,rgba(255,90,31,0.16),transparent_68%)] blur-2xl"
      />

      <div className="relative grid grid-cols-1 items-center gap-10 lg:grid-cols-12 lg:gap-10">
        <div className="lg:col-span-5">
          <motion.div
            initial={reduce ? false : { opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ type: "spring", stiffness: 130, damping: 20 }}
            className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/[0.04] px-3 py-1 font-mono text-[11px] font-medium tracking-[0.12em] text-[#9E9EA9]"
          >
            <span className="relative flex h-2 w-2" aria-hidden="true">
              {!reduce && (
                <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-[#9CEE42] opacity-75" />
              )}
              <span className="relative inline-flex h-2 w-2 rounded-full bg-[#9CEE42]" />
            </span>
            <span>macOS 15+ · 原生 SwiftUI · MIT 开源</span>
          </motion.div>

          <h1 className="mt-5 text-4xl font-bold tracking-tight text-[#F7F7FA] leading-[1.08] sm:text-5xl lg:text-[58px]">
            <span className="block overflow-hidden pb-1">
              <motion.span
                className="block"
                initial={reduce ? false : { y: "100%", opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                transition={{ type: "spring", stiffness: 120, damping: 22, delay: 0.05 }}
              >
                工作的目的，
              </motion.span>
            </span>
            <span className="block overflow-hidden pb-1">
              <motion.span
                className="block bg-gradient-to-r from-[#F7F7FA] via-[#F7F7FA] to-[#FF7238] bg-clip-text text-transparent"
                initial={reduce ? false : { y: "100%", opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                transition={{ type: "spring", stiffness: 120, damping: 22, delay: 0.14 }}
              >
                是获得自由。
              </motion.span>
            </span>
          </h1>

          <motion.p
            initial={reduce ? false : { opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ type: "spring", stiffness: 120, damping: 22, delay: 0.22 }}
            className="mt-5 max-w-[38ch] text-[16px] leading-relaxed text-[#9E9EA9] sm:text-[17px]"
          >
            常驻菜单栏的离线万年历、美股财经、《高岛易断》与 AI 真人分步休息助手。
          </motion.p>

          <motion.div
            initial={reduce ? false : { opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ type: "spring", stiffness: 120, damping: 22, delay: 0.28 }}
            className="mt-7 flex flex-wrap items-center gap-3"
          >
            <MagneticButton>
              <a
                href={RELEASE_URL}
                target="_blank"
                rel="noreferrer"
                className="btn-sheen inline-flex items-center gap-2 whitespace-nowrap rounded-xl bg-[#E04710] px-5 py-3 text-[15px] font-semibold text-white shadow-[0_10px_30px_-8px_rgba(255,90,31,0.55)] transition-colors hover:bg-[#FF5A1F]"
              >
                <DownloadSimple size={17} weight="bold" aria-hidden="true" />
                <span>下载 macOS 版</span>
              </a>
            </MagneticButton>

            <MagneticButton>
              <a
                href={REPO_URL}
                target="_blank"
                rel="noreferrer"
                className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-xl border border-white/15 bg-white/[0.04] px-5 py-3 text-[15px] font-semibold text-[#F7F7FA] transition-colors hover:border-white/25 hover:bg-white/[0.08]"
              >
                <span>GitHub 开源仓库</span>
                <ArrowUpRight size={16} weight="bold" aria-hidden="true" />
              </a>
            </MagneticButton>
          </motion.div>

          <motion.div
            initial={reduce ? false : { opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ type: "spring", stiffness: 120, damping: 22, delay: 0.34 }}
            className="mt-7 flex items-center gap-3 rounded-2xl border border-white/[0.08] bg-[#13131C]/90 p-3"
          >
            <div className="relative shrink-0">
              <AnimatePresence>
                {escCount > 0 && !reduce && (
                  <motion.span
                    key={escCount}
                    initial={{ scale: 0.9, opacity: 0.75 }}
                    animate={{ scale: 1.55, opacity: 0 }}
                    transition={{ duration: 0.55, ease: "easeOut" }}
                    className="pointer-events-none absolute inset-0 rounded-xl border border-[#FF5A1F]"
                  />
                )}
              </AnimatePresence>
              <motion.button
                type="button"
                onClick={triggerEsc}
                animate={
                  pressed
                    ? { y: 3, scale: 0.94 }
                    : { y: 0, scale: 1 }
                }
                whileHover={reduce ? undefined : { y: -1 }}
                transition={{ type: "spring", stiffness: 420, damping: 22 }}
                className="relative flex h-10 min-w-[54px] items-center justify-center rounded-xl border border-[#FF5A1F]/40 bg-gradient-to-b from-[#FF6D38] to-[#D9410C] px-3 font-mono text-[12px] font-bold tracking-wider text-white shadow-[0_4px_0_#7F2205]"
              >
                ESC
              </motion.button>
            </div>

            <div className="min-w-0 flex-1">
              <AnimatePresence mode="wait">
                <motion.p
                  key={escCount}
                  initial={reduce ? false : { opacity: 0, y: 6 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={reduce ? undefined : { opacity: 0, y: -6 }}
                  transition={{ duration: 0.18 }}
                  className="m-0 text-[12.5px] leading-snug text-[#9E9EA9]"
                >
                  {statusText}
                </motion.p>
              </AnimatePresence>
            </div>
          </motion.div>
        </div>

        <motion.div
          style={{ y: parallaxY }}
          initial={reduce ? false : { opacity: 0, scale: 0.96, y: 20 }}
          animate={{ opacity: 1, scale: 1, y: 0 }}
          transition={{ type: "spring", stiffness: 100, damping: 20, delay: 0.12 }}
          className="relative lg:col-span-7"
        >
          <div
            aria-hidden="true"
            className="pointer-events-none absolute -inset-3 rounded-3xl bg-[radial-gradient(ellipse_at_50%_100%,rgba(255,90,31,0.34),transparent_65%)] blur-2xl"
          />

          <TiltSpotlightCard
            spotlightColor="rgba(255, 90, 31, 0.18)"
            className="relative overflow-hidden rounded-2xl border border-white/[0.12] bg-[#13131C] p-2 shadow-[0_30px_80px_-20px_rgba(0,0,0,0.85)]"
          >
            <img
              src="/images/feature-hero.webp"
              alt="gofree macOS 菜单栏主弹窗、占一事与休息提醒全功能总览"
              width={1600}
              height={900}
              fetchPriority="high"
              decoding="sync"
              className="block aspect-video w-full rounded-xl object-cover"
            />
          </TiltSpotlightCard>
        </motion.div>
      </div>
    </section>
  );
}
