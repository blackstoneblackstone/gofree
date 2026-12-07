import { useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "motion/react";
import { DownloadSimple, List, X } from "@phosphor-icons/react";
import { RELEASE_URL } from "../data/content";
import { MagneticButton } from "./MotionPrimitives";

const NAV_LINKS = [
  { label: "核心功能", href: "#features" },
  { label: "AI 休息", href: "#ai-rest" },
  { label: "身心充电", href: "#wellness" },
  { label: "安装指南", href: "#install" },
];

export function Navbar() {
  const [open, setOpen] = useState(false);
  const reduce = useReducedMotion();

  return (
    <header className="sticky top-0 z-50 px-3 pt-3 sm:px-6">
      <motion.div
        initial={reduce ? false : { opacity: 0, y: -14 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ type: "spring", stiffness: 140, damping: 22 }}
        className="mx-auto flex h-[62px] max-w-[1180px] items-center justify-between rounded-2xl border border-white/[0.09] bg-[#13131C]/80 px-4 shadow-[0_14px_40px_-14px_rgba(0,0,0,0.6)] backdrop-blur-xl sm:px-5"
      >
        <a
          href="#"
          className="group flex shrink-0 items-center gap-2.5 text-[#F7F7FA] no-underline"
        >
          <motion.img
            whileHover={reduce ? undefined : { rotate: -8, scale: 1.08 }}
            transition={{ type: "spring", stiffness: 320, damping: 16 }}
            src="/images/icon.webp"
            alt="gofree 图标"
            width={30}
            height={30}
            className="h-[30px] w-[30px] rounded-lg object-cover ring-1 ring-white/15"
          />
          <span className="text-[17px] font-bold tracking-tight">gofree</span>
          <span className="rounded-md border border-white/10 bg-white/[0.05] px-1.5 py-0.5 font-mono text-[10px] font-semibold tracking-wider text-[#9E9EA9] transition-colors group-hover:border-[#FF5A1F]/40 group-hover:text-[#FF5A1F]">
            ESC
          </span>
        </a>

        <nav aria-label="主导航" className="hidden items-center gap-7 md:flex">
          {NAV_LINKS.map((item) => (
            <a
              key={item.href}
              href={item.href}
              className="whitespace-nowrap text-[13.5px] font-medium text-[#9E9EA9] transition-colors hover:text-[#F7F7FA]"
            >
              {item.label}
            </a>
          ))}
        </nav>

        <div className="flex items-center gap-2.5">
          <MagneticButton className="hidden sm:inline-block">
            <a
              href={RELEASE_URL}
              target="_blank"
              rel="noreferrer"
              className="btn-sheen inline-flex items-center gap-2 whitespace-nowrap rounded-xl bg-[#E04710] px-4 py-2 text-[13.5px] font-semibold text-white transition-colors hover:bg-[#FF5A1F]"
            >
              <DownloadSimple size={15} weight="bold" aria-hidden="true" />
              <span>下载 macOS 版</span>
            </a>
          </MagneticButton>

          <button
            type="button"
            aria-label={open ? "收起导航菜单" : "展开导航菜单"}
            aria-expanded={open}
            onClick={() => setOpen((v) => !v)}
            className="inline-flex h-9 w-9 items-center justify-center rounded-xl border border-white/10 bg-white/[0.05] text-[#F7F7FA] md:hidden"
          >
            {open ? <X size={18} weight="bold" /> : <List size={18} weight="bold" />}
          </button>
        </div>
      </motion.div>

      <AnimatePresence>
        {open && (
          <motion.div
            initial={reduce ? false : { opacity: 0, y: -10, scale: 0.98 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={reduce ? undefined : { opacity: 0, y: -8, scale: 0.98 }}
            transition={{ duration: 0.18 }}
            className="mx-auto mt-2 max-w-[1180px] rounded-2xl border border-white/10 bg-[#13131C]/95 p-4 backdrop-blur-xl md:hidden"
          >
            <div className="flex flex-col gap-2">
              {NAV_LINKS.map((item) => (
                <a
                  key={item.href}
                  href={item.href}
                  onClick={() => setOpen(false)}
                  className="rounded-xl px-3 py-2.5 text-[15px] font-medium text-[#F7F7FA] hover:bg-white/[0.06]"
                >
                  {item.label}
                </a>
              ))}
              <a
                href={RELEASE_URL}
                target="_blank"
                rel="noreferrer"
                className="mt-1 inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-xl bg-[#E04710] px-4 py-2.5 text-[14px] font-semibold text-white"
              >
                <DownloadSimple size={16} weight="bold" aria-hidden="true" />
                <span>下载 macOS 版</span>
              </a>
            </div>
          </motion.div>
        )}
      </AnimatePresence>
    </header>
  );
}
