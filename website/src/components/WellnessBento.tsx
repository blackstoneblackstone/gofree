import { useEffect, useState } from "react";
import { motion, useReducedMotion } from "motion/react";
import { TiltSpotlightCard } from "./MotionPrimitives";

const WAVE_HEIGHTS = [0.38, 0.72, 0.54, 0.94, 0.65, 0.85, 0.42, 0.78, 0.98, 0.6, 0.82, 0.48];

function BreathingPacePill() {
  const reduce = useReducedMotion();
  const [phase, setPhase] = useState<"inhale" | "exhale">("inhale");

  useEffect(() => {
    if (reduce) return;
    let timeoutId: number;
    const cycle = (next: "inhale" | "exhale") => {
      setPhase(next);
      timeoutId = window.setTimeout(
        () => cycle(next === "inhale" ? "exhale" : "inhale"),
        next === "inhale" ? 4000 : 6000
      );
    };
    timeoutId = window.setTimeout(() => cycle("exhale"), 4000);
    return () => window.clearTimeout(timeoutId);
  }, [reduce]);

  return (
    <div className="mt-5 inline-flex items-center gap-3 rounded-xl border border-white/[0.08] bg-[#1A1A26] px-3.5 py-2">
      <div className="relative flex h-6 w-6 items-center justify-center">
        <motion.span
          animate={
            reduce
              ? undefined
              : {
                  scale: phase === "inhale" ? 1.25 : 0.72,
                  opacity: phase === "inhale" ? 0.9 : 0.45,
                }
          }
          transition={{ duration: phase === "inhale" ? 4 : 6, ease: "easeInOut" }}
          className="h-4 w-4 rounded-full bg-[#9CEE42]/30 ring-2 ring-[#9CEE42]"
        />
      </div>
      <div className="text-[12.5px]">
        <span className="font-semibold text-[#9CEE42]">
          {phase === "inhale" ? "吸气 4 秒" : "呼气 6 秒"}
        </span>
        <span className="ml-2 text-[#9E9EA9]">离屏语音口令同步节拍</span>
      </div>
    </div>
  );
}

export function WellnessBento() {
  const reduce = useReducedMotion();

  return (
    <section
      id="wellness"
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
          不止提醒休息，更把全天身心恢复串成闭环
        </h2>
        <p className="mt-3 text-[15.5px] leading-relaxed text-[#9E9EA9]">
          午间 20 分钟 NSDR、古法易筋经十二式跟练，以及细粒度的小歇行为记录，各自独立又彼此防打扰联动。
        </p>
      </motion.div>

      <div className="mt-8 grid grid-cols-1 gap-5 lg:grid-cols-12">
        <motion.div
          initial={reduce ? false : { opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.2 }}
          transition={{ type: "spring", stiffness: 110, damping: 22 }}
          className="lg:col-span-12"
        >
          <TiltSpotlightCard
            spotlightColor="rgba(156, 238, 66, 0.11)"
            maxTilt={2}
            className="grid grid-cols-1 items-center gap-6 rounded-2xl border border-white/[0.09] bg-[#13131C] p-5 sm:p-6 lg:grid-cols-12"
          >
            <div className="lg:col-span-5">
              <span className="inline-block rounded-full border border-[#9CEE42]/30 bg-[#9CEE42]/10 px-3 py-1 text-[12px] font-semibold text-[#9CEE42]">
                双视角古法导引
              </span>
              <h3 className="mt-3 text-2xl font-bold text-[#F7F7FA]">
                易筋经十二式跟练
              </h3>
              <p className="mt-2.5 text-[14.5px] leading-relaxed text-[#9E9EA9]">
                收录韦驮献杵、摘星换斗、倒拽九牛尾等完整十二式，针对肩颈僵硬与久坐腰背酸胀调理。支持实拍动图与 12 套 Blender 3D 人偶自由旋转视角一键切换。
              </p>

              <BreathingPacePill />

              <div className="mt-4 flex flex-wrap gap-2">
                <span className="rounded-full border border-white/[0.07] bg-[#1A1A26] px-3 py-1 text-[12px] font-medium text-[#9E9EA9]">
                  30 / 60 / 90 秒灵活单式时长
                </span>
                <span className="rounded-full border border-white/[0.07] bg-[#1A1A26] px-3 py-1 text-[12px] font-medium text-[#9E9EA9]">
                  跟练期间自动静默休息弹窗
                </span>
              </div>
            </div>

            <div className="overflow-hidden rounded-xl border border-white/[0.08] bg-[#0B0B10] lg:col-span-7">
              <img
                src="/images/feature-yijinjing.webp"
                alt="gofree 易筋经十二式双视角跟练界面"
                width={1600}
                height={900}
                loading="lazy"
                className="block aspect-video w-full object-cover"
              />
            </div>
          </TiltSpotlightCard>
        </motion.div>

        <motion.div
          initial={reduce ? false : { opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.2 }}
          transition={{ type: "spring", stiffness: 110, damping: 22, delay: 0.05 }}
          className="lg:col-span-6"
        >
          <TiltSpotlightCard
            spotlightColor="rgba(255, 90, 31, 0.12)"
            maxTilt={3}
            className="flex h-full flex-col justify-between rounded-2xl border border-white/[0.09] bg-[#1A1A26] p-5 sm:p-6"
          >
            <div>
              <div className="flex flex-wrap gap-2">
                <span className="rounded-full bg-[#FF5A1F]/15 px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#FF7238]">
                  超时忙死了
                </span>
                <span className="rounded-full bg-[#9CEE42]/15 px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#9CEE42]">
                  提前完成
                </span>
                <span className="rounded-full bg-white/[0.08] px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#9E9EA9]">
                  投屏自动静默
                </span>
              </div>
              <h3 className="mt-3 text-xl font-bold text-[#F7F7FA]">
                30 秒未点自动隐藏，每次操作全记录
              </h3>
              <p className="mt-2 text-[14px] leading-relaxed text-[#9E9EA9]">
                小歇浮窗弹出后，若 30 秒内忙于工作未点击，自动收起并默认记录为「超时忙死了」；开始休息、提前完成、10 分钟延后、换一个或取消也全部落盘到本机历史卡片。
              </p>
            </div>
            <div className="mt-5 overflow-hidden rounded-xl border border-white/[0.08] bg-[#0B0B10]">
              <img
                src="/images/feature-rest-reminder.webp"
                alt="gofree 定时休息分步演示与行为记录界面"
                width={1600}
                height={900}
                loading="lazy"
                className="block aspect-video w-full object-cover"
              />
            </div>
          </TiltSpotlightCard>
        </motion.div>

        <motion.div
          initial={reduce ? false : { opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.2 }}
          transition={{ type: "spring", stiffness: 110, damping: 22, delay: 0.1 }}
          className="lg:col-span-6"
        >
          <TiltSpotlightCard
            spotlightColor="rgba(156, 238, 66, 0.11)"
            maxTilt={3}
            className="flex h-full flex-col justify-between rounded-2xl border border-white/[0.09] bg-[#13131C] p-5 sm:p-6"
          >
            <div>
              <div className="flex items-center justify-between gap-3">
                <span className="font-mono text-[11.5px] font-semibold text-[#9CEE42]">
                  528Hz YOGA NIDRA · OFFLINE
                </span>
                <div
                  aria-hidden="true"
                  className="flex h-5 items-end gap-1"
                >
                  {WAVE_HEIGHTS.map((h, i) => (
                    <motion.span
                      key={i}
                      animate={
                        reduce
                          ? { scaleY: h }
                          : {
                              scaleY: [h * 0.45, h, h * 0.6],
                            }
                      }
                      transition={
                        reduce
                          ? undefined
                          : {
                              repeat: Infinity,
                              repeatType: "mirror",
                              duration: 0.9 + (i % 4) * 0.25,
                              delay: i * 0.08,
                              ease: "easeInOut",
                            }
                      }
                      className="h-5 w-[3px] origin-bottom rounded-full bg-[#9CEE42]/80"
                    />
                  ))}
                </div>
              </div>
              <h3 className="mt-3 text-xl font-bold text-[#F7F7FA]">
                午休 NSDR · 20 分钟四阶段深度修复
              </h3>
              <p className="mt-2 text-[14px] leading-relaxed text-[#9E9EA9]">
                内置完整 20 分钟 528Hz Yoga Nidra 中文引导音频与 4 阶段实景短片，免联网即开即听，告别趴睡压手臂与午睡过长后的昏沉。
              </p>
            </div>
            <div className="mt-5 overflow-hidden rounded-xl border border-white/[0.08] bg-[#0B0B10]">
              <img
                src="/images/feature-lunch-nap.webp"
                alt="gofree 午休 NSDR 工作台界面"
                width={1600}
                height={900}
                loading="lazy"
                className="block aspect-video w-full object-cover"
              />
            </div>
          </TiltSpotlightCard>
        </motion.div>
      </div>
    </section>
  );
}
