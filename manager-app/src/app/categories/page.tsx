import { FolderTree, Plus } from "lucide-react";
import { createCategory, updateCategory } from "@/app/actions";
import { ActionForm, SubmitButton } from "@/components/action-form";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { directus } from "@/lib/directus";

type Category = { id: string; code: string; name: string; sort_order: number; active: boolean };
type CatalogRef = { category_id: string | null };

export default async function CategoriesPage() {
  const [{ data: categories }, { data: items }] = await Promise.all([
    directus<Category[]>("/items/categories?limit=-1&sort=sort_order,name"),
    directus<CatalogRef[]>("/items/catalog_items?limit=-1&fields=category_id"),
  ]);
  const counts = new Map<string, number>();
  items.forEach(
    (item) =>
      item.category_id && counts.set(item.category_id, (counts.get(item.category_id) ?? 0) + 1),
  );
  return (
    <div className="mx-auto max-w-5xl space-y-6">
      <header>
        <h1 className="text-3xl font-semibold tracking-tight">Категории</h1>
        <p className="mt-2 text-slate-500">
          Названия категорий сразу обновляются во всём каталоге. Системный код остаётся стабильным.
        </p>
      </header>
      <div className="grid gap-3 md:hidden">
        {categories.map((category) => (
          <Card key={category.id}>
            <CardContent className="pt-4">
              <ActionForm action={updateCategory} className="grid grid-cols-2 gap-3">
                <input type="hidden" name="id" value={category.id} />
                <label className="col-span-2 text-xs text-slate-500">
                  Название
                  <Input name="name" defaultValue={category.name} className="mt-1" />
                </label>
                <div className="col-span-2 flex items-center justify-between rounded-xl bg-slate-50 p-3">
                  <div className="min-w-0">
                    <div className="text-[10px] uppercase tracking-wide text-slate-400">
                      Системный код
                    </div>
                    <code className="mt-1 block truncate text-xs text-slate-600">
                      {category.code}
                    </code>
                  </div>
                  <Badge className="ml-3 shrink-0">{counts.get(category.id) ?? 0} товаров</Badge>
                </div>
                <label className="text-xs text-slate-500">
                  Порядок
                  <Input
                    name="sort_order"
                    type="number"
                    min="0"
                    defaultValue={category.sort_order}
                    className="mt-1"
                  />
                </label>
                <label className="flex items-end pb-3 text-sm">
                  <span className="flex items-center gap-2">
                    <input
                      name="active"
                      type="checkbox"
                      defaultChecked={category.active}
                      className="size-5 accent-slate-950"
                    />
                    {category.active ? "Активна" : "Выключена"}
                  </span>
                </label>
                <SubmitButton className="col-span-2 w-full">Сохранить категорию</SubmitButton>
              </ActionForm>
            </CardContent>
          </Card>
        ))}
      </div>
      <div className="hidden overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm md:block">
        <table className="w-full text-left text-sm">
          <thead className="bg-slate-50 text-xs uppercase tracking-wide text-slate-500">
            <tr>
              <th className="px-5 py-3">Название</th>
              <th className="px-5 py-3">Системный код</th>
              <th className="px-5 py-3">Товаров</th>
              <th className="px-5 py-3">Порядок</th>
              <th className="px-5 py-3">Активна</th>
              <th className="px-5 py-3"></th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {categories.map((category) => (
              <tr key={category.id}>
                <td colSpan={6} className="p-0">
                  <ActionForm
                    action={updateCategory}
                    className="grid grid-cols-[1fr_220px_90px_100px_90px_52px] items-center gap-3 px-5 py-3"
                  >
                    <input type="hidden" name="id" value={category.id} />
                    <Input
                      aria-label="Название категории"
                      name="name"
                      defaultValue={category.name}
                    />
                    <code className="text-xs text-slate-500">{category.code}</code>
                    <Badge className="w-fit">{counts.get(category.id) ?? 0}</Badge>
                    <Input
                      aria-label="Порядок"
                      name="sort_order"
                      type="number"
                      min="0"
                      defaultValue={category.sort_order}
                    />
                    <label className="flex items-center gap-2 text-xs">
                      <input
                        name="active"
                        type="checkbox"
                        defaultChecked={category.active}
                        className="size-4 accent-slate-950"
                      />
                      {category.active ? "Да" : "Нет"}
                    </label>
                    <SubmitButton compact />
                  </ActionForm>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Plus className="size-5" />
            Новая категория
          </CardTitle>
        </CardHeader>
        <CardContent>
          <ActionForm action={createCategory} className="grid gap-3 sm:grid-cols-[1fr_140px_auto]">
            <Input name="name" required placeholder="Название категории" />
            <Input name="sort_order" type="number" min="0" defaultValue="100" required />
            <SubmitButton>Создать</SubmitButton>
          </ActionForm>
          <p className="mt-3 flex items-center gap-2 text-xs text-slate-500">
            <FolderTree className="size-4" />
            После создания категория появится в выпадающем списке товаров.
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
