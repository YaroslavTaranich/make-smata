"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  Boxes,
  FileText,
  FolderTree,
  Handshake,
  Inbox,
  LayoutDashboard,
  PackageOpen,
  Settings,
} from "lucide-react";
import { cn } from "@/lib/utils";

const links = [
  ["/", "Обзор", LayoutDashboard],
  ["/catalog", "Каталог", Boxes],
  ["/categories", "Категории", FolderTree],
  ["/partners", "Партнёры", Handshake],
  ["/bundles", "Комплекты", PackageOpen],
  ["/leads", "Заявки", Inbox],
  ["/estimates", "Сметы", FileText],
] as const;

export function Sidebar() {
  const pathname = usePathname();
  return (
    <>
      <header className="flex h-16 items-center gap-3 border-b border-slate-200 bg-white px-4 md:hidden">
        <div className="grid size-9 place-items-center rounded-xl bg-slate-950 text-xs font-bold text-white">
          МС
        </div>
        <div>
          <div className="text-sm font-semibold text-slate-950">Make Smeta</div>
          <div className="text-[11px] text-slate-500">Рабочее место менеджера</div>
        </div>
      </header>
      <aside className="hidden min-h-screen w-64 shrink-0 flex-col border-r border-slate-200 bg-white p-4 md:flex">
        <div className="mb-8 flex items-center gap-3 px-2 py-2">
          <div className="grid size-10 place-items-center rounded-2xl bg-slate-950 text-sm font-bold text-white">
            МС
          </div>
          <div>
            <div className="font-semibold text-slate-950">Make Smeta</div>
            <div className="text-xs text-slate-500">Рабочее место</div>
          </div>
        </div>
        <nav className="space-y-1">
          {links.map(([href, label, Icon]) => {
            const active = href === "/" ? pathname === href : pathname.startsWith(href);
            return (
              <Link
                key={href}
                href={href}
                className={cn(
                  "flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium",
                  active
                    ? "bg-slate-950 text-white"
                    : "text-slate-600 hover:bg-slate-100 hover:text-slate-950",
                )}
              >
                <Icon className="size-4" />
                {label}
              </Link>
            );
          })}
        </nav>
        <div className="mt-auto border-t border-slate-100 pt-4">
          <div className="flex items-center gap-3 rounded-xl px-3 py-2">
            <div className="grid size-8 place-items-center rounded-full bg-emerald-100 text-xs font-semibold text-emerald-800">
              М
            </div>
            <div className="min-w-0">
              <div className="text-sm font-medium text-slate-900">Менеджер</div>
              <div className="text-xs text-slate-500">Рабочая роль</div>
            </div>
            <Settings className="ml-auto size-4 text-slate-400" />
          </div>
        </div>
      </aside>
      <nav
        aria-label="Основная навигация"
        className="fixed inset-x-0 bottom-0 z-40 grid grid-cols-7 border-t border-slate-200 bg-white/95 px-1 pb-[max(0.35rem,env(safe-area-inset-bottom))] pt-1 shadow-[0_-8px_24px_rgba(15,23,42,0.08)] backdrop-blur md:hidden"
      >
        {links.map(([href, label, Icon]) => {
          const active = href === "/" ? pathname === href : pathname.startsWith(href);
          return (
            <Link
              key={href}
              href={href}
              className={cn(
                "flex min-w-0 flex-col items-center gap-1 rounded-xl px-0.5 py-2 text-[10px] font-medium",
                active ? "bg-slate-950 text-white" : "text-slate-500",
              )}
            >
              <Icon className="size-5" />
              <span className="max-w-full truncate">{label}</span>
            </Link>
          );
        })}
      </nav>
    </>
  );
}
