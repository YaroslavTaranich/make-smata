import Link from "next/link";
import { Copy, FileText, Plus } from "lucide-react";
import { createEstimate, duplicateEstimate } from "@/app/actions";
import { ActionForm, SubmitButton } from "@/components/action-form";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { directus } from "@/lib/directus";
import { estimateStatusClasses, estimateStatusLabels } from "@/lib/estimate-status";
import { money } from "@/lib/utils";

type Estimate = {
  id: string;
  public_id: string;
  customer_name: string | null;
  status: string;
  total_rub: string;
  created_at: string;
  original_request: string;
  event_date: string | null;
};

export default async function EstimatesPage() {
  const { data } = await directus<Estimate[]>("/items/estimates?limit=50&sort=-created_at");
  return (
    <div className="mx-auto max-w-7xl space-y-7">
      <header>
        <h1 className="text-3xl font-semibold tracking-tight">Сметы</h1>
        <p className="mt-2 text-slate-500">
          Создавайте вручную или копируйте готовую смету в новый независимый черновик.
        </p>
      </header>
      <div className="grid gap-3 md:hidden">
        {data.map((estimate) => (
          <Card key={estimate.id}>
            <CardContent className="pt-4">
              <div className="flex items-start justify-between gap-3">
                <div className="min-w-0">
                  <Link href={`/estimates/${estimate.id}`} className="font-semibold text-slate-950">
                    {estimate.public_id}
                  </Link>
                  <div className="mt-1 truncate text-sm text-slate-600">
                    {estimate.customer_name || "Без имени"}
                  </div>
                </div>
                <Badge className={estimateStatusClasses[estimate.status]}>
                  {estimateStatusLabels[estimate.status] || estimate.status}
                </Badge>
              </div>
              <div className="mt-4 grid grid-cols-2 gap-3 rounded-xl bg-slate-50 p-3 text-sm">
                <div>
                  <div className="text-xs text-slate-500">Сумма</div>
                  <div className="mt-1 font-semibold">{money(estimate.total_rub)}</div>
                </div>
                <div>
                  <div className="text-xs text-slate-500">Мероприятие</div>
                  <div className="mt-1 font-medium">
                    {estimate.event_date
                      ? new Intl.DateTimeFormat("ru-RU").format(new Date(estimate.event_date))
                      : "Не указано"}
                  </div>
                </div>
              </div>
              <div className="mt-4 grid grid-cols-2 gap-2">
                <Link
                  href={`/estimates/${estimate.id}`}
                  className="inline-flex h-11 items-center justify-center rounded-xl border border-slate-200 bg-white text-sm font-semibold"
                >
                  Открыть
                </Link>
                <ActionForm action={duplicateEstimate}>
                  <input type="hidden" name="id" value={estimate.id} />
                  <SubmitButton className="w-full">
                    <Copy className="size-4" />
                    Копировать
                  </SubmitButton>
                </ActionForm>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>
      <div className="hidden overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm md:block">
        <table className="w-full min-w-[900px] text-left text-sm">
          <thead className="bg-slate-50 text-xs uppercase tracking-wide text-slate-500">
            <tr>
              <th className="px-5 py-3">Номер</th>
              <th className="px-5 py-3">Клиент</th>
              <th className="px-5 py-3">Статус</th>
              <th className="px-5 py-3">Сумма</th>
              <th className="px-5 py-3">Мероприятие</th>
              <th className="px-5 py-3"></th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {data.map((estimate) => (
              <tr key={estimate.id}>
                <td className="px-5 py-4">
                  <Link
                    href={`/estimates/${estimate.id}`}
                    className="font-semibold text-slate-950 hover:underline"
                  >
                    {estimate.public_id}
                  </Link>
                </td>
                <td className="px-5 py-4">{estimate.customer_name || "Без имени"}</td>
                <td className="px-5 py-4">
                  <Badge className={estimateStatusClasses[estimate.status]}>
                    {estimateStatusLabels[estimate.status] || estimate.status}
                  </Badge>
                </td>
                <td className="px-5 py-4 font-medium">{money(estimate.total_rub)}</td>
                <td className="px-5 py-4 text-slate-500">
                  {estimate.event_date
                    ? new Intl.DateTimeFormat("ru-RU").format(new Date(estimate.event_date))
                    : "Дата не указана"}
                </td>
                <td className="px-5 py-3">
                  <div className="flex justify-end gap-2">
                    <Link href={`/estimates/${estimate.id}`}>
                      <Button variant="outline">Открыть</Button>
                    </Link>
                    <ActionForm action={duplicateEstimate}>
                      <input type="hidden" name="id" value={estimate.id} />
                      <SubmitButton>
                        <Copy className="size-4" />
                        Копировать
                      </SubmitButton>
                    </ActionForm>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {data.length === 0 && (
        <div className="rounded-2xl border border-slate-200 bg-white p-10 text-center text-slate-500">
          <FileText className="mx-auto mb-3 size-8" />
          Смет пока нет — создайте первый черновик ниже.
        </div>
      )}

      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Plus className="size-5" />
            Новая ручная смета
          </CardTitle>
        </CardHeader>
        <CardContent>
          <ActionForm action={createEstimate} className="grid gap-4 md:grid-cols-2">
            <label className="text-xs text-slate-500">
              Клиент
              <Input
                name="customer_name"
                required
                placeholder="Компания или имя"
                className="mt-1"
              />
            </label>
            <label className="text-xs text-slate-500">
              Тип мероприятия
              <Input name="event_type" placeholder="Конференция, свадьба…" className="mt-1" />
            </label>
            <label className="text-xs text-slate-500">
              Email
              <Input
                name="customer_email"
                type="email"
                placeholder="client@example.com"
                className="mt-1"
              />
            </label>
            <label className="text-xs text-slate-500">
              Телефон
              <Input name="customer_phone" placeholder="+7…" className="mt-1" />
            </label>
            <label className="text-xs text-slate-500">
              Дата
              <Input name="event_date" type="date" className="mt-1" />
            </label>
            <div className="grid grid-cols-2 gap-3">
              <label className="text-xs text-slate-500">
                Гостей
                <Input name="guests_count" type="number" min="0" className="mt-1" />
              </label>
              <label className="text-xs text-slate-500">
                Дней аренды
                <Input
                  name="duration_days"
                  type="number"
                  min="1"
                  defaultValue="1"
                  className="mt-1"
                />
              </label>
            </div>
            <label className="text-xs text-slate-500 md:col-span-2">
              Заявка
              <textarea
                name="original_request"
                required
                minLength={5}
                placeholder="Что требуется на мероприятие"
                className="mt-1 min-h-24 w-full rounded-xl border border-slate-200 p-3 text-sm outline-none focus:border-slate-400 focus:ring-2 focus:ring-slate-100"
              />
            </label>
            <label className="text-xs text-slate-500 md:col-span-2">
              Заметки менеджера
              <textarea
                name="manager_notes"
                className="mt-1 min-h-20 w-full rounded-xl border border-slate-200 p-3 text-sm outline-none focus:border-slate-400"
              />
            </label>
            <div className="md:col-span-2">
              <SubmitButton>Создать и наполнить</SubmitButton>
            </div>
          </ActionForm>
        </CardContent>
      </Card>
    </div>
  );
}
