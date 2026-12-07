import { MotionConfig } from "motion/react";
import { ScrollProgressBar } from "./components/MotionPrimitives";
import { Navbar } from "./components/Navbar";
import { Hero } from "./components/Hero";
import { HardwarePillars } from "./components/HardwarePillars";
import { FeatureStage } from "./components/FeatureStage";
import { RestVideoShowcase } from "./components/RestVideoShowcase";
import { WellnessBento } from "./components/WellnessBento";
import { InstallSection } from "./components/InstallSection";
import { ClosingCTA, Footer } from "./components/ClosingCTA";

export function App() {
  return (
    <MotionConfig reducedMotion="user">
      <div className="obsidian-grid min-h-[100dvh] bg-[#0B0B10] text-[#F7F7FA]">
        <ScrollProgressBar />
        <Navbar />
        <main>
          <Hero />
          <HardwarePillars />
          <FeatureStage />
          <RestVideoShowcase />
          <WellnessBento />
          <InstallSection />
          <ClosingCTA />
        </main>
        <Footer />
      </div>
    </MotionConfig>
  );
}

export default App;
