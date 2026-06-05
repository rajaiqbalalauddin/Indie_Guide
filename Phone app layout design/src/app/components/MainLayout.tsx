import { useState } from "react";
import { Outlet, NavLink } from "react-router";
import {
  Menu,
  Bell,
  X,
  Home,
  Compass,
  Bookmark,
  User,
  Settings,
} from "lucide-react";

export function MainLayout() {
  const [sideNavOpen, setSideNavOpen] = useState(false);

  const toggleSideNav = () => setSideNavOpen(!sideNavOpen);

  return (
    <div className="flex flex-col h-full w-full overflow-hidden relative">
      {/* Top Bar - Sleek Glassmorphism */}
      <header className="pt-12 pb-3 px-5 flex items-center justify-between bg-background/70 backdrop-blur-xl border-b border-border/40 z-10 shrink-0">
        <button
          onClick={toggleSideNav}
          className="p-2 -ml-2 text-foreground/70 hover:text-primary transition-colors rounded-full hover:bg-muted"
          aria-label="Toggle menu"
        >
          <Menu className="w-6 h-6" />
        </button>

        <h1 className="font-semibold text-lg tracking-tight">GameForge AI</h1>

        <button
          className="p-2 -mr-2 text-foreground/70 hover:text-primary transition-colors rounded-full hover:bg-muted relative"
          aria-label="Notifications"
        >
          <Bell className="w-6 h-6" />
          <span className="absolute top-2 right-2 w-2 h-2 bg-primary rounded-full border-2 border-background"></span>
        </button>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 overflow-y-auto scrollbar-hide relative z-0">
        <Outlet />
      </main>

      {/* Bottom Navigation Tab Bar */}
      <nav className="shrink-0 bg-background/90 backdrop-blur-2xl border-t border-border/40 flex items-center justify-around pb-6 pt-3 px-4 z-10">
        <NavLink
          to="/"
          className={({ isActive }) => `flex flex-col items-center gap-1 transition-colors ${isActive ? "text-primary" : "text-muted-foreground hover:text-foreground"}`}
        >
          <Home className="w-6 h-6" />
          <span className="text-[10px] font-medium">Home</span>
        </NavLink>

        <button className="flex flex-col items-center gap-1 text-muted-foreground hover:text-foreground transition-colors">
          <Compass className="w-6 h-6" />
          <span className="text-[10px] font-medium">Projects</span>
        </button>

        <button className="flex flex-col items-center gap-1 text-muted-foreground hover:text-foreground transition-colors">
          <User className="w-6 h-6" />
          <span className="text-[10px] font-medium">Profile</span>
        </button>
      </nav>

      {/* Side Navigation Overlay */}
      {sideNavOpen && (
        <div
          className="absolute inset-0 bg-black/40 backdrop-blur-sm z-40 transition-opacity"
          onClick={toggleSideNav}
        />
      )}

      {/* Side Navigation Drawer */}
      <nav
        className={`absolute top-0 left-0 h-full w-[280px] bg-card border-r border-border/50 shadow-2xl z-50 transform transition-transform duration-400 cubic-bezier(0.16, 1, 0.3, 1) flex flex-col ${
          sideNavOpen ? "translate-x-0" : "-translate-x-full"
        }`}
      >
        {/* User Profile Header */}
        <div className="pt-14 pb-6 px-6 bg-gradient-to-b from-muted/50 to-transparent relative">
          <button
            onClick={toggleSideNav}
            className="absolute top-12 right-4 p-2 text-muted-foreground hover:text-foreground bg-background rounded-full shadow-sm"
            aria-label="Close menu"
          >
            <X className="w-4 h-4" />
          </button>
          <div className="mb-4 relative inline-block">
            <img 
              src="https://images.unsplash.com/photo-1625241152315-4a698f74ceb7?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxwb3J0cmFpdCUyMHNtaWxpbmclMjBwZXJzb258ZW58MXx8fHwxNzgwNDcwMTE0fDA&ixlib=rb-4.1.0&q=80&w=1080" 
              alt="Jane Doe" 
              className="w-16 h-16 rounded-full object-cover border-2 border-background shadow-md"
            />
            <div className="absolute bottom-0 right-0 w-4 h-4 bg-emerald-500 rounded-full border-2 border-background"></div>
          </div>
          <div>
            <h2 className="font-bold text-xl text-foreground">Developer</h2>
            <p className="text-sm text-muted-foreground">Game Creator</p>
          </div>
        </div>

        {/* Navigation Menu Items */}
        <div className="flex-1 overflow-y-auto py-2 px-3 space-y-1">
          <NavItem icon={<Home className="w-5 h-5" />} label="Home" active />
          <NavItem icon={<Compass className="w-5 h-5" />} label="My Projects" />
          <NavItem icon={<Bookmark className="w-5 h-5" />} label="Saved Plans" badge="3" />

          <div className="my-4 pt-4 border-t border-border/50 px-3 text-xs font-semibold text-muted-foreground uppercase tracking-wider">
            Account
          </div>

          <NavItem icon={<User className="w-5 h-5" />} label="Profile" />
          <NavItem icon={<Settings className="w-5 h-5" />} label="Settings" />
        </div>
        
        {/* Footer inside nav */}
        <div className="p-6 border-t border-border/50 text-xs text-muted-foreground">
          App Version 2.4.1
        </div>
      </nav>
    </div>
  );
}

function NavItem({ icon, label, active = false, badge }: { icon: React.ReactNode; label: string; active?: boolean; badge?: string }) {
  return (
    <button
      className={`w-full px-4 py-3 rounded-xl flex items-center justify-between transition-all ${
        active
          ? "bg-primary/10 text-primary font-medium"
          : "text-muted-foreground hover:bg-muted hover:text-foreground"
      }`}
    >
      <div className="flex items-center gap-3">
        {icon}
        <span>{label}</span>
      </div>
      {badge && (
        <span className="bg-primary text-primary-foreground text-xs font-bold px-2 py-0.5 rounded-full">
          {badge}
        </span>
      )}
    </button>
  );
}
