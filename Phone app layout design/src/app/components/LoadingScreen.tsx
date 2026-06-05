import { useEffect, useState } from "react";
import { useNavigate, useLocation } from "react-router";
import { Loader2 } from "lucide-react";

export function LoadingScreen() {
  const navigate = useNavigate();
  const location = useLocation();
  const [progress, setProgress] = useState(0);

  const genre = location.state?.genre ?? "Custom";

  useEffect(() => {
    const interval = setInterval(() => {
      setProgress(p => {
        if (p >= 100) {
          clearInterval(interval);
          setTimeout(() => navigate("/result", { state: { genre } }), 500);
          return 100;
        }
        return Math.min(p + Math.floor(Math.random() * 12) + 5, 100);
      });
    }, 300);

    return () => clearInterval(interval);
  }, [navigate, genre]);

  const steps = [
    { label: "Analyzing genre", done: progress > 25 },
    { label: "Generating game blueprint", done: progress > 55 },
    { label: "Crafting recommendations", done: progress > 85 },
  ];

  return (
    <div className="flex-1 h-full w-full flex flex-col items-center justify-center p-8 bg-background relative overflow-hidden">
      {/* Background blobs */}
      <div className="absolute top-1/4 -left-12 w-48 h-48 bg-primary/10 rounded-full blur-3xl animate-pulse" />
      <div className="absolute bottom-1/4 -right-12 w-48 h-48 bg-violet-500/10 rounded-full blur-3xl animate-pulse" style={{ animationDelay: "1s" }} />

      <div className="relative z-10 flex flex-col items-center w-full max-w-[260px]">
        {/* Spinning Icon */}
        <div className="w-20 h-20 mb-8 rounded-3xl bg-primary/10 flex items-center justify-center shadow-inner relative">
          <Loader2 className="w-8 h-8 text-primary animate-spin" />
        </div>

        <h2 className="text-2xl font-bold mb-1 tracking-tight text-foreground">Analyzing...</h2>
        <p className="text-muted-foreground text-sm mb-8 text-center">
          Building your <span className="text-primary font-semibold">{genre}</span> game plan
        </p>

        {/* Progress Bar */}
        <div className="w-full mb-6">
          <div className="h-2.5 w-full bg-muted/80 rounded-full overflow-hidden shadow-inner">
            <div
              className="h-full bg-gradient-to-r from-primary to-violet-500 rounded-full transition-all duration-300 ease-out"
              style={{ width: `${progress}%` }}
            />
          </div>
          <div className="flex justify-between mt-2 text-xs font-semibold text-muted-foreground">
            <span>Processing</span>
            <span>{progress}%</span>
          </div>
        </div>

        {/* Step checklist */}
        <div className="w-full space-y-2.5">
          {steps.map((step, i) => (
            <div key={i} className="flex items-center gap-3">
              <div className={`w-5 h-5 rounded-full flex items-center justify-center shrink-0 transition-all duration-500 ${step.done ? "bg-primary" : "bg-muted border border-border"}`}>
                {step.done && (
                  <svg className="w-3 h-3 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={3}>
                    <path strokeLinecap="round" strokeLinejoin="round" d="M5 13l4 4L19 7" />
                  </svg>
                )}
              </div>
              <span className={`text-sm transition-colors duration-300 ${step.done ? "text-foreground font-medium" : "text-muted-foreground"}`}>
                {step.label}
              </span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
