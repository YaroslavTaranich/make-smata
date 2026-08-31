export type EstimateSectionCategory = {
  code?: string | null;
  name?: string | null;
  sort_order?: number | null;
};

export type SectionableEstimateItem = {
  id: string;
  item_id_snapshot?: string | null;
  billing_mode?: "standard" | "person_shift";
  catalog_item_id?: { category_id?: EstimateSectionCategory | null } | null;
};

export type EstimateSection<T> = {
  code: string;
  name: string;
  items: T[];
};

const sectionNames: Record<string, string> = {
  audio: "Звук",
  lighting: "Свет",
  consumable: "Расходные материалы",
  personnel: "Персонал",
  transport: "Транспорт",
  uncategorized: "Прочее",
};

function fallbackCode(item: SectionableEstimateItem) {
  if (item.billing_mode === "person_shift") return "personnel";
  const itemId = item.item_id_snapshot ?? "";
  if (itemId.startsWith("AUD-")) return "audio";
  if (itemId.startsWith("LIG-")) return "lighting";
  if (itemId.startsWith("CON-")) return "consumable";
  if (itemId.startsWith("PER-")) return "personnel";
  if (itemId.startsWith("TRN-")) return "transport";
  return "uncategorized";
}

function sectionOrder(code: string, sortOrder: number) {
  if (code === "audio") return 100;
  if (code === "lighting") return 200;
  if (code === "consumable") return 900;
  if (code === "personnel") return 910;
  if (code === "transport") return 920;
  return 300 + sortOrder;
}

export function groupEstimateItems<T extends SectionableEstimateItem>(
  items: T[],
): EstimateSection<T>[] {
  const groups = new Map<string, { name: string; order: number; items: T[] }>();

  items.forEach((item) => {
    const category = item.catalog_item_id?.category_id;
    const code = category?.code || fallbackCode(item);
    const name = category?.name || sectionNames[code] || "Прочее";
    const order = sectionOrder(code, Number(category?.sort_order ?? 500));
    const group = groups.get(code) ?? { name, order, items: [] };
    group.items.push(item);
    groups.set(code, group);
  });

  return Array.from(groups.entries())
    .sort(
      ([, left], [, right]) =>
        left.order - right.order || left.name.localeCompare(right.name, "ru"),
    )
    .map(([code, group]) => ({ code, name: group.name, items: group.items }));
}
