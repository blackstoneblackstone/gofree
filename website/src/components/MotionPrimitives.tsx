import { useEffect, useRef, useState, type ReactNode } from "react";
import {
  animate,
  motion,
  useInView,
  useMotionTemplate,
  useMotionValue,
  useReducedMotion,
  useScroll,
  useSpring,
} from "motion/react";

export function ScrollProgressBar() {
  const { scrollYProgress } = useScroll();
  const scaleX = useSpring(scrollYProgress, {
    stiffness: 180,
    damping: 26,
    restDelta: 0.001,
  });

  return (
    <motion.div
      aria-hidden="true"
      style={{ scaleX }}
      className="fixed top-0 right-0 left-0 z-[60] h-[2px] origin-left bg-gradient-to-r from-[#FF5A1F] via-[#FF7A45] to-[#9CEE42]"
    />
  );
}

interface MagneticProps {
  children: ReactNode;
  className?: string;
}

export function MagneticButton({ children, className = "" }: MagneticProps) {
  const ref = useRef<HTMLDivElement | null>(null);
  const reduce = useReducedMotion();
  const x = useMotionValue(0);
  const y = useMotionValue(0);
  const sx = useSpring(x, { stiffness: 240, damping: 18 });
  const sy = useSpring(y, { stiffness: 240, damping: 18 });

  const handleMove = (e: React.PointerEvent<HTMLDivElement>) => {
    if (reduce || e.pointerType !== "mouse" || !ref.current) return;
    const rect = ref.current.getBoundingClientRect();
    const dx = ((e.clientX - (rect.left + rect.width / 2)) / rect.width) * 10;
    const dy = ((e.clientY - (rect.top + rect.height / 2)) / rect.height) * 8;
    x.set(dx);
    y.set(dy);
  };

  const handleLeave = () => {
    x.set(0);
    y.set(0);
  };

  return (
    <motion.div
      ref={ref}
      style={reduce ? undefined : { x: sx, y: sy }}
      onPointerMove={handleMove}
      onPointerLeave={handleLeave}
      whileTap={reduce ? undefined : { scale: 0.96 }}
      className={`inline-block ${className}`}
    >
      {children}
    </motion.div>
  );
}

interface TiltSpotlightCardProps {
  children: ReactNode;
  className?: string;
  spotlightColor?: string;
  maxTilt?: number;
}

export function TiltSpotlightCard({
  children,
  className = "",
  spotlightColor = "rgba(255, 90, 31, 0.15)",
  maxTilt = 4.5,
}: TiltSpotlightCardProps) {
  const ref = useRef<HTMLDivElement | null>(null);
  const reduce = useReducedMotion();
  const rotateX = useMotionValue(0);
  const rotateY = useMotionValue(0);
  const spotX = useMotionValue(50);
  const spotY = useMotionValue(50);
  const spotOpacity = useMotionValue(0);

  const sRotateX = useSpring(rotateX, { stiffness: 180, damping: 22 });
  const sRotateY = useSpring(rotateY, { stiffness: 180, damping: 22 });
  const sOpacity = useSpring(spotOpacity, { stiffness: 200, damping: 25 });

  const background = useMotionTemplate`radial-gradient(460px circle at ${spotX}% ${spotY}%, ${spotlightColor}, transparent 68%)`;

  const handleMove = (e: React.PointerEvent<HTMLDivElement>) => {
    if (reduce || e.pointerType !== "mouse" || !ref.current) return;
    const rect = ref.current.getBoundingClientRect();
    const px = (e.clientX - rect.left) / rect.width;
    const py = (e.clientY - rect.top) / rect.height;
    spotX.set(px * 100);
    spotY.set(py * 100);
    spotOpacity.set(1);
    rotateY.set((px - 0.5) * maxTilt * 2);
    rotateX.set((0.5 - py) * maxTilt * 2);
  };

  const handleLeave = () => {
    spotOpacity.set(0);
    rotateX.set(0);
    rotateY.set(0);
  };

  return (
    <motion.div
      ref={ref}
      onPointerMove={handleMove}
      onPointerLeave={handleLeave}
      style={
        reduce
          ? undefined
          : {
              transformPerspective: 1100,
              rotateX: sRotateX,
              rotateY: sRotateY,
            }
      }
      className={`relative will-change-transform ${className}`}
    >
      {!reduce && (
        <motion.div
          aria-hidden="true"
          style={{ background, opacity: sOpacity }}
          className="pointer-events-none absolute inset-0 z-10 rounded-[inherit]"
        />
      )}
      {children}
    </motion.div>
  );
}

interface CountUpNumberProps {
  value: number;
  suffix?: string;
}

export function CountUpNumber({ value, suffix = "" }: CountUpNumberProps) {
  const ref = useRef<HTMLSpanElement | null>(null);
  const inView = useInView(ref, { once: true, amount: 0.5 });
  const reduce = useReducedMotion();
  const [display, setDisplay] = useState(reduce ? value : 0);

  useEffect(() => {
    if (!inView || reduce) {
      setDisplay(value);
      return;
    }
    const controls = animate(0, value, {
      duration: 1.05,
      ease: [0.22, 1, 0.36, 1],
      onUpdate(latest) {
        setDisplay(Math.round(latest));
      },
    });
    return () => controls.stop();
  }, [inView, reduce, value]);

  return (
    <span ref={ref} className="tabular-nums">
      {display}
      {suffix}
    </span>
  );
}
