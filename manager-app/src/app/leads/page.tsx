import Link from "next/link";
import { ChevronRight, Inbox } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";
import {
  formLabels,
  leadStatuses,
  leadStatusSchema,
  listLeads,
  originalBundle,
  receivedAt,
  sourceUrl,
} from "@/lib/leads";

export default async function LeadsPage({
  searchParams,
}: {
  searchParams: Promise<{ status?: string; page?: string }>;
}) {
  const params = await searchParams;
  const status = leadStatusSchema.safeParse(params.status).data;
  const page = /^\d{1,6}$/.test(params.page ?? "") ? Number(params.page) || 1 : 1;
  const { rows, linked, hasNext } = await listLeads(page, status);
  const pageLink = (number: number) => `/leads?page=${number}${status ? "&status=" + status : ""}`;
  return (
    <div className="mx-auto max-w-7xl space-y-5">
      <h1 className="text-3xl font-semibold tracking-tight">Заявки с сайта</h1>
      <nav aria-label="Статус заявки" className="flex flex-wrap gap-1">
        {Object.entries({ all: "Все", ...leadStatuses }).map(([key, label]) => {
          const active = key === (status ?? "all");
          return (
            <Link
              key={key}
              href={key === "all" ? "/leads" : `/leads?status=${key}`}
              aria-current={active ? "page" : undefined}
              className={`inline-flex min-h-11 items-center rounded-xl px-3 text-sm font-medium ${active ? "bg-slate-950 text-white" : "text-slate-600 hover:bg-slate-100"}`}
            >
              {label}
            </Link>
          );
        })}
      </nav>
      <Card className="divide-y divide-slate-100 overflow-hidden">
        {rows.length === 0 && (
          <div className="p-10 text-center text-slate-500">
            <Inbox className="mx-auto mb-3 size-7" />
            {status || page > 1 ? "Заявок по этому запросу нет" : "Заявок с сайта пока нет"}
          </div>
        )}
        {rows.map((lead) => {
          const url = sourceUrl(lead);
          const bundle = originalBundle(lead);
          const estimate = linked.get(lead.id);
          return (
            <Link
              href={`/leads/${lead.id}`}
              key={lead.id}
              className="grid grid-cols-[1fr_auto] items-center gap-x-3 gap-y-2 p-4 text-sm hover:bg-slate-50 lg:grid-cols-[1fr_1fr_1fr_7rem_auto] lg:p-5"
            >
              <div className="min-w-0">
                <div className="truncate font-semibold">{lead.payload.customerName}</div>
                <div className="mt-1 text-slate-600">
                  {lead.payload.phone || lead.payload.email}
                </div>
              </div>
              <div className="justify-self-end lg:col-start-4 lg:row-start-1">
                <Badge
                  className={
                    lead.status === "new"
                      ? "bg-emerald-100 text-emerald-800"
                      : lead.status === "in_progress"
                        ? "bg-amber-100 text-amber-900"
                        : ""
                  }
                >
                  {lead.status ? leadStatuses[lead.status] : "Без статуса"}
                </Badge>
              </div>
              <div className="min-w-0">
                <div>{formLabels[lead.form_variant]}</div>
                <div className="mt-1 truncate text-slate-500">{url}</div>
              </div>
              <div className="col-span-2 min-w-0 lg:col-span-1">
                <div className="truncate">
                  {bundle?.name ??
                    (lead.payload.bundleId ? "Комплект недоступен" : "Без комплекта")}
                </div>
                <div className="mt-1 text-xs text-slate-500">
                  {receivedAt(lead.created_at)}
                  {estimate && ` · ${estimate}`}
                </div>
              </div>
              <ChevronRight
                aria-hidden
                className="col-start-2 row-start-2 size-4 justify-self-end text-slate-400 lg:col-start-5 lg:row-start-1"
              />
            </Link>
          );
        })}
      </Card>
      {(page > 1 || hasNext) && (
        <nav className="flex items-center justify-between text-sm" aria-label="Страницы">
          {page > 1 && (
            <Link className="py-3" href={pageLink(page - 1)}>
              ← Назад
            </Link>
          )}
          <span className="mx-auto text-slate-500">Страница {page}</span>
          {hasNext && (
            <Link className="py-3" href={pageLink(page + 1)}>
              Далее →
            </Link>
          )}
        </nav>
      )}
    </div>
  );
}
