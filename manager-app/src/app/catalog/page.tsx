import Link from "next/link";
import { CheckCircle2, FolderCog } from "lucide-react";
import { markCatalogItemReviewed, updateCatalogSource } from "@/app/actions";
import { ActionForm, SubmitButton } from "@/components/action-form";
import {
  AddCatalogSourceDialog,
  CatalogPageFilter,
  CreateCatalogItemDialog,
  EditCatalogNameDialog,
} from "@/components/catalog-controls";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input, Select } from "@/components/ui/input";
import { directus } from "@/lib/directus";

type Category = { id: string; code: string; name: string; active: boolean };
type Partner = { id: string; name: string; selection_rank: number; active: boolean };
type Source = {
  id: string;
  source_name: string;
  source_type: "own" | "partner";
  partner_id: { id: string } | null;
  available_count: string;
  stock_unit: string;
  base_price_rub: string;
  availability_status: "available" | "on_request" | "unavailable";
  selection_rank: number;
  catalog_item_id: {
    id: string;
    item_id: string;
    name: string;
    normalization_status: string;
    review_note: string | null;
    category_id: Category;
  };
};

export default async function CatalogPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; category?: string; source?: string }>;
}) {
  const params = await searchParams;
  const query = new URLSearchParams({
    limit: "100",
    sort: "catalog_item_id.name",
    fields:
      "id,source_name,source_type,partner_id.id,available_count,stock_unit,base_price_rub,availability_status,selection_rank,catalog_item_id.id,catalog_item_id.item_id,catalog_item_id.name,catalog_item_id.normalization_status,catalog_item_id.review_note,catalog_item_id.category_id.id,catalog_item_id.category_id.code,catalog_item_id.category_id.name,catalog_item_id.category_id.active",
  });
  if (params.q) query.set("filter[catalog_item_id][name][_icontains]", params.q);
  if (params.category) query.set("filter[catalog_item_id][category_id][_eq]", params.category);
  if (params.source === "own") query.set("filter[source_type][_eq]", "own");
  else if (params.source) query.set("filter[partner_id][_eq]", params.source);
  const [{ data }, { data: categories }, { data: partners }] = await Promise.all([
    directus<Source[]>(`/items/stock_sources?${query}`),
    directus<Category[]>("/items/categories?limit=-1&sort=sort_order,name"),
    directus<Partner[]>(
      "/items/partners?limit=-1&sort=selection_rank,name&filter[active][_eq]=true&fields=id,name,selection_rank,active",
    ),
  ]);

  return (
    <div className="mx-auto max-w-[1550px] space-y-6">
      <header className="flex flex-col gap-4 sm:flex-row sm:flex-wrap sm:items-start sm:justify-between">
        <div>
          <h1 className="text-3xl font-semibold tracking-tight">Каталог и источники</h1>
          <p className="mt-2 text-slate-500">
            Редактируйте карточки, категории, источники, остатки и цены в одном месте.
          </p>
        </div>
        <div className="grid gap-2 sm:flex sm:flex-wrap">
          <Link
            href="/categories"
            className="inline-flex h-11 items-center justify-center gap-2 rounded-xl border border-slate-200 bg-white px-4 text-sm font-semibold hover:bg-slate-50 sm:h-10"
          >
            <FolderCog className="size-4" />
            Управление категориями
          </Link>
          <CreateCatalogItemDialog categories={categories} partners={partners} />
        </div>
      </header>

      <CatalogPageFilter
        key={`${params.q ?? ""}:${params.category ?? ""}:${params.source ?? ""}`}
        categories={categories}
        partners={partners}
        query={params.q}
        category={params.category}
        source={params.source}
      />

      <div className="grid gap-3 lg:hidden">
        {data.map((source) => (
          <div
            key={source.id}
            className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm"
          >
            <div className="flex items-start gap-2">
              <div className="min-w-0 flex-1">
                <div className="font-medium leading-snug text-slate-950">
                  {source.catalog_item_id.name}
                </div>
                <div className="mt-1 break-all text-xs text-slate-500">
                  {source.catalog_item_id.item_id}
                </div>
              </div>
              <div className="flex shrink-0">
                <EditCatalogNameDialog
                  id={source.catalog_item_id.id}
                  name={source.catalog_item_id.name}
                />
                <AddCatalogSourceDialog
                  id={source.catalog_item_id.id}
                  name={source.catalog_item_id.name}
                  stockUnit={source.stock_unit}
                  partners={partners}
                />
              </div>
            </div>
            {source.catalog_item_id.normalization_status === "needs_review" && (
              <div className="mt-3 flex flex-wrap items-center gap-2">
                <Badge className="bg-amber-100 text-amber-800">Нужно проверить</Badge>
                <ActionForm action={markCatalogItemReviewed}>
                  <input type="hidden" name="id" value={source.catalog_item_id.id} />
                  <Button
                    type="submit"
                    size="sm"
                    variant="outline"
                    className="h-8 border-emerald-200 px-2 text-[11px] text-emerald-700"
                  >
                    <CheckCircle2 className="size-3.5" />
                    Проверено
                  </Button>
                </ActionForm>
              </div>
            )}
            {source.catalog_item_id.review_note && (
              <div className="mt-2 text-xs leading-relaxed text-amber-700">
                {source.catalog_item_id.review_note}
              </div>
            )}
            <ActionForm action={updateCatalogSource} className="mt-4 grid grid-cols-2 gap-3">
              <input type="hidden" name="id" value={source.id} />
              <input type="hidden" name="catalog_item_id" value={source.catalog_item_id.id} />
              <label className="col-span-2 text-xs text-slate-500">
                Категория
                <Select
                  name="category_id"
                  defaultValue={source.catalog_item_id.category_id?.id}
                  className="mt-1"
                >
                  {categories.map((category) => (
                    <option key={category.id} value={category.id}>
                      {category.name}
                    </option>
                  ))}
                </Select>
              </label>
              <label className="col-span-2 text-xs text-slate-500">
                Источник
                <Select
                  name="source_target"
                  defaultValue={source.partner_id?.id ?? "own"}
                  className="mt-1"
                >
                  <option value="own">Собственный склад</option>
                  {partners.map((partner) => (
                    <option key={partner.id} value={partner.id}>
                      {partner.name}
                    </option>
                  ))}
                </Select>
              </label>
              <label className="text-xs text-slate-500">
                Остаток
                <Input
                  name="available_count"
                  type="number"
                  min="0"
                  defaultValue={Math.round(Number(source.available_count))}
                  className="mt-1"
                />
              </label>
              <label className="text-xs text-slate-500">
                Цена, ₽
                <Input
                  name="base_price_rub"
                  type="number"
                  min="0"
                  defaultValue={Math.round(Number(source.base_price_rub))}
                  className="mt-1"
                />
              </label>
              <label className="text-xs text-slate-500">
                Доступность
                <Select
                  name="availability_status"
                  defaultValue={source.availability_status}
                  className="mt-1"
                >
                  <option value="available">Доступно</option>
                  <option value="on_request">По запросу</option>
                  <option value="unavailable">Недоступно</option>
                </Select>
              </label>
              <label className="text-xs text-slate-500">
                Ранг
                <Input
                  name="selection_rank"
                  type="number"
                  min="0"
                  defaultValue={source.selection_rank}
                  className="mt-1"
                />
              </label>
              <SubmitButton className="col-span-2 w-full">Сохранить изменения</SubmitButton>
            </ActionForm>
          </div>
        ))}
      </div>
      <div className="hidden overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm lg:block">
        <div className="overflow-x-auto">
          <table className="w-full min-w-[1480px] text-left text-sm">
            <thead className="bg-slate-50 text-xs uppercase tracking-wide text-slate-500">
              <tr>
                <th className="px-4 py-3">Позиция</th>
                <th className="px-4 py-3">Категория</th>
                <th className="px-4 py-3">Источник</th>
                <th className="px-4 py-3">Остаток</th>
                <th className="px-4 py-3">Цена, ₽</th>
                <th className="px-4 py-3">Доступность</th>
                <th className="px-4 py-3">Ранг</th>
                <th className="px-4 py-3"></th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {data.map((source) => (
                <tr key={source.id} className="align-top hover:bg-slate-50/70">
                  <td className="w-[390px] px-4 py-4">
                    <div className="flex items-start gap-1">
                      <div className="min-w-0 flex-1">
                        <div className="font-medium text-slate-950">
                          {source.catalog_item_id.name}
                        </div>
                        <div className="mt-1 text-xs text-slate-500">
                          {source.catalog_item_id.item_id}
                        </div>
                      </div>
                      <div className="flex shrink-0 items-center">
                        <EditCatalogNameDialog
                          id={source.catalog_item_id.id}
                          name={source.catalog_item_id.name}
                        />
                        <AddCatalogSourceDialog
                          id={source.catalog_item_id.id}
                          name={source.catalog_item_id.name}
                          stockUnit={source.stock_unit}
                          partners={partners}
                        />
                      </div>
                    </div>
                    {source.catalog_item_id.normalization_status === "needs_review" && (
                      <div className="mt-3 flex flex-wrap items-center gap-2">
                        <Badge className="bg-amber-100 text-amber-800">Нужно проверить</Badge>
                        <ActionForm action={markCatalogItemReviewed}>
                          <input type="hidden" name="id" value={source.catalog_item_id.id} />
                          <Button
                            type="submit"
                            size="sm"
                            variant="outline"
                            className="h-7 border-emerald-200 px-2 text-[11px] text-emerald-700"
                          >
                            <CheckCircle2 className="size-3.5" />
                            Проверено
                          </Button>
                        </ActionForm>
                      </div>
                    )}
                    {source.catalog_item_id.review_note && (
                      <div className="mt-2 text-xs leading-relaxed text-amber-700">
                        {source.catalog_item_id.review_note}
                      </div>
                    )}
                  </td>
                  <td colSpan={7} className="p-0">
                    <ActionForm
                      action={updateCatalogSource}
                      className="grid grid-cols-[190px_190px_100px_125px_180px_75px_52px] gap-3 px-4 py-3"
                    >
                      <input type="hidden" name="id" value={source.id} />
                      <input
                        type="hidden"
                        name="catalog_item_id"
                        value={source.catalog_item_id.id}
                      />
                      <Select
                        aria-label={`Категория ${source.catalog_item_id.name}`}
                        name="category_id"
                        defaultValue={source.catalog_item_id.category_id?.id}
                      >
                        {categories.map((category) => (
                          <option key={category.id} value={category.id}>
                            {category.name}
                          </option>
                        ))}
                      </Select>
                      <Select
                        aria-label={`Источник ${source.catalog_item_id.name}`}
                        name="source_target"
                        defaultValue={source.partner_id?.id ?? "own"}
                      >
                        <option value="own">Собственный склад</option>
                        {partners.map((partner) => (
                          <option key={partner.id} value={partner.id}>
                            {partner.name}
                          </option>
                        ))}
                      </Select>
                      <Input
                        aria-label={`Остаток ${source.catalog_item_id.name}`}
                        name="available_count"
                        type="number"
                        min="0"
                        defaultValue={Math.round(Number(source.available_count))}
                      />
                      <Input
                        aria-label={`Цена ${source.catalog_item_id.name}`}
                        name="base_price_rub"
                        type="number"
                        min="0"
                        defaultValue={Math.round(Number(source.base_price_rub))}
                      />
                      <Select
                        aria-label={`Доступность ${source.catalog_item_id.name}`}
                        name="availability_status"
                        defaultValue={source.availability_status}
                      >
                        <option value="available">Доступно</option>
                        <option value="on_request">По запросу</option>
                        <option value="unavailable">Недоступно</option>
                      </Select>
                      <Input
                        aria-label={`Ранг ${source.catalog_item_id.name}`}
                        name="selection_rank"
                        type="number"
                        min="0"
                        defaultValue={source.selection_rank}
                      />
                      <SubmitButton compact />
                    </ActionForm>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
      {data.length === 0 && (
        <div className="rounded-2xl border border-slate-200 bg-white p-10 text-center text-slate-500">
          Ничего не найдено
        </div>
      )}
    </div>
  );
}
