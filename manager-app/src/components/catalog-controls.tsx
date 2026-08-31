"use client";

import { FormEvent, useRef, useState, useTransition } from "react";
import { usePathname, useRouter } from "next/navigation";
import { Pencil, Plus, Search, X } from "lucide-react";
import { addCatalogSource, createCatalogItem, updateCatalogItemName } from "@/app/actions";
import { ActionForm, SubmitButton } from "@/components/action-form";
import { Button } from "@/components/ui/button";
import { Input, Select } from "@/components/ui/input";

export type CatalogCategoryOption = { id: string; name: string };
export type CatalogPartnerOption = { id: string; name: string; selection_rank: number };

export function CatalogPageFilter({
  categories,
  partners,
  query,
  category,
  source,
}: {
  categories: CatalogCategoryOption[];
  partners: CatalogPartnerOption[];
  query?: string;
  category?: string;
  source?: string;
}) {
  const router = useRouter();
  const pathname = usePathname();
  const [search, setSearch] = useState(query ?? "");
  const [selectedCategory, setSelectedCategory] = useState(category ?? "");
  const [selectedSource, setSelectedSource] = useState(source ?? "");
  const [isPending, startTransition] = useTransition();

  function apply(nextSearch: string, nextCategory: string, nextSource: string) {
    const params = new URLSearchParams();
    if (nextSearch.trim()) params.set("q", nextSearch.trim());
    if (nextCategory) params.set("category", nextCategory);
    if (nextSource) params.set("source", nextSource);
    const href = params.size ? `${pathname}?${params}` : pathname;
    startTransition(() => router.replace(href, { scroll: false }));
  }

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    apply(search, selectedCategory, selectedSource);
  }

  return (
    <form onSubmit={submit} className="grid max-w-4xl gap-2 md:grid-cols-[1fr_230px_190px_auto]">
      <div className="relative">
        <Search className="absolute left-3 top-3 size-4 text-slate-400" />
        <Input
          value={search}
          onChange={(event) => setSearch(event.target.value)}
          placeholder="Найти прибор или модель"
          className="pl-9"
        />
      </div>
      <Select
        aria-label="Фильтр по категории"
        value={selectedCategory}
        disabled={isPending}
        onChange={(event) => {
          const value = event.target.value;
          setSelectedCategory(value);
          apply(search, value, selectedSource);
        }}
      >
        <option value="">Все категории</option>
        {categories.map((item) => (
          <option key={item.id} value={item.id}>
            {item.name}
          </option>
        ))}
      </Select>
      <Select
        aria-label="Фильтр по источнику"
        value={selectedSource}
        disabled={isPending}
        onChange={(event) => {
          const value = event.target.value;
          setSelectedSource(value);
          apply(search, selectedCategory, value);
        }}
      >
        <option value="">Все источники</option>
        <option value="own">Собственный склад</option>
        {partners.map((partner) => (
          <option key={partner.id} value={partner.id}>
            {partner.name}
          </option>
        ))}
      </Select>
      <Button type="submit" variant="outline" disabled={isPending}>
        {isPending ? "Фильтруем…" : "Найти"}
      </Button>
    </form>
  );
}

export function EditCatalogNameDialog({ id, name }: { id: string; name: string }) {
  const dialog = useRef<HTMLDialogElement>(null);
  return (
    <>
      <Button
        type="button"
        variant="ghost"
        size="sm"
        className="size-8 px-0"
        title="Изменить название"
        onClick={() => dialog.current?.showModal()}
      >
        <Pencil className="size-4" />
        <span className="sr-only">Изменить название</span>
      </Button>
      <dialog
        ref={dialog}
        className="m-auto w-[min(560px,calc(100%-2rem))] rounded-2xl border border-slate-200 bg-white p-0 shadow-2xl backdrop:bg-slate-950/40"
      >
        <div className="flex items-center justify-between border-b border-slate-200 px-5 py-4">
          <h2 className="text-lg font-semibold">Название позиции</h2>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            className="size-8 px-0"
            onClick={() => dialog.current?.close()}
          >
            <X className="size-4" />
          </Button>
        </div>
        <ActionForm
          action={updateCatalogItemName}
          onSuccess={() => dialog.current?.close()}
          className="space-y-4 p-5"
        >
          <input type="hidden" name="id" value={id} />
          <label className="block text-xs text-slate-500">
            Название
            <Input name="name" defaultValue={name} required className="mt-1" />
          </label>
          <div className="flex justify-end gap-2">
            <Button type="button" variant="outline" onClick={() => dialog.current?.close()}>
              Отмена
            </Button>
            <SubmitButton>Сохранить название</SubmitButton>
          </div>
        </ActionForm>
      </dialog>
    </>
  );
}

export function AddCatalogSourceDialog({
  id,
  name,
  stockUnit,
  partners,
}: {
  id: string;
  name: string;
  stockUnit: string;
  partners: CatalogPartnerOption[];
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  return (
    <>
      <Button
        type="button"
        variant="ghost"
        size="sm"
        className="h-8 px-2 text-xs"
        title="Добавить ещё один источник"
        onClick={() => dialog.current?.showModal()}
      >
        <Plus className="size-3.5" />
        Источник
      </Button>
      <dialog
        ref={dialog}
        className="m-auto w-[min(650px,calc(100%-2rem))] rounded-2xl border border-slate-200 bg-white p-0 shadow-2xl backdrop:bg-slate-950/40"
      >
        <div className="flex items-start justify-between border-b border-slate-200 px-5 py-4">
          <div>
            <h2 className="text-lg font-semibold">Добавить источник</h2>
            <p className="mt-1 text-xs text-slate-500">{name}</p>
          </div>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            className="size-8 px-0"
            onClick={() => dialog.current?.close()}
          >
            <X className="size-4" />
          </Button>
        </div>
        <ActionForm
          action={addCatalogSource}
          onSuccess={() => dialog.current?.close()}
          className="grid gap-4 p-5 sm:grid-cols-2"
        >
          <input type="hidden" name="catalog_item_id" value={id} />
          <label className="text-xs text-slate-500 sm:col-span-2">
            Источник
            <Select name="source_target" defaultValue={partners[0]?.id ?? "own"} className="mt-1">
              <option value="own">Собственный склад</option>
              {partners.map((partner) => (
                <option key={partner.id} value={partner.id}>
                  {partner.name}
                </option>
              ))}
            </Select>
            <span className="mt-1 block text-[11px] leading-relaxed text-slate-400">
              Для одной позиции можно завести собственный остаток и отдельный остаток каждого
              партнёра. Повторно добавить уже существующий источник нельзя.
            </span>
          </label>
          <label className="text-xs text-slate-500">
            Количество
            <Input
              name="available_count"
              type="number"
              min="0"
              defaultValue="0"
              required
              className="mt-1"
            />
          </label>
          <label className="text-xs text-slate-500">
            Единица
            <Input name="stock_unit" defaultValue={stockUnit} required className="mt-1" />
          </label>
          <label className="text-xs text-slate-500">
            Цена, ₽
            <Input
              name="base_price_rub"
              type="number"
              min="0"
              defaultValue="0"
              required
              className="mt-1"
            />
          </label>
          <label className="text-xs text-slate-500">
            Приоритет
            <Input
              name="selection_rank"
              type="number"
              min="0"
              defaultValue="100"
              required
              className="mt-1"
            />
          </label>
          <label className="text-xs text-slate-500">
            Доступность
            <Select name="availability_status" defaultValue="available" className="mt-1">
              <option value="available">Доступно</option>
              <option value="on_request">По запросу</option>
              <option value="unavailable">Недоступно</option>
            </Select>
          </label>
          <label className="text-xs text-slate-500">
            Основа цены
            <Select name="price_basis" defaultValue="day1" className="mt-1">
              <option value="day1">Первые сутки</option>
              <option value="shift">Смена</option>
              <option value="unit">Единица</option>
              <option value="km">Километр</option>
              <option value="person">Человек</option>
            </Select>
          </label>
          <label className="text-xs text-slate-500 sm:col-span-2">
            Комментарий
            <textarea
              name="source_notes"
              className="mt-1 min-h-16 w-full rounded-xl border border-slate-200 p-3 text-sm outline-none focus:border-slate-400"
            />
          </label>
          <div className="flex justify-end gap-2 sm:col-span-2">
            <Button type="button" variant="outline" onClick={() => dialog.current?.close()}>
              Отмена
            </Button>
            <SubmitButton>Добавить источник</SubmitButton>
          </div>
        </ActionForm>
      </dialog>
    </>
  );
}

export function CreateCatalogItemDialog({
  categories,
  partners,
}: {
  categories: CatalogCategoryOption[];
  partners: CatalogPartnerOption[];
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  return (
    <>
      <Button
        type="button"
        className="w-full sm:w-auto"
        onClick={() => dialog.current?.showModal()}
      >
        <Plus className="size-4" />
        Добавить позицию
      </Button>
      <dialog
        ref={dialog}
        className="m-auto max-h-[90vh] w-[min(1000px,calc(100%-2rem))] overflow-y-auto rounded-2xl border border-slate-200 bg-white p-0 shadow-2xl backdrop:bg-slate-950/40"
      >
        <div className="sticky top-0 z-10 flex items-center justify-between border-b border-slate-200 bg-white px-4 py-4 sm:px-6">
          <div>
            <h2 className="text-xl font-semibold">Новая позиция каталога</h2>
            <p className="mt-1 text-xs text-slate-500">
              Карточка товара и первый источник создаются одновременно.
            </p>
          </div>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            className="size-8 shrink-0 px-0"
            onClick={() => dialog.current?.close()}
          >
            <X className="size-4" />
          </Button>
        </div>
        <ActionForm
          action={createCatalogItem}
          onSuccess={() => dialog.current?.close()}
          className="grid gap-4 p-4 sm:p-6 md:grid-cols-2"
        >
          <label className="text-xs text-slate-500 md:col-span-2">
            Название
            <Input name="name" required className="mt-1" placeholder="Например, Shure SM58" />
          </label>
          <label className="text-xs text-slate-500">
            Системный ID
            <Input
              name="item_id"
              className="mt-1"
              placeholder="Оставьте пустым для автогенерации"
            />
            <span className="mt-1 block text-[11px] leading-relaxed text-slate-400">
              Стабильный технический идентификатор для импорта и интеграций. Обычно можно оставить
              пустым.
            </span>
          </label>
          <label className="text-xs text-slate-500">
            Категория
            <Select name="category_id" required className="mt-1">
              {categories.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                </option>
              ))}
            </Select>
          </label>
          <label className="text-xs text-slate-500">
            Тип позиции
            <Select name="item_type" defaultValue="equipment" className="mt-1">
              <option value="equipment">Оборудование</option>
              <option value="kit">Комплект</option>
              <option value="consumable">Расходник</option>
              <option value="personnel">Персонал</option>
              <option value="transport">Транспорт</option>
              <option value="delivery">Доставка</option>
              <option value="service">Услуга</option>
            </Select>
          </label>
          <label className="text-xs text-slate-500">
            Подкатегория
            <Input name="subcategory" className="mt-1" placeholder="Например, moving_head" />
            <span className="mt-1 block text-[11px] leading-relaxed text-slate-400">
              Необязательное уточнение внутри основной категории. Сейчас хранится строкой,
              отдельного справочника нет.
            </span>
          </label>
          <label className="text-xs text-slate-500">
            Бренд
            <Input name="brand" className="mt-1" placeholder="Например, Robe" />
            <span className="mt-1 block text-[11px] leading-relaxed text-slate-400">
              Сейчас бренд хранится строкой в каждой позиции, а не в отдельной таблице.
            </span>
          </label>
          <label className="text-xs text-slate-500">
            Модель
            <Input name="model" className="mt-1" />
          </label>
          <label className="text-xs text-slate-500">
            Семейство системы
            <Input name="system_family" className="mt-1" />
            <span className="mt-1 block text-[11px] leading-relaxed text-slate-400">
              Линейка или экосистема оборудования, если это важно для комплектации.
            </span>
          </label>
          <label className="text-xs text-slate-500">
            Группа совместимости
            <Input
              name="compatibility_group"
              className="mt-1"
              placeholder="Например, kara_rigging"
            />
            <span className="mt-1 block text-[11px] leading-relaxed text-slate-400">
              Техническая метка для приборов и аксессуаров, которые совместимы или могут заменять
              друг друга. Необязательно.
            </span>
          </label>
          <label className="text-xs text-slate-500 md:col-span-2">
            Теги через запятую
            <Input name="use_tags" className="mt-1" placeholder="audio, microphone, vocal" />
            <span className="mt-1 block text-[11px] leading-relaxed text-slate-400">
              Ключевые слова для поиска и будущего автоматического подбора по сценарию. Можно не
              заполнять.
            </span>
          </label>
          <label className="text-xs text-slate-500 md:col-span-2">
            Описание
            <textarea
              name="description"
              className="mt-1 min-h-20 w-full rounded-xl border border-slate-200 p-3 text-sm outline-none focus:border-slate-400"
            />
          </label>

          <div className="md:col-span-2 mt-2 border-t border-slate-200 pt-4 text-sm font-semibold">
            Учёт и расчёт
          </div>
          <label className="text-xs text-slate-500">
            Единица остатка
            <Input name="stock_unit" defaultValue="шт" required className="mt-1" />
          </label>
          <label className="text-xs text-slate-500">
            Единица расчёта
            <Select name="billing_unit" defaultValue="item_day" className="mt-1">
              <option value="item_day">Прибор / день</option>
              <option value="shift">Смена</option>
              <option value="hour">Час</option>
              <option value="kilometer">Километр</option>
              <option value="trip">Рейс</option>
              <option value="fixed">Фиксированно</option>
            </Select>
          </label>
          <label className="text-xs text-slate-500">
            Расчёт в смете
            <Select name="estimate_billing_mode" defaultValue="standard" className="mt-1">
              <option value="standard">Обычный</option>
              <option value="person_shift">Люди × смены</option>
            </Select>
          </label>
          <label className="text-xs text-slate-500">
            Статус проверки
            <Select name="normalization_status" defaultValue="verified" className="mt-1">
              <option value="verified">Проверено</option>
              <option value="needs_review">Нужно проверить</option>
            </Select>
          </label>

          <div className="md:col-span-2 mt-2 border-t border-slate-200 pt-4">
            <div className="text-sm font-semibold">Первый источник</div>
            <p className="mt-1 text-xs leading-relaxed text-slate-500">
              Сначала создайте позицию с одним источником. Если она одновременно есть у нас и у
              партнёра, после создания нажмите «+ Источник» рядом с её названием и добавьте второй
              остаток с отдельной ценой.
            </p>
          </div>
          <label className="text-xs text-slate-500">
            Источник
            <Select name="source_target" defaultValue="own" className="mt-1">
              <option value="own">Собственный склад</option>
              {partners.map((partner) => (
                <option key={partner.id} value={partner.id}>
                  {partner.name}
                </option>
              ))}
            </Select>
          </label>
          <label className="text-xs text-slate-500">
            Приоритет
            <Input
              name="selection_rank"
              type="number"
              min="0"
              defaultValue="10"
              required
              className="mt-1"
            />
          </label>
          <label className="text-xs text-slate-500">
            Количество
            <Input
              name="available_count"
              type="number"
              min="0"
              defaultValue="0"
              required
              className="mt-1"
            />
          </label>
          <label className="text-xs text-slate-500">
            Цена, ₽
            <Input
              name="base_price_rub"
              type="number"
              min="0"
              defaultValue="0"
              required
              className="mt-1"
            />
          </label>
          <label className="text-xs text-slate-500">
            Доступность
            <Select name="availability_status" defaultValue="available" className="mt-1">
              <option value="available">Доступно</option>
              <option value="on_request">По запросу</option>
              <option value="unavailable">Недоступно</option>
            </Select>
          </label>
          <label className="text-xs text-slate-500">
            Основа цены
            <Select name="price_basis" defaultValue="day1" className="mt-1">
              <option value="day1">Первые сутки</option>
              <option value="shift">Смена</option>
              <option value="unit">Единица</option>
              <option value="km">Километр</option>
              <option value="person">Человек</option>
            </Select>
          </label>
          <label className="text-xs text-slate-500 md:col-span-2">
            Комментарий к источнику
            <textarea
              name="source_notes"
              className="mt-1 min-h-16 w-full rounded-xl border border-slate-200 p-3 text-sm outline-none focus:border-slate-400"
            />
          </label>
          <div className="sticky bottom-0 grid grid-cols-2 gap-2 border-t border-slate-200 bg-white pt-4 md:col-span-2">
            <Button type="button" variant="outline" onClick={() => dialog.current?.close()}>
              Отмена
            </Button>
            <SubmitButton>Добавить в каталог</SubmitButton>
          </div>
        </ActionForm>
      </dialog>
    </>
  );
}
