"use client";

import * as React from "react";
import { useActionState, useEffect } from "react";
import { useFormStatus } from "react-dom";
import Link from "next/link";
import { CheckCircle2, LoaderCircle, Save, Trash2, TriangleAlert } from "lucide-react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { initialActionState, type ActionState } from "@/lib/action-state";

type ServerAction = (state: ActionState, formData: FormData) => Promise<ActionState>;

export function ActionForm({
  action,
  className,
  children,
  onSuccess,
}: {
  action: ServerAction;
  className?: string;
  children: React.ReactNode;
  onSuccess?: () => void;
}) {
  const [state, formAction] = useActionState(action, initialActionState);
  useEffect(() => {
    if (state.status === "success" && state.nonce) onSuccess?.();
  }, [state.status, state.nonce, onSuccess]);
  return (
    <>
      <form action={formAction} className={className}>
        {children}
      </form>
      {Boolean(state.nonce) && (
        <div
          key={state.nonce}
          role={state.status === "error" ? "alert" : "status"}
          className={cn(
            "toast-notification fixed inset-x-4 bottom-24 z-50 flex items-center gap-3 rounded-2xl px-4 py-3 text-sm font-medium text-white shadow-xl sm:inset-x-auto sm:bottom-6 sm:right-6 sm:max-w-sm",
            state.status === "success" ? "bg-emerald-700" : "bg-rose-700",
          )}
        >
          {state.status === "success" ? (
            <CheckCircle2 className="size-5 shrink-0" />
          ) : (
            <TriangleAlert className="size-5 shrink-0" />
          )}
          <span>
            {state.message}
            {state.href && (
              <Link href={state.href} className="ml-2 underline underline-offset-4">
                Открыть
              </Link>
            )}
          </span>
        </div>
      )}
    </>
  );
}

export function DeleteButton({
  label = "Удалить",
  showLabel = false,
  className,
}: {
  label?: string;
  showLabel?: boolean;
  className?: string;
}) {
  const { pending } = useFormStatus();
  return (
    <Button
      type="submit"
      disabled={pending}
      variant="outline"
      className={cn("border-rose-200 text-rose-700 hover:bg-rose-50", className)}
      onClick={(event) => {
        if (!window.confirm(`${label}?`)) event.preventDefault();
      }}
    >
      {pending ? <LoaderCircle className="size-4 animate-spin" /> : <Trash2 className="size-4" />}
      <span className={showLabel ? undefined : "sr-only"}>{label}</span>
    </Button>
  );
}

export function SubmitButton({
  children = "Сохранить",
  compact = false,
  className,
}: {
  children?: React.ReactNode;
  compact?: boolean;
  className?: string;
}) {
  const { pending } = useFormStatus();
  return (
    <Button
      disabled={pending}
      size={compact ? "sm" : "default"}
      className={cn(compact && "size-10 px-0", className)}
      title={typeof children === "string" ? children : "Сохранить"}
    >
      {pending ? (
        <LoaderCircle className="size-4 animate-spin" />
      ) : compact ? (
        <Save className="size-4" />
      ) : (
        children
      )}
    </Button>
  );
}
