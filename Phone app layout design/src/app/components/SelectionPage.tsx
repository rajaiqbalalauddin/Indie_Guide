import { useState } from "react";
import { useNavigate, useLocation } from "react-router";
import { ArrowLeft, Check, Swords, Crosshair, Zap, Flag, ChevronRight } from "lucide-react";

interface Question {
  id: string;
  question: string;
  choices: { id: string; label: string; desc: string; icon: React.ReactNode; color: string }[];
}

const QUESTIONS: Question[] = [
  {
    id: "genre",
    question: "What is the genre of your game?",
    choices: [
      { id: "rpg", label: "RPG", desc: "Rich story & character growth", icon: <Swords className="w-6 h-6" />, color: "from-violet-500 to-purple-600" },
      { id: "fps", label: "FPS", desc: "Fast-paced first-person action", icon: <Crosshair className="w-6 h-6" />, color: "from-red-500 to-rose-600" },
      { id: "action", label: "Action", desc: "High-energy combat gameplay", icon: <Zap className="w-6 h-6" />, color: "from-amber-500 to-orange-500" },
      { id: "platformer", label: "Platformer", desc: "Jump & traverse the world", icon: <Flag className="w-6 h-6" />, color: "from-emerald-500 to-teal-500" },
    ],
  },
];

export function SelectionPage() {
  const navigate = useNavigate();
  const [selected, setSelected] = useState<string | null>(null);
  const [custom, setCustom] = useState("");
  const [error, setError] = useState(false);

  const question = QUESTIONS[0];

  const handleSubmit = () => {
    const answer = selected || custom.trim();
    if (!answer) {
      setError(true);
      return;
    }
    navigate("/loading", { state: { genre: selected ? question.choices.find(c => c.id === selected)?.label : custom.trim() } });
  };

  return (
    <div className="flex flex-col h-full w-full overflow-hidden bg-background">
      {/* App Bar */}
      <header className="pt-12 pb-3 px-5 flex items-center gap-3 bg-background/70 backdrop-blur-xl border-b border-border/40 z-10 shrink-0">
        <button
          onClick={() => navigate("/")}
          className="p-2 -ml-2 text-foreground/70 hover:text-primary transition-colors rounded-full hover:bg-muted"
          aria-label="Go back"
        >
          <ArrowLeft className="w-5 h-5" />
        </button>
        <div>
          <h1 className="font-semibold text-base tracking-tight leading-tight">Game Setup</h1>
          <p className="text-xs text-muted-foreground">Step 1 of 1</p>
        </div>
      </header>

      {/* Content */}
      <div className="flex-1 overflow-y-auto hide-scrollbar p-5 space-y-6 pb-8">
        {/* Question */}
        <div className="space-y-1 pt-2">
          <p className="text-xs font-semibold text-primary uppercase tracking-widest">Genre</p>
          <h2 className="text-xl font-bold text-foreground leading-snug">{question.question}</h2>
          <p className="text-sm text-muted-foreground">Select one of the options below, or type your own.</p>
        </div>

        {/* Choice Cards Grid */}
        <div className="grid grid-cols-2 gap-3">
          {question.choices.map((choice) => {
            const isSelected = selected === choice.id;
            return (
              <button
                key={choice.id}
                onClick={() => {
                  setSelected(isSelected ? null : choice.id);
                  setCustom("");
                  setError(false);
                }}
                className={`relative flex flex-col items-start p-4 rounded-2xl border-2 text-left transition-all active:scale-95 ${
                  isSelected
                    ? "border-primary bg-primary/8 shadow-md shadow-primary/20"
                    : "border-border/50 bg-card hover:border-primary/40 hover:bg-muted/50"
                }`}
              >
                {/* Selected check */}
                {isSelected && (
                  <div className="absolute top-3 right-3 w-5 h-5 rounded-full bg-primary flex items-center justify-center">
                    <Check className="w-3 h-3 text-white" />
                  </div>
                )}
                {/* Icon */}
                <div className={`mb-3 w-11 h-11 rounded-xl bg-gradient-to-br ${choice.color} flex items-center justify-center text-white shadow-sm`}>
                  {choice.icon}
                </div>
                {/* Text */}
                <span className={`font-bold text-sm ${isSelected ? "text-primary" : "text-foreground"}`}>
                  {choice.label}
                </span>
                <span className="text-xs text-muted-foreground mt-0.5 leading-snug">{choice.desc}</span>
              </button>
            );
          })}
        </div>

        {/* Divider */}
        <div className="flex items-center gap-3">
          <div className="flex-1 h-px bg-border/50" />
          <span className="text-xs text-muted-foreground">or enter custom</span>
          <div className="flex-1 h-px bg-border/50" />
        </div>

        {/* Custom text input */}
        <div>
          <textarea
            value={custom}
            onChange={(e) => {
              setCustom(e.target.value);
              setSelected(null);
              setError(false);
            }}
            placeholder="Describe your own game genre or idea..."
            rows={3}
            className={`w-full px-4 py-3 rounded-2xl bg-muted/50 border resize-none focus:outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary/40 transition-all text-sm text-foreground placeholder:text-muted-foreground ${
              error ? "border-red-400 ring-2 ring-red-200" : "border-border/50"
            }`}
          />
          {error && (
            <p className="text-xs text-red-500 mt-1.5 px-1">Please select a genre or enter a custom one.</p>
          )}
        </div>
      </div>

      {/* Submit Button - Pinned at bottom */}
      <div className="shrink-0 px-5 pb-8 pt-3 bg-background/80 backdrop-blur-md border-t border-border/30">
        <button
          onClick={handleSubmit}
          className="w-full py-4 rounded-2xl bg-gradient-to-r from-primary to-violet-600 text-white font-semibold shadow-lg shadow-primary/30 hover:opacity-90 active:scale-95 transition-all flex items-center justify-center gap-2"
        >
          Analyze My Game
          <ChevronRight className="w-5 h-5" />
        </button>
      </div>
    </div>
  );
}
