import { useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "motion/react";
import { FEATURE_TABS } from "../data/content";
import { TiltSpotlightCard } from "./MotionPrimitives";

export function FeatureStage() {
  const [activeId, setActiveId] = useState(FEATURE_TABS[0].id);
  const reduce = useReducedMotion();
  const activeTab =
    FEATURE_TABS.find((t) => t.id === activeId) ?? FEATURE_TABS[0];

  return (
    <section
      id="features"
      className="mx-auto max-w-[1280px] px-4 py-16 sm:px-6 lg:px-8 lg:py-22"
    >
      <motion.div
        initial={reduce ? false : { opacity: 0, y: 16 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, amount: 0.35 }}
        transition={{ type: "spring", stiffness: 120, damping: 22 }}
        className="max-w-[65ch]"
      >
        <h2 className="text-3xl font-bold tracking-tight text-[#F7F7FA] sm:text-4xl">
          点开菜单栏，一屏看完今天真正关心的事
        </h2>
        <p className="mt-3 text-[15.5px] leading-relaxed text-[#9E9EA9]">
          把黄历、美股财报、古法易占与工作心流音乐收敛进同一个轻量常驻面板，需要时呼出，用完即走。
        </p>
      </motion.div>

      <div
        role="tablist"
        aria-label="核心功能切换"
        className="mt-7 inline-flex flex-wrap gap-1.5 rounded-2xl border border-white/[0.08] bg-[#13131C] p-1.5"
      >
        {FEATURE_TABS.map((tab) => {
          const selected = tab.id === activeTab.id;
          return (
            <button
              key={tab.id}
              type="button"
              role="tab"
              aria-selected={selected}
              onClick={() => setActiveId(tab.id)}
              className={`relative whitespace-nowrap rounded-xl px-4 py-2 text-[13.5px] font-semibold transition-colors ${
                selected ? "text-white" : "text-[#9E9EA9] hover:text-[#F7F7FA]"
              }`}
            >
              {selected && (
                <motion.span
                  layoutId="activeFeatureTab"
                  transition={{ type: "spring", stiffness: 360, damping: 28 }}
                  className="absolute inset-0 rounded-xl bg-[#E04710]"
                />
              )}
              <span className="relative z-10">{tab.label}</span>
            </button>
          );
        })}
      </div>

      <TiltSpotlightCard
        spotlightColor="rgba(255, 90, 31, 0.12)"
        maxTilt={2.2}
        className="mt-6 rounded-2xl border border-white/[0.09] bg-[#13131C] p-4 sm:p-6"
      >
        <AnimatePresence mode="wait">
          <motion.div
            key={activeTab.id}
            initial={reduce ? false : { opacity: 0, y: 12, scale: 0.99 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={reduce ? undefined : { opacity: 0, y: -10, scale: 0.99 }}
            transition={{ type: "spring", stiffness: 190, damping: 24 }}
          >
            <div className="overflow-hidden rounded-xl border border-white/[0.08] bg-[#0B0B10]">
              <img
                src={activeTab.image}
                alt={activeTab.alt}
                width={1600}
                height={900}
                loading="lazy"
                className="block aspect-video w-full object-cover"
              />
            </div>

            <div className="mt-6 grid grid-cols-1 gap-6 lg:grid-cols-12">
              <div className="lg:col-span-5">
                <h3 className="text-xl font-bold text-[#F7F7FA]">
                  {activeTab.title}
                </h3>
                <p className="mt-2 text-[14.5px] leading-relaxed text-[#9E9EA9]">
                  {activeTab.summary}
                </p>
              </div>

              <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-3 lg:col-span-7">
                {activeTab.points.map((point, i) => (
                  <motion.div
                    key={point.title}
                    initial={reduce ? false : { opacity: 0, y: 10 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: i * 0.05, duration: 0.25 }}
                    className="rounded-xl border border-white/[0.06] bg-[#1A1A26] p-4 transition-colors hover:border-[#FF5A1F]/35"
                  >
                    <h4 className="text-[14px] font-bold text-[#F7F7FA]">
                      {point.title}
                    </h4>
                    <p className="mt-1.5 text-[13px] leading-relaxed text-[#9E9EA9]">
                      {point.detail}
                    </p>
                  </motion.div>
                ))}
              </div>
            </div>
          </motion.div>
        </AnimatePresence>
      </TiltSpotlightCard>
    </section>
  );
}
