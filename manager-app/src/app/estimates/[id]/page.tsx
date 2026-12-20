import Link from "next/link";
import { Fragment } from "react";
import { ArrowLeft, ClipboardList, Copy, Download, FileSpreadsheet, Plus } from "lucide-react";
import {
  addEstimateItem,
  deleteEstimateItem,
  duplicateEstimate,
  updateEstimateDetails,
  updateEstimateItem,
  updateEstimateStatus,
} from "@/app/actions";
import { ActionForm, DeleteButton, SubmitButton } from "@/components/action-form";
import { CatalogFilter } from "@/components/catalog-filter";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input, Select } from "@/components/ui/input";
import { rentalCoefficient } from "@/lib/bundle-calculation";
import { directus } from "@/lib/directus";
import { estimateStatusClasses, estimateStatusLabels } from "@/lib/estimate-status";
import { groupEstimateItems } from "@/lib/estimate-sections";
import { money } from "@/lib/utils";

type Estimate = {
  website_request_id: string | null;
  id: string;
  public_id: string;
  status: string;
  customer_name: string | null;
  customer_email: string | null;
  customer_phone: string | null;
  original_request: string;
  event_date: string | null;
  event_type: string | null;
  guests_count: number | null;
  duration_days: number;
  subtotal_rub: string;
  discount_rub: string;
  total_rub: string;
  manager_notes: string | null;
  parsed_request?: {
    website?: { title: string; url: string; priceFromRub?: number; reviewRider: boolean };
    venue?: string;
    comment?: string;
    performer?: string;
    rider?: string;
  };
};
type EstimateItem = {
  id: string;
  item_name_snapshot: string;
  item_id_snapshot: string | null;
  quantity: string;
  unit_snapshot: string;
  unit_price_rub: string;
  duration_multiplier: string;
  billing_mode: "standard" | "person_shift";
  uses_rental_coefficients: boolean;
  line_total_rub: string;
  is_manual: boolean;
  warnings?: string[];
  catalog_item_id: {
    category_id: { code: string; name: string; sort_order: number } | null;
  } | null;
};
type Category = { id: string; name: string };
type CatalogItem = {
  id: string;
  item_id: string;
  name: string;
  available_count: string;
  rental_price_day1_rub: string;
  stock_unit: string;
  estimate_billing_mode: "standard" | "person_shift";
  uses_rental_coefficients: boolean;
  category_id: { id: string; name: string };
};

function rentalCoefficientBreakdown(days: number) {
  if (days <= 1) return "1,0";
  if (days === 2) return "1,0 + 0,6";
  if (days === 3) return "1,0 + 0,6 + 0,5";
  return `1,0 + 0,6 + 0,5 + 0,4 × ${days - 3}`;
}

function MobileEstimateItem({
  item,
  estimateId,
  durationDays,
}: {
  item: EstimateItem;
  estimateId: string;
  durationDays: number;
}) {
  return (
    <div className="rounded-xl border border-slate-200 bg-white p-4">
      <div className="font-medium leading-snug">{item.item_name_snapshot}</div>
      <div className="mt-1 break-all text-xs text-slate-500">
        {item.item_id_snapshot || "Ручная позиция"} ·{" "}
        {item.billing_mode === "person_shift"
          ? "персонал"
          : item.is_manual
            ? "добавлена вручную"
            : "из комплекта"}
      </div>
      <ActionForm action={updateEstimateItem} className="mt-4 grid grid-cols-2 gap-3">
        <input type="hidden" name="id" value={item.id} />
        <input type="hidden" name="estimate_id" value={estimateId} />
        <input type="hidden" name="billing_mode" value={item.billing_mode} />
        <label className="text-xs text-slate-500">
          {item.billing_mode === "person_shift" ? "Людей" : "Количество"}
          <Input
            name="quantity"
            type="number"
            min="1"
            step="1"
            defaultValue={Math.round(Number(item.quantity))}
            className="mt-1"
          />
        </label>
        {item.billing_mode === "person_shift" ? (
          <label className="text-xs text-slate-500">
            Смен
            <Input
              name="shift_count"
              type="number"
              min="1"
              step="1"
              defaultValue={Number(item.duration_multiplier)}
              className="mt-1"
            />
          </label>
        ) : (
          <>
            <input type="hidden" name="shift_count" value="1" />
            <div className="rounded-xl bg-slate-50 p-3 text-xs text-slate-500">
              <div>Коэффициент</div>
              <div className="mt-1 text-sm font-semibold text-slate-900">
                ×
                {item.uses_rental_coefficients
                  ? Number(item.duration_multiplier).toLocaleString("ru-RU")
                  : "1"}
              </div>
              {item.uses_rental_coefficients && durationDays > 1 && (
                <div className="mt-1 text-[10px]">{rentalCoefficientBreakdown(durationDays)}</div>
              )}
            </div>
          </>
        )}
        <label className="text-xs text-slate-500">
          Ставка, ₽
          <Input
            name="unit_price_rub"
            type="number"
            min="0"
            step="1"
            defaultValue={Math.round(Number(item.unit_price_rub))}
            className="mt-1"
          />
        </label>
        <div className="rounded-xl bg-slate-950 p-3 text-white">
          <div className="text-[10px] uppercase tracking-wide text-slate-300">Итого</div>
          <div className="mt-1 font-semibold">{money(item.line_total_rub)}</div>
        </div>
        <SubmitButton className="col-span-2 w-full">Сохранить позицию</SubmitButton>
      </ActionForm>
      <ActionForm action={deleteEstimateItem} className="mt-2">
        <input type="hidden" name="id" value={item.id} />
        <input type="hidden" name="estimate_id" value={estimateId} />
        <DeleteButton label="Удалить строку сметы" showLabel className="w-full" />
      </ActionForm>
    </div>
  );
}

export default async function EstimateEditorPage({
  params,
  searchParams,
}: {
  params: Promise<{ id: string }>;
  searchParams: Promise<{ q?: string; category?: string }>;
}) {
  const { id } = await params;
  const { q, category } = await searchParams;
  const catalogQuery = new URLSearchParams({
    limit: "40",
    sort: "name",
    fields:
      "id,item_id,name,available_count,rental_price_day1_rub,stock_unit,estimate_billing_mode,uses_rental_coefficients,category_id.id,category_id.name",
    "filter[active][_eq]": "true",
  });
  if (q) catalogQuery.set("filter[name][_icontains]", q);
  if (category) catalogQuery.set("filter[category_id][_eq]", category);
  const [{ data: estimate }, { data: items }, { data: catalog }, { data: categories }] =
    await Promise.all([
      directus<Estimate>(
        `/items/estimates/${id}?fields=id,website_request_id,public_id,status,customer_name,customer_email,customer_phone,original_request,event_date,event_type,guests_count,duration_days,subtotal_rub,discount_rub,total_rub,manager_notes,parsed_request`,
      ),
      directus<EstimateItem[]>(
        `/items/estimate_items?limit=-1&sort=sort_order,created_at&filter[estimate_id][_eq]=${id}&fields=id,item_name_snapshot,item_id_snapshot,quantity,unit_snapshot,unit_price_rub,duration_multiplier,billing_mode,uses_rental_coefficients,line_total_rub,is_manual,warnings,catalog_item_id.category_id.code,catalog_item_id.category_id.name,catalog_item_id.category_id.sort_order`,
      ),
      directus<CatalogItem[]>(`/items/catalog_items?${catalogQuery}`),
      directus<Category[]>(
        "/items/categories?limit=-1&sort=sort_order,name&filter[active][_eq]=true&fields=id,name",
      ),
    ]);
  const sections = groupEstimateItems(items);
  const request = estimate.parsed_request;
  const website = request?.website;

  return (
    <div className="mx-auto max-w-7xl space-y-7">
      <header>
        <Link
          href="/estimates"
          className="mb-4 inline-flex items-center gap-2 text-sm font-medium text-slate-500 hover:text-slate-950"
        >
          <ArrowLeft className="size-4" />
          Все сметы
        </Link>
        <div className="flex flex-col gap-4 lg:flex-row lg:items-start lg:justify-between">
          <div className="min-w-0">
            <div className="flex flex-wrap items-center gap-3">
              <h1 className="break-all text-3xl font-semibold tracking-tight">
                {estimate.public_id}
              </h1>
              <Badge className={estimateStatusClasses[estimate.status]}>
                {estimateStatusLabels[estimate.status] || estimate.status}
              </Badge>
            </div>
            <p className="mt-2 truncate text-slate-500">
              {estimate.customer_name || "Клиент не указан"}
            </p>
          </div>
          <div className="grid grid-cols-2 gap-2 sm:flex sm:flex-wrap sm:items-center">
            <a
              href={`/api/estimates/${estimate.id}/export/pdf`}
              className="inline-flex h-11 items-center justify-center gap-2 rounded-xl border border-slate-200 bg-white px-3 text-sm font-semibold hover:bg-slate-50 sm:h-10"
            >
              <Download className="size-4" />
              PDF
            </a>
            <a
              href={`/api/estimates/${estimate.id}/export/xlsx`}
              className="inline-flex h-11 items-center justify-center gap-2 rounded-xl border border-slate-200 bg-white px-3 text-sm font-semibold hover:bg-slate-50 sm:h-10"
            >
              <FileSpreadsheet className="size-4" />
              Excel
            </a>
            <a
              href={`/api/estimates/${estimate.id}/export/loading-pdf`}
              className="col-span-2 inline-flex h-11 items-center justify-center gap-2 rounded-xl border border-slate-200 bg-white px-3 text-sm font-semibold hover:bg-slate-50 sm:h-10"
            >
              <ClipboardList className="size-4" />
              Погрузочный PDF
            </a>
            <ActionForm action={duplicateEstimate} className="col-span-2">
              <input type="hidden" name="id" value={estimate.id} />
              <SubmitButton className="w-full">
                <Copy className="size-4" />
                Копировать в черновик
              </SubmitButton>
            </ActionForm>
          </div>
        </div>
      </header>
      {website && (
        <Card>
          <CardHeader>
            <CardTitle>
              {estimate.website_request_id ? (
                <Link
                  className="underline underline-offset-4"
                  href={`/leads/${estimate.website_request_id}`}
                >
                  Заявка с сайта 4stage
                </Link>
              ) : (
                "Заявка с сайта 4stage"
              )}
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-2 break-words">
            <p className="font-medium">{website.title}</p>
            <p>{website.url}</p>
            {website.priceFromRub !== undefined && <p>На сайте от {money(website.priceFromRub)}</p>}
            {website.reviewRider && <p className="font-medium">Уточнить по райдеру</p>}
            {request?.venue && <p>Площадка — {request.venue}</p>}
            {request?.performer && <p>Исполнитель — {request.performer}</p>}
            {request?.comment && <p className="whitespace-pre-wrap">{request.comment}</p>}
            {request?.rider && <p className="whitespace-pre-wrap">Райдер — {request.rider}</p>}
          </CardContent>
        </Card>
      )}
      {items.some((item) => item.warnings?.length) && (
        <Card>
          <CardHeader>
            <CardTitle>Предварительный итог требует проверки</CardTitle>
          </CardHeader>
          <CardContent>
            <ul className="list-disc space-y-1 pl-5">
              {items
                .filter((item) => item.warnings?.length)
                .map((item) => (
                  <li key={item.id}>
                    {item.item_name_snapshot} — {item.warnings?.join(", ")}
                  </li>
                ))}
            </ul>
          </CardContent>
        </Card>
      )}

      <Card>
        <CardContent className="flex flex-col gap-4 pt-4 sm:flex-row sm:items-end sm:justify-between sm:pt-5">
          <div>
            <div className="font-semibold text-slate-950">Статус сметы</div>
            <p className="mt-1 text-sm text-slate-500">
              Статус отображается и в общем списке смет.
            </p>
          </div>
          <ActionForm
            action={updateEstimateStatus}
            className="grid grid-cols-1 gap-2 sm:flex sm:items-end"
          >
            <input type="hidden" name="id" value={estimate.id} />
            <label className="text-xs text-slate-500">
              Текущий статус
              <Select name="status" defaultValue={estimate.status} className="mt-1 sm:w-48">
                <option value="draft">Черновик</option>
                <option value="calculated">Готова</option>
                <option value="approved">Подтверждена</option>
                <option value="rejected">Отклонена</option>
              </Select>
            </label>
            <SubmitButton className="w-full sm:w-auto">Сохранить</SubmitButton>
          </ActionForm>
        </CardContent>
      </Card>

      <div className="grid gap-5 xl:grid-cols-[1fr_320px]">
        <Card>
          <CardHeader>
            <CardTitle>Данные сметы</CardTitle>
          </CardHeader>
          <CardContent>
            <ActionForm action={updateEstimateDetails} className="grid gap-3 md:grid-cols-2">
              <input type="hidden" name="id" value={estimate.id} />
              <label className="text-xs text-slate-500">
                Клиент
                <Input
                  name="customer_name"
                  defaultValue={estimate.customer_name || ""}
                  required
                  className="mt-1"
                />
              </label>
              <label className="text-xs text-slate-500">
                Тип мероприятия
                <Input
                  name="event_type"
                  defaultValue={estimate.event_type || ""}
                  className="mt-1"
                />
              </label>
              <label className="text-xs text-slate-500">
                Email
                <Input
                  name="customer_email"
                  type="email"
                  defaultValue={estimate.customer_email || ""}
                  className="mt-1"
                />
              </label>
              <label className="text-xs text-slate-500">
                Телефон
                <Input
                  name="customer_phone"
                  defaultValue={estimate.customer_phone || ""}
                  className="mt-1"
                />
              </label>
              <label className="text-xs text-slate-500">
                Дата
                <Input
                  name="event_date"
                  type="date"
                  defaultValue={estimate.event_date || ""}
                  className="mt-1"
                />
              </label>
              <div className="grid grid-cols-2 gap-3">
                <label className="text-xs text-slate-500">
                  Гостей
                  <Input
                    name="guests_count"
                    type="number"
                    min="0"
                    step="1"
                    defaultValue={estimate.guests_count ?? ""}
                    className="mt-1"
                  />
                </label>
                <label className="text-xs text-slate-500">
                  Дней аренды
                  <Input
                    name="duration_days"
                    type="number"
                    min="1"
                    step="1"
                    defaultValue={estimate.duration_days}
                    className="mt-1"
                  />
                </label>
              </div>
              <label className="text-xs text-slate-500 md:col-span-2">
                Заявка
                <textarea
                  name="original_request"
                  defaultValue={estimate.original_request}
                  required
                  className="mt-1 min-h-24 w-full rounded-xl border border-slate-200 p-3 text-base outline-none sm:text-sm"
                />
              </label>
              <label className="text-xs text-slate-500 md:col-span-2">
                Заметки
                <textarea
                  name="manager_notes"
                  defaultValue={estimate.manager_notes || ""}
                  className="mt-1 min-h-20 w-full rounded-xl border border-slate-200 p-3 text-base outline-none sm:text-sm"
                />
              </label>
              <label className="max-w-xs text-xs text-slate-500">
                Скидка, ₽
                <Input
                  name="discount_rub"
                  type="number"
                  min="0"
                  step="1"
                  defaultValue={Math.round(Number(estimate.discount_rub))}
                  className="mt-1"
                />
              </label>
              <div className="self-end">
                <SubmitButton className="w-full md:w-auto">Сохранить данные</SubmitButton>
              </div>
            </ActionForm>
          </CardContent>
        </Card>
        <Card className="h-fit">
          <CardHeader>
            <CardTitle>Итого</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3 text-sm">
            <div className="flex justify-between">
              <span className="text-slate-500">Дней аренды</span>
              <span>{estimate.duration_days} дн.</span>
            </div>
            <div className="flex justify-between">
              <span className="text-slate-500">Позиции</span>
              <span>{items.length}</span>
            </div>
            <div className="flex justify-between">
              <span className="text-slate-500">Подытог</span>
              <span>{money(estimate.subtotal_rub)}</span>
            </div>
            <div className="flex justify-between">
              <span className="text-slate-500">Скидка</span>
              <span>− {money(estimate.discount_rub)}</span>
            </div>
            <div className="border-t border-slate-200 pt-3">
              <div className="flex justify-between text-lg font-semibold">
                <span>К оплате</span>
                <span>{money(estimate.total_rub)}</span>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      {estimate.duration_days > 1 && (
        <div className="rounded-2xl border border-blue-200 bg-blue-50 px-5 py-4 text-sm text-blue-950">
          <div className="font-semibold">Коэффициенты аренды оборудования</div>
          <div className="mt-1">
            1-й день ×1,0 · 2-й ×0,6 · 3-й ×0,5 · каждый следующий ×0,4. Итог для{" "}
            {estimate.duration_days} дн.: {rentalCoefficientBreakdown(estimate.duration_days)} = ×
            {rentalCoefficient(estimate.duration_days).toLocaleString("ru-RU")}.
          </div>
          <div className="mt-1 text-xs text-blue-700">
            Не применяется к транспорту, персоналу и расходным материалам.
          </div>
        </div>
      )}

      <Card>
        <CardHeader>
          <CardTitle>Позиции сметы · {items.length}</CardTitle>
        </CardHeader>
        <CardContent className="p-0">
          <div className="space-y-4 px-4 pb-4 md:hidden">
            {sections.map((section) => (
              <section key={section.code}>
                <div className="mb-2 rounded-lg bg-slate-100 px-3 py-2 text-xs font-bold uppercase tracking-[0.12em] text-slate-700">
                  {section.name}
                </div>
                <div className="space-y-3">
                  {section.items.map((item) => (
                    <MobileEstimateItem
                      key={item.id}
                      item={item}
                      estimateId={estimate.id}
                      durationDays={estimate.duration_days}
                    />
                  ))}
                </div>
              </section>
            ))}
            {items.length === 0 && (
              <div className="rounded-xl border border-dashed border-slate-300 p-6 text-center text-sm text-slate-500">
                В смете пока нет позиций. Добавьте оборудование ниже.
              </div>
            )}
          </div>
          <div className="hidden overflow-x-auto md:block">
            <table className="w-full min-w-[1150px] text-left text-sm">
              <thead className="border-y border-slate-200 bg-slate-50 text-xs uppercase tracking-wide text-slate-500">
                <tr>
                  <th className="px-5 py-3">Позиция</th>
                  <th className="px-3 py-3">Количество</th>
                  <th className="px-3 py-3">Коэф. / смены</th>
                  <th className="px-3 py-3">Ед.</th>
                  <th className="px-3 py-3">Ставка, ₽</th>
                  <th className="px-3 py-3">Итого</th>
                  <th className="px-3 py-3"></th>
                </tr>
              </thead>
              <tbody>
                {sections.map((section) => (
                  <Fragment key={section.code}>
                    <tr className="border-y border-slate-300 bg-slate-100">
                      <th
                        colSpan={7}
                        className="px-5 py-2 text-xs font-bold uppercase tracking-[0.12em] text-slate-700"
                      >
                        {section.name}
                      </th>
                    </tr>
                    {section.items.map((item) => (
                      <tr key={item.id} className="border-b border-slate-100 align-middle">
                        <td className="px-5 py-3">
                          <div className="font-medium">{item.item_name_snapshot}</div>
                          <div className="mt-1 text-xs text-slate-500">
                            {item.item_id_snapshot || "Ручная позиция"} ·{" "}
                            {item.billing_mode === "person_shift"
                              ? "персонал"
                              : item.is_manual
                                ? "добавлена вручную"
                                : "из комплекта"}
                          </div>
                        </td>
                        <td colSpan={6} className="p-0">
                          <div className="grid grid-cols-[120px_210px_65px_150px_130px_44px_44px] items-center gap-3 px-3 py-2">
                            <ActionForm action={updateEstimateItem} className="contents">
                              <input type="hidden" name="id" value={item.id} />
                              <input type="hidden" name="estimate_id" value={estimate.id} />
                              <input type="hidden" name="billing_mode" value={item.billing_mode} />
                              <Input
                                aria-label={`${item.billing_mode === "person_shift" ? "Людей" : "Количество"} ${item.item_name_snapshot}`}
                                name="quantity"
                                type="number"
                                min="1"
                                step="1"
                                defaultValue={Math.round(Number(item.quantity))}
                              />
                              {item.billing_mode === "person_shift" ? (
                                <Input
                                  aria-label={`Смены ${item.item_name_snapshot}`}
                                  name="shift_count"
                                  type="number"
                                  min="1"
                                  step="1"
                                  defaultValue={Number(item.duration_multiplier)}
                                />
                              ) : (
                                <>
                                  <input type="hidden" name="shift_count" value="1" />
                                  {item.uses_rental_coefficients ? (
                                    <div>
                                      <div className="font-medium">
                                        ×{Number(item.duration_multiplier).toLocaleString("ru-RU")}
                                      </div>
                                      {estimate.duration_days > 1 && (
                                        <div className="mt-0.5 text-[10px] leading-tight text-slate-400">
                                          {rentalCoefficientBreakdown(estimate.duration_days)}
                                        </div>
                                      )}
                                    </div>
                                  ) : (
                                    <div>
                                      <div className="font-medium">×1</div>
                                      <div className="mt-0.5 text-[10px] leading-tight text-slate-400">
                                        без коэффициента
                                      </div>
                                    </div>
                                  )}
                                </>
                              )}
                              <span className="text-slate-500">
                                {item.billing_mode === "person_shift" ? "чел." : item.unit_snapshot}
                              </span>
                              <Input
                                aria-label={`Ставка ${item.item_name_snapshot}`}
                                name="unit_price_rub"
                                type="number"
                                min="0"
                                step="1"
                                defaultValue={Math.round(Number(item.unit_price_rub))}
                              />
                              <span className="text-right font-semibold">
                                {money(item.line_total_rub)}
                              </span>
                              <SubmitButton compact />
                            </ActionForm>
                            <ActionForm action={deleteEstimateItem}>
                              <input type="hidden" name="id" value={item.id} />
                              <input type="hidden" name="estimate_id" value={estimate.id} />
                              <DeleteButton label="Удалить строку сметы" />
                            </ActionForm>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </Fragment>
                ))}
                {items.length === 0 && (
                  <tr>
                    <td colSpan={7} className="p-8 text-center text-slate-500">
                      В смете пока нет позиций. Добавьте оборудование ниже.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </CardContent>
      </Card>

      <section className="space-y-4">
        <div>
          <h2 className="text-xl font-semibold">Добавить оборудование или персонал</h2>
          <p className="mt-1 text-sm text-slate-500">
            Для оборудования применяется шкала коэффициентов по дням аренды; транспорт, персонал и
            расходные материалы считаются без неё. Для техников отдельно указываются люди и смены.
          </p>
        </div>
        <CatalogFilter
          key={(q ?? "") + ":" + (category ?? "")}
          categories={categories}
          query={q}
          category={category}
        />
        <div className="grid gap-3 lg:grid-cols-2">
          {catalog.map((item) => (
            <Card key={item.id}>
              <CardContent className="pt-4 sm:pt-5">
                <div className="mb-4">
                  <div className="flex flex-wrap items-center gap-2">
                    <div className="font-medium leading-snug">{item.name}</div>
                    {item.estimate_billing_mode === "person_shift" && (
                      <Badge className="bg-blue-100 text-blue-800">Люди × смены</Badge>
                    )}
                  </div>
                  <div className="mt-1 text-xs text-slate-500">
                    {item.category_id?.name} · доступно {Math.round(Number(item.available_count))}{" "}
                    {item.stock_unit}
                  </div>
                </div>
                <ActionForm
                  action={addEstimateItem}
                  className={`grid grid-cols-2 items-end gap-2 ${item.estimate_billing_mode === "person_shift" ? "sm:grid-cols-[1fr_1fr_1fr_auto]" : "sm:grid-cols-[1fr_1fr_auto]"}`}
                >
                  <input type="hidden" name="estimate_id" value={estimate.id} />
                  <input type="hidden" name="catalog_item_id" value={item.id} />
                  <input type="hidden" name="item_name_snapshot" value={item.name} />
                  <input type="hidden" name="item_id_snapshot" value={item.item_id} />
                  <input
                    type="hidden"
                    name="unit_snapshot"
                    value={item.estimate_billing_mode === "person_shift" ? "чел" : item.stock_unit}
                  />
                  <input type="hidden" name="billing_mode" value={item.estimate_billing_mode} />
                  <label className="text-xs text-slate-500">
                    {item.estimate_billing_mode === "person_shift" ? "Человек" : "Количество"}
                    <Input
                      name="quantity"
                      type="number"
                      min="1"
                      step="1"
                      defaultValue="1"
                      className="mt-1"
                    />
                  </label>
                  {item.estimate_billing_mode === "person_shift" ? (
                    <label className="text-xs text-slate-500">
                      Смен
                      <Input
                        name="shift_count"
                        type="number"
                        min="1"
                        step="1"
                        defaultValue="1"
                        className="mt-1"
                      />
                    </label>
                  ) : (
                    <input type="hidden" name="shift_count" value="1" />
                  )}
                  <label
                    className={`text-xs text-slate-500 ${item.estimate_billing_mode === "person_shift" ? "col-span-2 sm:col-span-1" : ""}`}
                  >
                    {item.estimate_billing_mode === "person_shift"
                      ? "Ставка за смену, ₽"
                      : "Цена за день, ₽"}
                    <Input
                      name="unit_price_rub"
                      type="number"
                      min="0"
                      step="1"
                      defaultValue={Math.round(Number(item.rental_price_day1_rub))}
                      className="mt-1"
                    />
                  </label>
                  <SubmitButton
                    className={`${item.estimate_billing_mode === "person_shift" ? "col-span-2" : ""} w-full sm:col-span-1 sm:w-auto`}
                  >
                    <Plus className="size-4" />
                    Добавить
                  </SubmitButton>
                </ActionForm>
              </CardContent>
            </Card>
          ))}
        </div>
        {catalog.length === 0 && (
          <div className="rounded-xl border border-dashed border-slate-300 p-8 text-center text-slate-500">
            В выбранной категории ничего не найдено.
          </div>
        )}
      </section>
    </div>
  );
}
