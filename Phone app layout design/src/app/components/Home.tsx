import { Gamepad2, Sparkles, ChevronRight } from "lucide-react";
import { useNavigate } from "react-router";

export function Home() {
  const navigate = useNavigate();

  return (
    <div className="flex flex-col items-center justify-between h-full p-6 pb-10">
      {/* Hero illustration / icon */}
      <div className="flex-1 flex flex-col items-center justify-center gap-8 text-center w-full max-w-xs mx-auto">
        {/* Animated icon cluster */}
        <div className="relative">
          <div className="w-28 h-28 rounded-3xl bg-gradient-to-br from-primary to-violet-600 flex items-center justify-center shadow-2xl shadow-primary/40">
            <Gamepad2 className="w-14 h-14 text-white" />
          </div>
          {/* Floating sparkle */}
          <div className="absolute -top-3 -right-3 w-10 h-10 rounded-2xl bg-amber-400/90 flex items-center justify-center shadow-lg animate-bounce">
            <Sparkles className="w-5 h-5 text-white" />
          </div>
          {/* Subtle ring */}
          <div className="absolute -inset-3 rounded-[2rem] border-2 border-primary/20 animate-pulse" />
        </div>

        {/* Greeting text */}
        <div className="space-y-3">
          <h2 className="text-3xl font-bold tracking-tight text-foreground leading-tight">
            Welcome to<br />
            <span className="text-primary">GameForge AI</span>
          </h2>
          <p className="text-muted-foreground leading-relaxed">
            Your expert guide to designing and building your dream game — step by step.
          </p>
        </div>

        {/* Feature hints */}
        <div className="w-full space-y-2.5">
          {[
            "Answer a few simple questions",
            "Get a tailored game design plan",
            "Start building with confidence",
          ].map((hint, i) => (
            <div
              key={i}
              className="flex items-center gap-3 px-4 py-3 rounded-2xl bg-muted/50 border border-border/40"
            >
              <div className="w-6 h-6 rounded-full bg-primary/15 flex items-center justify-center shrink-0">
                <span className="text-primary text-xs font-bold">{i + 1}</span>
              </div>
              <p className="text-sm text-foreground/80">{hint}</p>
            </div>
          ))}
        </div>
      </div>

      {/* CTA Button */}
      <div className="w-full max-w-xs mt-8">
        <button
          onClick={() => navigate("/selection")}
          className="w-full py-4 rounded-2xl bg-gradient-to-r from-primary to-violet-600 text-white font-semibold shadow-lg shadow-primary/30 hover:opacity-90 active:scale-95 transition-all flex items-center justify-center gap-2"
        >
          Get Started
          <ChevronRight className="w-5 h-5" />
        </button>
        <p className="text-center text-xs text-muted-foreground mt-3">
          Takes less than 2 minutes
        </p>
      </div>
    </div>
  );
}
