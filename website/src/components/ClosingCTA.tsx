import { motion, useReducedMotion } from "motion/react";
import { ArrowUpRight, DownloadSimple } from "@phosphor-icons/react";
import { RELEASE_URL, REPO_URL } from "../data/content";
import { MagneticButton } from "./MotionPrimitives";

export function ClosingCTA() {
  const reduce = useReducedMotion();

  return (
    <section className="mx-auto max-w-[1280px] px-4 pt-6 pb-16 sm:px-6 lg:px-8">
      <motion.div
        initial={reduce ? false : { opacity: 0, y: 20 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, amount: 0.3 }}
        transition={{ type: "spring", stiffness: 110, damping: 22 }}
        className="relative overflow-hidden rounded-2xl border border-white/[0.1] bg-[#13131C] p-7 sm:p-10"
      >
        <motion.div
          aria-hidden="true"
          animate={
            reduce
              ? undefined
              : {
                  opacity: [0.35, 0.65, 0.35],
                  scale: [1, 1.06, 1],
                }
          }
          transition={{ duration: 6, repeat: Infinity, ease: "easeInOut" }}
          className="pointer-events-none absolute -top-24 -right-24 h-72 w-72 rounded-full bg-[radial-gradient(circle,rgba(255,90,31,0.28),transparent_68%)] blur-2xl"
        />

        <div className="relative flex flex-col items-start justify-between gap-6 lg:flex-row lg:items-center">
          <div className="flex items-start gap-4 sm:items-center">
            <motion.img
              animate={
                reduce
                  ? undefined
                  : {
                      y: [0, -5, 0],
                    }
              }
              transition={{ duration: 3.6, repeat: Infinity, ease: "easeInOut" }}
              src="/images/icon.webp"
              alt="gofree 应用图标"
              width={58}
              height={58}
              className="h-14 w-14 shrink-0 rounded-2xl object-cover ring-1 ring-white/15"
            />
            <div>
              <h2 className="text-2xl font-bold tracking-tight text-[#F7F7FA] sm:text-3xl">
                按下 ESC，把自由还给自己
              </h2>
              <p className="mt-1.5 text-[14.5px] text-[#9E9EA9]">
                macOS 15.0+（Apple Silicon / Intel） · MIT 开源协议 · 无广告、无后台上报
              </p>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <MagneticButton>
              <a
                href={RELEASE_URL}
                target="_blank"
                rel="noreferrer"
                className="btn-sheen inline-flex items-center gap-2 whitespace-nowrap rounded-xl bg-[#E04710] px-5 py-3 text-[15px] font-semibold text-white shadow-[0_10px_28px_-8px_rgba(255,90,31,0.55)] transition-colors hover:bg-[#FF5A1F]"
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
          </div>
        </div>
      </motion.div>
    </section>
  );
}

export function Footer() {
  return (
    <footer className="border-t border-white/[0.07] bg-[#0B0B10]">
      <div className="mx-auto flex max-w-[1280px] flex-col justify-between gap-4 px-4 py-8 text-[13px] text-[#6D6D7A] sm:px-6 md:flex-row md:items-center lg:px-8">
        <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
          <span className="font-semibold text-[#F7F7FA]">gofree</span>
          <span>MIT License</span>
          <span>数据来源：6tail/lunar-swift · Open-Meteo · holiday-cn · 《高岛易断》</span>
        </div>
        <p className="m-0">
          免责声明：占卦与财经事件数据仅供日常参考与学习研究，不构成任何投资、医疗或法律建议。
        </p>
      </div>
    </footer>
  );
}
