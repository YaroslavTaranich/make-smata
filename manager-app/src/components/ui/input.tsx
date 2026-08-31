import * as React from "react";
import { cn } from "@/lib/utils";

export function Input({ className, step, ...props }: React.InputHTMLAttributes<HTMLInputElement>) {
  return (
    <input
      className={cn(
        "h-11 w-full rounded-xl border border-slate-200 bg-white px-3 text-base text-slate-950 outline-none placeholder:text-slate-400 focus:border-slate-400 focus:ring-2 focus:ring-slate-100 sm:h-10 sm:text-sm",
        className,
      )}
      step={props.type === "number" ? (step ?? 1) : step}
      {...props}
    />
  );
}

export function Select({ className, ...props }: React.SelectHTMLAttributes<HTMLSelectElement>) {
  return (
    <select
      className={cn(
        "h-11 w-full rounded-xl border border-slate-200 bg-white px-3 text-base text-slate-950 outline-none focus:border-slate-400 focus:ring-2 focus:ring-slate-100 sm:h-10 sm:text-sm",
        className,
      )}
      {...props}
    />
  );
}
