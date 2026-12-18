import Link from "next/link";
import { ArrowLeft, PackagePlus, Search, Shuffle } from "lucide-react";
import {
  addBundleAlternative,
  addBundleItem,
  createEstimateFromBundle,
  deleteBundleItem,
  updateBundleItem,
} from "@/app/actions";
import { ActionForm, DeleteButton, SubmitButton } from "@/components/action-form";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { directus } from "@/lib/directus";
import { money } from "@/lib/utils";

type Bundle = {
  id: string;
  code: string;
  name: string;
  event_type: string | null;
  active: boolean;
  version: number;
};
type BundleItem = {
  id: string;
  role_name: string;
  base_quantity: string;
  required: boolean;
  sort_order: number;
  catalog_item_id: { id: string; name: string; item_id: string } | null;
  alternative_group_id: { id: string; name: string } | null;
};
type CatalogItem = {
  id: string;
  item_id: string;
  name: string;
  available_count: string;
  rental_price_day1_rub: string;
  stock_unit: string;
  category_id: { name: string };
};
type AlternativeGroup = { id: string; code: string; name: string; description: string | null };

export default async function BundleEditorPage({
  params,
  searchParams,
}: {
  params: Promise<{ id: string }>;
  searchParams: Promise<{ q?: string }>;
}) {
  const { id } = await params;
  const { q } = await searchParams;
  const catalogQuery = new URLSearchParams({
    limit: "40",
    sort: "name",
    fields: "id,item_id,name,available_count,rental_price_day1_rub,stock_unit,category_id.name",
    "filter[active][_eq]": "true",
  });
  if (q) catalogQuery.set("filter[name][_icontains]", q);
  const [{ data: bundle }, { data: items }, { data: catalog }, { data: alternatives }] =
    await Promise.all([
      directus<Bundle>(
        `/items/bundle_templates/${id}?fields=id,code,name,event_type,active,version`,
      ),
      directus<BundleItem[]>(
        `/items/bundle_template_items?limit=-1&sort=sort_order,role_name&filter[bundle_template_id][_eq]=${id}&fields=id,role_name,base_quantity,required,sort_order,catalog_item_id.id,catalog_item_id.name,catalog_item_id.item_id,alternative_group_id.id,alternative_group_id.name`,
      ),
      directus<CatalogItem[]>(`/items/catalog_items?${catalogQuery}`),
      directus<AlternativeGroup[]>(
        "/items/alternative_groups?limit=-1&sort=name&filter[active][_eq]=true&fields=id,code,name,description",
      ),
    ]);

  return (
    <div className="mx-auto max-w-7xl space-y-7">
      <header>
        <Link
          href="/bundles"
          className="mb-4 inline-flex items-center gap-2 text-sm font-medium text-slate-500 hover:text-slate-950"
        >
          <ArrowLeft className="size-4" />
          Все комплекты
        </Link>
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h1 className="text-3xl font-semibold tracking-tight">{bundle.name}</h1>
            <p className="mt-2 text-slate-500">
              {bundle.event_type || "Универсальный комплект"} · версия {bundle.version}
            </p>
          </div>
          <Badge className={bundle.active ? "bg-emerald-100 text-emerald-800" : "bg-slate-100"}>
            {bundle.active ? "Активен" : "Выключен"}
          </Badge>
        </div>
      </header>
      {bundle.active && items.length > 0 && (
        <Card>
          <CardHeader>
            <CardTitle>Создать смету из комплекта</CardTitle>
          </CardHeader>
          <CardContent>
            <ActionForm action={createEstimateFromBundle} className="grid gap-3 md:grid-cols-2">
              <input type="hidden" name="bundle_id" value={bundle.id} />
              <label className="grid gap-1">
                Клиент
                <Input name="customer_name" maxLength={500} required />
              </label>
              <label className="grid gap-1">
                Описание мероприятия
                <Input name="description" maxLength={10000} required defaultValue={bundle.name} />
              </label>
              <label className="grid gap-1">
                Дни аренды
                <Input
                  name="duration_days"
                  type="number"
                  min={1}
                  max={365}
                  defaultValue={1}
                  required
                />
              </label>
              <label className="grid gap-1">
                Число гостей
                <Input name="guests" type="number" min={0} max={1000000} />
              </label>
              <SubmitButton>Создать черновик</SubmitButton>
            </ActionForm>
          </CardContent>
        </Card>
      )}

      <Card>
        <CardHeader>
          <CardTitle>Состав комплекта · {items.length}</CardTitle>
        </CardHeader>
        <CardContent className="space-y-3">
          {items.map((item) => (
            <div
              key={item.id}
              className="grid grid-cols-2 items-end gap-3 rounded-xl border border-slate-200 p-3 lg:grid-cols-[1fr_110px_90px_155px_44px_44px]"
            >
              <ActionForm action={updateBundleItem} className="contents">
                <input type="hidden" name="id" value={item.id} />
                <input type="hidden" name="bundle_template_id" value={bundle.id} />
                <div className="col-span-2 self-center lg:col-span-1">
                  <div className="font-medium">
                    {item.catalog_item_id?.name ||
                      item.alternative_group_id?.name ||
                      item.role_name}
                  </div>
                  <div className="mt-1 break-all text-xs text-slate-500">
                    {item.catalog_item_id?.item_id || "Группа альтернатив"}
                  </div>
                </div>
                <label className="text-xs text-slate-500">
                  Количество
                  <Input
                    name="base_quantity"
                    type="number"
                    min="1"
                    step="1"
                    defaultValue={Number(item.base_quantity)}
                    className="mt-1"
                  />
                </label>
                <label className="text-xs text-slate-500">
                  Порядок
                  <Input
                    name="sort_order"
                    type="number"
                    min="0"
                    step="10"
                    defaultValue={item.sort_order}
                    className="mt-1"
                  />
                </label>
                <label className="mb-3 flex items-center gap-2 text-sm">
                  <input
                    name="required"
                    type="checkbox"
                    defaultChecked={item.required}
                    className="size-5 accent-slate-950"
                  />
                  Обязательная
                </label>
                <SubmitButton compact className="w-full" />
              </ActionForm>
              <ActionForm action={deleteBundleItem}>
                <input type="hidden" name="id" value={item.id} />
                <input type="hidden" name="bundle_template_id" value={bundle.id} />
                <DeleteButton label="Удалить позицию из комплекта" />
              </ActionForm>
            </div>
          ))}
          {items.length === 0 && (
            <div className="rounded-xl border border-dashed border-slate-300 p-8 text-center text-slate-500">
              <PackagePlus className="mx-auto mb-3 size-8" />
              Комплект пока пуст. Добавьте товары ниже.
            </div>
          )}
        </CardContent>
      </Card>

      <section className="space-y-4">
        <div>
          <h2 className="text-xl font-semibold">Добавить из каталога</h2>
          <p className="mt-1 text-sm text-slate-500">
            Найдите конкретный товар, укажите количество и добавьте его в комплект.
          </p>
        </div>
        <form className="flex max-w-xl gap-2">
          <div className="relative flex-1">
            <Search className="absolute left-3 top-3 size-4 text-slate-400" />
            <Input name="q" defaultValue={q} placeholder="Поиск по названию" className="pl-9" />
          </div>
          <Button type="submit" variant="outline">
            Найти
          </Button>
        </form>
        <div className="grid gap-3 lg:grid-cols-2">
          {catalog.map((item) => (
            <Card key={item.id}>
              <CardContent className="pt-5">
                <div>
                  <div className="font-medium text-slate-950">{item.name}</div>
                  <div className="mt-1 text-xs text-slate-500">
                    {item.category_id?.name} · доступно {Number(item.available_count)}{" "}
                    {item.stock_unit}
                  </div>
                  <div className="mt-2 text-sm font-semibold">
                    {money(item.rental_price_day1_rub)}
                  </div>
                </div>
                <ActionForm
                  action={addBundleItem}
                  className="mt-4 grid grid-cols-[100px_1fr] items-end gap-2"
                >
                  <input type="hidden" name="bundle_template_id" value={bundle.id} />
                  <input type="hidden" name="catalog_item_id" value={item.id} />
                  <input type="hidden" name="role_name" value={item.name} />
                  <label className="text-xs text-slate-500">
                    Количество
                    <Input
                      aria-label={`Количество ${item.name}`}
                      name="base_quantity"
                      type="number"
                      min="1"
                      step="1"
                      defaultValue="1"
                      className="mt-1"
                    />
                  </label>
                  <SubmitButton className="w-full">Добавить</SubmitButton>
                </ActionForm>
              </CardContent>
            </Card>
          ))}
        </div>
      </section>

      <section className="space-y-4">
        <div>
          <h2 className="flex items-center gap-2 text-xl font-semibold">
            <Shuffle className="size-5" />
            Добавить группу альтернатив
          </h2>
          <p className="mt-1 text-sm text-slate-500">
            Система выберет подходящий доступный прибор из группы при создании сметы.
          </p>
        </div>
        <div className="grid gap-3 lg:grid-cols-2">
          {alternatives.map((group) => (
            <Card key={group.id}>
              <CardContent className="pt-5">
                <div>
                  <div className="font-medium">{group.name}</div>
                  <p className="mt-1 text-xs text-slate-500">{group.description || group.code}</p>
                </div>
                <ActionForm
                  action={addBundleAlternative}
                  className="mt-4 grid grid-cols-[100px_1fr] items-end gap-2"
                >
                  <input type="hidden" name="bundle_template_id" value={bundle.id} />
                  <input type="hidden" name="alternative_group_id" value={group.id} />
                  <input type="hidden" name="role_name" value={group.name} />
                  <label className="text-xs text-slate-500">
                    Количество
                    <Input
                      name="base_quantity"
                      type="number"
                      min="1"
                      step="1"
                      defaultValue="1"
                      className="mt-1"
                    />
                  </label>
                  <SubmitButton className="w-full">Добавить</SubmitButton>
                </ActionForm>
              </CardContent>
            </Card>
          ))}
        </div>
      </section>
    </div>
  );
}
