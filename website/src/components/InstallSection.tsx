import { useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "motion/react";
import { Check, Copy } from "@phosphor-icons/react";
import { QUARANTINE_CMD, RELEASE_URL } from "../data/content";

const STEPS = [
  {
    step: "01",
    title: "下载最新版 DMG",
    detail: "从 GitHub Releases 获取通用构建包（支持 Apple Silicon 与 Intel Mac，要求 macOS 15.0 Sequoia 及以上）。",
  },
  {
    step: "02",
    title: "拖入 Applications",
    detail: "双击挂载 DMG 映像，将 gofree.app 拖入系统「应用程序」文件夹即可。",
  },
  {
    step: "03",
    title: "首次启动放行",
    detail: "应用使用 ad-hoc 本地签名，在系统设置隐私与安全性点击「仍要打开」，或执行下方命令。",
  },
];

export function InstallSection() {
  const [copyState, setCopyState] = useState<"idle" | "copied" | "error">("idle");
  const reduce = useReducedMotion();

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(QUARANTINE_CMD);
      setCopyState("copied");
      window.setTimeout(() => setCopyState("idle"), 2000);
    } catch {
      setCopyState("error");
      window.setTimeout(() => setCopyState("idle"), 2500);
    }
  };

  return (
    <section
      id="install"
      className="mx-auto max-w-[1280px] px-4 py-16 sm:px-6 lg:px-8 lg:py-22"
    >
      <motion.div
        initial={reduce ? false : { opacity: 0, y: 16 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, amount: 0.35 }}
        transition={{ type: "spring", stiffness: 120, damping: 22 }}
        className="max-w-[65ch]"
      >
        <p className="font-mono text-[11.5px] font-medium uppercase tracking-[0.14em] text-[#FF5A1F]">
          快速开始
        </p>
        <h2 className="mt-2.5 text-3xl font-bold tracking-tight text-[#F7F7FA] sm:text-4xl">
          三步装进你的菜单栏
        </h2>
        <p className="mt-3 text-[15.5px] leading-relaxed text-[#9E9EA9]">
          无需注册账号，无需付费订阅。开源代码与离线资源随包直装，打开即用。
        </p>
      </motion.div>

      <div className="mt-8 grid grid-cols-1 gap-5 md:grid-cols-3">
        {STEPS.map((item, idx) => (
          <motion.div
            key={item.step}
            initial={reduce ? false : { opacity: 0, y: 18 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, amount: 0.3 }}
            whileHover={reduce ? undefined : { y: -3 }}
            transition={{
              type: "spring",
              stiffness: 130,
              damping: 22,
              delay: idx * 0.06,
            }}
            className="rounded-2xl border border-white/[0.08] bg-[#13131C] p-6 transition-colors hover:border-[#FF5A1F]/35"
          >
            <span className="font-mono text-[13px] font-bold text-[#FF5A1F]">
              STEP {item.step}
            </span>
            <h3 className="mt-2 text-[17px] font-bold text-[#F7F7FA]">
              {item.title}
            </h3>
            <p className="mt-2 text-[14px] leading-relaxed text-[#9E9EA9]">
              {item.detail}
            </p>
          </motion.div>
        ))}
      </div>

      <motion.div
        initial={reduce ? false : { opacity: 0, y: 14 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, amount: 0.35 }}
        transition={{ type: "spring", stiffness: 120, damping: 22 }}
        className="mt-5 flex flex-col justify-between gap-3 rounded-2xl border border-white/[0.09] bg-[#1A1A26] p-4 sm:flex-row sm:items-center sm:px-5"
      >
        <div className="min-w-0">
          <p className="text-[12px] font-semibold text-[#9E9EA9]">
            Gatekeeper 终端放行命令（如遇首次打开拦截）
          </p>
          <code className="mt-1 block overflow-x-auto text-[13px] font-medium text-[#F7F7FA]">
            {QUARANTINE_CMD}
          </code>
        </div>

        <div className="flex shrink-0 items-center gap-2.5">
          <button
            type="button"
            onClick={handleCopy}
            className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-xl border border-white/10 bg-[#13131C] px-3.5 py-2 text-[13px] font-semibold text-[#F7F7FA] transition-all hover:border-white/25 active:scale-95"
          >
            <AnimatePresence mode="wait">
              {copyState === "copied" ? (
                <motion.span
                  key="copied"
                  initial={reduce ? false : { scale: 0.85, opacity: 0 }}
                  animate={{ scale: 1, opacity: 1 }}
                  exit={reduce ? undefined : { scale: 0.85, opacity: 0 }}
                  transition={{ duration: 0.15 }}
                  className="inline-flex items-center gap-1.5 text-[#9CEE42]"
                >
                  <Check size={15} weight="bold" aria-hidden="true" />
                  <span>已复制</span>
                </motion.span>
              ) : (
                <motion.span
                  key="idle"
                  initial={reduce ? false : { scale: 0.85, opacity: 0 }}
                  animate={{ scale: 1, opacity: 1 }}
                  exit={reduce ? undefined : { scale: 0.85, opacity: 0 }}
                  transition={{ duration: 0.15 }}
                  className="inline-flex items-center gap-1.5"
                >
                  <Copy size={15} weight="bold" aria-hidden="true" />
                  <span>{copyState === "error" ? "请手动复制" : "复制命令"}</span>
                </motion.span>
              )}
            </AnimatePresence>
          </button>

          <a
            href={RELEASE_URL}
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center whitespace-nowrap rounded-xl border border-[#FF5A1F]/30 bg-[#FF5A1F]/10 px-3.5 py-2 text-[13px] font-semibold text-[#FF7238] transition-colors hover:bg-[#FF5A1F]/20"
          >
            前往 Releases
          </a>
        </div>
      </motion.div>
    </section>
  );
}
