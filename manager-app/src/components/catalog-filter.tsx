"use client";

import { FormEvent, useState, useTransition } from "react";
import { usePathname, useRouter } from "next/navigation";
import { Search } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input, Select } from "@/components/ui/input";

type Category = { id: string; name: string };

export function CatalogFilter({
  categories,
  query,
  category,
}: {
  categories: Category[];
  query?: string;
  category?: string;
}) {
  const router = useRouter();
  const pathname = usePathname();
  const [search, setSearch] = useState(query ?? "");
  const [selectedCategory, setSelectedCategory] = useState(category ?? "");
  const [isPending, startTransition] = useTransition();

  function apply(nextSearch: string, nextCategory: string) {
    const params = new URLSearchParams();
    if (nextSearch.trim()) params.set("q", nextSearch.trim());
    if (nextCategory) params.set("category", nextCategory);
    const href = params.size ? `${pathname}?${params}` : pathname;
    startTransition(() => router.replace(href, { scroll: false }));
  }

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    apply(search, selectedCategory);
  }

  return (
    <form onSubmit={submit} className="grid max-w-3xl gap-2 sm:grid-cols-[1fr_240px_auto]">
      <div className="relative">
        <Search className="absolute left-3 top-3 size-4 text-slate-400" />
        <Input
          name="q"
          value={search}
          onChange={(event) => setSearch(event.target.value)}
          placeholder="Поиск по каталогу"
          className="pl-9"
        />
      </div>
      <Select
        name="category"
        value={selectedCategory}
        disabled={isPending}
        onChange={(event) => {
          const value = event.target.value;
          setSelectedCategory(value);
          apply(search, value);
        }}
      >
        <option value="">Все категории</option>
        {categories.map((item) => (
          <option key={item.id} value={item.id}>
            {item.name}
          </option>
        ))}
      </Select>
      <Button type="submit" variant="outline" disabled={isPending}>
        {isPending ? "Фильтруем…" : "Применить"}
      </Button>
    </form>
  );
}
