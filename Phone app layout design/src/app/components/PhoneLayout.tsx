import { Outlet } from "react-router";

export function PhoneLayout() {
  return (
    <div className="min-h-screen w-full bg-gradient-to-br from-violet-100 to-fuchsia-50 dark:from-violet-950 dark:to-fuchsia-950 flex items-center justify-center p-4 sm:p-8">
      {/* Device Mockup Frame */}
      <div className="relative w-full max-w-[390px] h-[844px] max-h-[90vh] bg-background rounded-[3rem] shadow-2xl ring-[12px] ring-slate-900 dark:ring-black overflow-hidden flex flex-col">
        
        {/* Hardware Notch / Dynamic Island */}
        <div className="absolute top-0 inset-x-0 h-8 flex justify-center z-[100] pointer-events-none">
          <div className="w-32 h-7 bg-slate-900 dark:bg-black rounded-b-3xl"></div>
        </div>

        <Outlet />
        
      </div>
      
      {/* Global utility style for hiding scrollbar but allowing scroll */}
      <style>{`
        .hide-scrollbar::-webkit-scrollbar {
          display: none;
        }
        .hide-scrollbar {
          -ms-overflow-style: none;
          scrollbar-width: none;
        }
      `}</style>
    </div>
  );
}
