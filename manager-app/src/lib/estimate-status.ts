export const estimateStatusLabels: Record<string, string> = {
  draft: "Черновик",
  calculated: "Готова",
  approved: "Подтверждена",
  rejected: "Отклонена",
};

export const estimateStatusClasses: Record<string, string> = {
  draft: "bg-slate-100 text-slate-700",
  calculated: "bg-amber-100 text-amber-800",
  approved: "bg-emerald-100 text-emerald-800",
  rejected: "bg-red-100 text-red-800",
};
