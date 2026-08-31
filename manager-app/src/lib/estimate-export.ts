import "server-only";

import { directus } from "@/lib/directus";
import { groupEstimateItems } from "@/lib/estimate-sections";

export type ExportEstimate = {
  id: string;
  public_id: string;
  customer_name: string | null;
  event_type: string | null;
  event_date: string | null;
  duration_days: number;
  original_request: string;
  subtotal_rub: string;
  discount_rub: string;
  total_rub: string;
};

export type ExportEstimateItem = {
  id: string;
  item_name_snapshot: string;
  item_id_snapshot: string | null;
  quantity: string;
  unit_snapshot: string;
  unit_price_rub: string;
  duration_multiplier: string;
  billing_mode: "standard" | "person_shift";
  line_total_rub: string;
  catalog_item_id: {
    category_id: { code: string; name: string; sort_order: number } | null;
  } | null;
};

export async function loadEstimateExportData(id: string) {
  const [{ data: estimate }, { data: items }] = await Promise.all([
    directus<ExportEstimate>(
      `/items/estimates/${id}?fields=id,public_id,customer_name,event_type,event_date,duration_days,original_request,subtotal_rub,discount_rub,total_rub`,
    ),
    directus<ExportEstimateItem[]>(
      `/items/estimate_items?limit=-1&sort=sort_order,created_at&filter[estimate_id][_eq]=${id}&fields=id,item_name_snapshot,item_id_snapshot,quantity,unit_snapshot,unit_price_rub,duration_multiplier,billing_mode,line_total_rub,catalog_item_id.category_id.code,catalog_item_id.category_id.name,catalog_item_id.category_id.sort_order`,
    ),
  ]);

  return { estimate, sections: groupEstimateItems(items) };
}

export function formatNumber(value: string | number) {
  return Math.round(Number(value)).toLocaleString("ru-RU");
}

export function formatMultiplier(item: ExportEstimateItem) {
  const value = Number(item.duration_multiplier);
  return item.billing_mode === "person_shift"
    ? `${formatNumber(value)} смен.`
    : `×${value.toLocaleString("ru-RU")}`;
}
