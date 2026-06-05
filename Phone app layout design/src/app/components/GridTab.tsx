import { useNavigate } from "react-router";
import { Layers, Zap, Shield, Smartphone } from "lucide-react";

export function GridTab() {
  const navigate = useNavigate();

  const GRID_CARDS = [
    { id: 1, title: "Analytics", icon: <Layers className="w-6 h-6 text-blue-500" />, color: "bg-blue-500/10" },
    { id: 2, title: "Performance", icon: <Zap className="w-6 h-6 text-amber-500" />, color: "bg-amber-500/10" },
    { id: 3, title: "Security", icon: <Shield className="w-6 h-6 text-emerald-500" />, color: "bg-emerald-500/10" },
    { id: 4, title: "Devices", icon: <Smartphone className="w-6 h-6 text-violet-500" />, color: "bg-violet-500/10" },
  ];

  return (
    <div className="p-5 space-y-6 pb-8">
      <div className="space-y-1">
        <h2 className="text-3xl font-bold tracking-tight text-foreground">Modules</h2>
        <p className="text-muted-foreground">Select a tool to dive into specifics.</p>
      </div>

      {/* 4 Card Layout */}
      <div className="grid grid-cols-2 gap-4">
        {GRID_CARDS.map(card => (
            <div 
              key={card.id} 
              onClick={() => navigate('/loading')} 
              className="bg-card border border-border/50 rounded-2xl p-6 shadow-sm hover:shadow-md transition-all cursor-pointer flex flex-col items-center text-center gap-4 active:scale-95 group"
            >
              <div className={`p-4 rounded-full ${card.color} group-hover:scale-110 transition-transform`}>
                {card.icon}
              </div>
              <h3 className="font-semibold text-sm">{card.title}</h3>
            </div>
        ))}
      </div>

      {/* Text Box Below */}
      <div className="mt-8 space-y-3">
        <label className="text-sm font-semibold text-foreground ml-1">Quick Notes</label>
        <textarea 
          rows={5}
          placeholder="Jot down some ideas here..."
          className="w-full p-4 bg-muted/30 border border-border/50 rounded-2xl focus:outline-none focus:bg-background focus:ring-2 focus:ring-primary/20 focus:border-primary/30 transition-all shadow-sm resize-none text-sm leading-relaxed"
        />
      </div>
    </div>
  );
}
