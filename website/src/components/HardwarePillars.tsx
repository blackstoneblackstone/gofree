import { motion, useReducedMotion } from "motion/react";
import { CountUpNumber } from "./MotionPrimitives";

const METRICS = [
  {
    value: 0,
    suffix: " Electron",
    label: "纯原生 SwiftUI",
    detail: "零框架臃肿开销，浅色与深色模式无缝切换",
  },
  {
    value: 25,
    suffix: " 段",
    label: "AI 真人无缝短片",
    detail: "分步循环引导，弹窗收起即暂停解码零耗电",
  },
  {
    value: 228,
    suffix: " 项",
    label: "内置全链路自检",
    detail: "农历算法、六十四卦与小歇记录持续校验",
  },
  {
    value: 100,
    suffix: "%",
    label: "数据只留本机",
    detail: "往占记录、小歇历史、API Key 与歌单本地落盘",
  },
];

export function HardwarePillars() {
  const reduce = useReducedMotion();

  return (
    <section
      aria-label="核心工程特性"
      className="mx-auto max-w-[1280px] px-4 py-10 sm:px-6 lg:px-8"
    >
      <div className="grid grid-cols-1 gap-6 border-y border-white/[0.08] py-8 sm:grid-cols-2 lg:grid-cols-4 lg:gap-0 lg:divide-x lg:divide-white/[0.08]">
        {METRICS.map((item, idx) => (
          <motion.div
            key={item.label}
            initial={reduce ? false : { opacity: 0, y: 16 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, amount: 0.4 }}
            transition={{
              type: "spring",
              stiffness: 120,
              damping: 22,
              delay: idx * 0.06,
            }}
            className="group lg:px-7 first:lg:pl-0 last:lg:pr-0"
          >
            <div className="flex items-baseline gap-2">
              <span
                className={`font-mono text-3xl font-bold tracking-tight sm:text-4xl ${
                  idx === 3 ? "text-[#FF5A1F]" : "text-[#F7F7FA]"
                }`}
              >
                <CountUpNumber value={item.value} suffix={item.suffix} />
              </span>
            </div>
            <p className="mt-2 text-[14.5px] font-semibold text-[#F7F7FA]">
              {item.label}
            </p>
            <p className="mt-1 text-[13px] leading-relaxed text-[#9E9EA9]">
              {item.detail}
            </p>
            <div className="mt-3 h-[2px] w-8 origin-left bg-[#FF5A1F]/40 transition-all duration-300 group-hover:w-16 group-hover:bg-[#FF5A1F]" />
          </motion.div>
        ))}
      </div>
    </section>
  );
}
