import { useNavigate, useLocation } from "react-router";
import { Home, Sparkles, Map, Users, Cpu, ChevronRight } from "lucide-react";

const GENRE_TIPS: Record<string, { desc: string; tips: string[] }> = {
  RPG: {
    desc: "A Role-Playing Game with deep narrative and character progression.",
    tips: ["Design a rich world with lore and factions", "Create a branching dialogue system", "Build a skill tree & inventory system"],
  },
  FPS: {
    desc: "A First-Person Shooter focused on fast, precise combat.",
    tips: ["Optimize hit detection and player movement", "Design balanced weapon loadouts", "Build tight, cover-heavy map layouts"],
  },
  Action: {
    desc: "An action-packed game driven by fast combat and reflexes.",
    tips: ["Focus on responsive, fluid controls", "Design enemy patterns with variety", "Add combo systems and visual feedback"],
  },
  Platformer: {
    desc: "A side-scrolling platformer built on movement and exploration.",
    tips: ["Master jump feel — coyote time & buffer jumps", "Design levels with increasing difficulty curves", "Add collectibles and hidden secrets"],
  },
};

const FALLBACK = {
  desc: "A custom game concept with unique mechanics and vision.",
  tips: ["Define your core loop first — what does the player do every 30 seconds?", "Prototype the most uncertain mechanic early", "Keep scope small for your first milestone"],
};

export function ResultScreen() {
  const navigate = useNavigate();
  const location = useLocation();
  const genre: string = location.state?.genre ?? "Custom";
  const info = GENRE_TIPS[genre] ?? FALLBACK;

  const recommendations = [
    { icon: <Map className="w-5 h-5 text-primary" />, label: "World Design", value: info.tips[0] },
    { icon: <Users className="w-5 h-5 text-emerald-500" />, label: "Gameplay Systems", value: info.tips[1] },
    { icon: <Cpu className="w-5 h-5 text-amber-500" />, label: "Technical Focus", value: info.tips[2] },
  ];

  return (
    <div className="flex flex-col h-full w-full overflow-hidden bg-background">
      {/* Hero banner */}
      <div className="relative shrink-0 pt-14 pb-8 px-6 bg-gradient-to-br from-primary to-violet-700 text-white overflow-hidden">
        {/* Decorative circles */}
        <div className="absolute -top-8 -right-8 w-32 h-32 rounded-full bg-white/10 blur-xl" />
        <div className="absolute -bottom-10 -left-6 w-24 h-24 rounded-full bg-white/10 blur-lg" />

        <div className="relative z-10">
          <div className="flex items-center gap-2 mb-4">
            <div className="w-8 h-8 rounded-xl bg-white/20 flex items-center justify-center">
              <Sparkles className="w-4 h-4 text-white" />
            </div>
            <span className="text-xs font-semibold uppercase tracking-widest text-white/80">Analysis Complete</span>
          </div>
          <h2 className="text-2xl font-bold leading-tight mb-1">Your Game Plan</h2>
          <div className="inline-flex items-center gap-2 bg-white/15 backdrop-blur-sm rounded-full px-3 py-1 mt-1">
            <span className="text-sm font-bold">{genre}</span>
          </div>
          <p className="text-white/80 text-sm mt-3 leading-relaxed">{info.desc}</p>
        </div>
      </div>

      {/* Scrollable recommendations */}
      <div className="flex-1 overflow-y-auto hide-scrollbar p-5 space-y-4">
        <h3 className="font-semibold text-foreground">Recommended Focus Areas</h3>

        {recommendations.map((rec, i) => (
          <div
            key={i}
            className="bg-card border border-border/50 rounded-2xl p-4 shadow-sm flex items-start gap-4"
          >
            <div className="mt-0.5 w-10 h-10 rounded-xl bg-muted/60 flex items-center justify-center shrink-0">
              {rec.icon}
            </div>
            <div>
              <p className="text-xs font-semibold text-muted-foreground uppercase tracking-wide mb-0.5">{rec.label}</p>
              <p className="text-sm text-foreground leading-relaxed">{rec.value}</p>
            </div>
          </div>
        ))}

        {/* Next step card */}
        <div className="relative overflow-hidden rounded-2xl bg-gradient-to-br from-amber-500/90 to-orange-500 p-5 text-white shadow-lg mt-2">
          <div className="relative z-10">
            <p className="text-xs font-semibold uppercase tracking-widest text-white/80 mb-1">Next Step</p>
            <h4 className="font-bold text-base mb-1">Start your GDD</h4>
            <p className="text-white/80 text-xs leading-relaxed">
              A Game Design Document will keep your vision aligned as you build.
            </p>
          </div>
          <div className="absolute -right-6 -bottom-6 w-24 h-24 rounded-full bg-white/10 blur-xl" />
        </div>
      </div>

      {/* Go home button */}
      <div className="shrink-0 px-5 pb-8 pt-3 bg-background/80 backdrop-blur-md border-t border-border/30">
        <button
          onClick={() => navigate("/")}
          className="w-full py-4 rounded-2xl bg-gradient-to-r from-primary to-violet-600 text-white font-semibold shadow-lg shadow-primary/30 hover:opacity-90 active:scale-95 transition-all flex items-center justify-center gap-2"
        >
          <Home className="w-5 h-5" />
          Back to Home
        </button>
      </div>
    </div>
  );
}
