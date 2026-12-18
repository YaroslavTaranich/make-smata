import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft, Phone, FileText } from "lucide-react";
import { z } from "zod";
import { createLeadEstimate, updateLead } from "@/app/actions";
import { ActionForm, SubmitButton } from "@/components/action-form";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input, Select } from "@/components/ui/input";
import { findWebsiteEstimate } from "@/lib/bundle-estimates";
import { directus } from "@/lib/directus";
import {
  formLabels,
  getLead,
  leadStatuses,
  originalBundle,
  receivedAt,
  sourceUrl,
} from "@/lib/leads";

const textarea =
  "mt-1 min-h-24 w-full rounded-xl border border-slate-200 p-3 text-base text-slate-950 sm:text-sm";

export default async function LeadPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!z.uuid().safeParse(id).success) notFound();
  const [lead, estimate] = await Promise.all([getLead(id), findWebsiteEstimate(id)]);
  if (!lead) notFound();
  const { payload } = lead;
  const bundle = originalBundle(lead);
  const url = sourceUrl(lead);
  const bundles = estimate
    ? []
    : (
        await directus<Array<{ id: string; name: string }>>(
          "/items/bundle_templates?fields=id,name&filter[active][_eq]=true&sort=name,id&limit=-1",
        )
      ).data;
  const details = [
    ["Дата", payload.eventDate?.split("-").reverse().join(".")],
    ["Тип мероприятия", payload.eventType],
    ["Площадка", payload.venue],
    ["Гостей", payload.guests],
    ["Дней аренды", payload.durationDays],
    ["Оборудование", payload.equipment?.join(", ")],
    ["Исполнитель", payload.performer],
    ["Райдер", payload.rider],
    ["Комментарий", payload.comment],
  ] as const;
  return (
    <div className="mx-auto max-w-6xl space-y-5 [overflow-wrap:anywhere]">
      <header>
        <Link
          href="/leads"
          className="inline-flex min-h-11 items-center gap-2 text-sm text-slate-600"
        >
          <ArrowLeft className="size-4" />
          Все заявки
        </Link>
        <h1 className="text-3xl font-semibold tracking-tight">{payload.customerName}</h1>
        <div className="mt-1 text-sm text-slate-500">
          {formLabels[lead.form_variant]} · {receivedAt(lead.created_at)}
        </div>
        <div className="flex flex-wrap gap-x-5 text-sm font-medium">
          {payload.phone && (
            <a className="inline-flex min-h-11 items-center gap-2" href={`tel:${payload.phone}`}>
              <Phone className="size-4" />
              {payload.phone}
            </a>
          )}
          {payload.email && (
            <a className="inline-flex min-h-11 items-center" href={`mailto:${payload.email}`}>
              {payload.email}
            </a>
          )}
        </div>
      </header>
      <div className="grid items-start gap-5 lg:grid-cols-[minmax(0,1fr)_minmax(320px,38%)]">
        <div className="min-w-0 space-y-5">
          <Card>
            <CardHeader>
              <CardTitle>Запрос клиента</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4 text-sm">
              <p className="whitespace-pre-wrap">
                {payload.description || "Клиент оставил контакты без описания."}
              </p>
              <dl className="space-y-2">
                {details.map(
                  ([label, value]) =>
                    value != null &&
                    value !== "" && (
                      <div key={label} className="grid gap-1 sm:grid-cols-[9rem_1fr]">
                        <dt className="text-slate-500">{label}</dt>
                        <dd className="whitespace-pre-wrap">{value}</dd>
                      </div>
                    ),
                )}
              </dl>
              {url && (
                <a
                  href={url}
                  target="_blank"
                  rel="noreferrer"
                  className="block border-t border-slate-100 pt-3 text-slate-600 underline underline-offset-4"
                >
                  {url}
                </a>
              )}
            </CardContent>
          </Card>
          <Card>
            <CardHeader>
              <CardTitle>{bundle?.name || "Комплект"}</CardTitle>
            </CardHeader>
            <CardContent className="text-sm">
              {bundle?.items.length ? (
                <ul className="divide-y divide-slate-100">
                  {bundle.items.map((item) => (
                    <li className="flex justify-between gap-3 py-2" key={item.roleCode}>
                      {item.roleName}
                      <span className="shrink-0 text-slate-600">
                        {item.quantityMode === "fixed" ? `× ${item.baseQuantity}` : "По расчёту"}
                      </span>
                    </li>
                  ))}
                </ul>
              ) : (
                <p className="text-slate-600">
                  {lead.bundle_status === "none"
                    ? "К форме не привязан комплект."
                    : lead.bundle_status === "empty"
                      ? "В комплекте нет позиций."
                      : "Комплект недоступен."}
                </p>
              )}
              {payload.bundleId && (
                <p className="mt-2 text-xs text-slate-500">ID комплекта · {payload.bundleId}</p>
              )}
            </CardContent>
          </Card>
        </div>
        <div className="min-w-0 space-y-5">
          <Card>
            <CardHeader>
              <CardTitle>Обработка заявки</CardTitle>
            </CardHeader>
            <CardContent>
              <ActionForm action={updateLead} className="grid gap-3 text-sm">
                <input type="hidden" name="id" value={id} />
                <label>
                  Статус
                  <Select name="status" defaultValue={lead.status ?? ""} className="mt-1 sm:h-11">
                    {!lead.status && <option value="">Без статуса</option>}
                    {Object.entries(leadStatuses).map(([key, label]) => (
                      <option value={key} key={key}>
                        {label}
                      </option>
                    ))}
                  </Select>
                </label>
                <label>
                  Заметки менеджера
                  <textarea
                    name="manager_notes"
                    className={textarea}
                    defaultValue={lead.manager_notes ?? ""}
                    maxLength={10000}
                  />
                </label>
                <SubmitButton className="h-11">Сохранить</SubmitButton>
              </ActionForm>
            </CardContent>
          </Card>
          <Card>
            <CardHeader>
              <CardTitle>Смета</CardTitle>
            </CardHeader>
            <CardContent>
              {estimate ? (
                <Link
                  href={`/estimates/${estimate.id}`}
                  className="flex min-h-11 items-center justify-center gap-2 rounded-xl bg-slate-950 px-3 text-sm font-semibold text-white"
                >
                  <FileText className="size-4" />
                  Открыть {estimate.public_id}
                </Link>
              ) : (
                <ActionForm action={createLeadEstimate} className="grid min-w-0 gap-3 text-sm">
                  <input type="hidden" name="id" value={id} />
                  <label className="min-w-0">
                    Основа сметы
                    <Select
                      name="selection"
                      className="mt-1 sm:h-11"
                      defaultValue={bundle?.items.length ? "snapshot" : "manual"}
                    >
                      {bundle?.items.length ? (
                        <option value="snapshot">Состав из заявки</option>
                      ) : null}
                      <option value="manual">Вручную, без комплекта</option>
                      <optgroup label="Актуальные комплекты">
                        {bundles.map((item) => (
                          <option key={item.id} value={item.id}>
                            {item.name}
                          </option>
                        ))}
                      </optgroup>
                    </Select>
                  </label>
                  <label>
                    Дней аренды
                    <Input
                      type="number"
                      name="days"
                      required
                      min={1}
                      max={365}
                      defaultValue={payload.durationDays ?? 1}
                      className="mt-1 sm:h-11"
                    />
                  </label>
                  <label>
                    Задача для сметы
                    <textarea
                      name="description"
                      maxLength={10000}
                      className={textarea}
                      defaultValue={payload.description || payload.equipment?.join(", ") || ""}
                      placeholder="Для ручной сметы опишите задачу"
                    />
                  </label>
                  <SubmitButton className="h-11">Создать смету</SubmitButton>
                </ActionForm>
              )}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
