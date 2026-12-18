import "server-only";
import { z } from "zod";
import { directus } from "./directus";
import { bundleQuantity, rentalCoefficient } from "./bundle-calculation";

const uuid = z.uuid();
const quantity = z.number().min(0).max(999999999);
const text = z.string().trim().min(1).max(500);
const snapshotItemSchema = z
  .object({
    roleCode: text,
    roleName: text,
    catalogItemId: uuid.nullable(),
    alternativeGroupId: uuid.nullable(),
    baseQuantity: quantity,
    quantityMode: z.enum(["fixed", "per_guests", "per_area", "per_stage", "manual"]),
    stepSize: quantity.positive().nullable(),
    quantityPerStep: quantity.nullable(),
    minQuantity: quantity.nullable(),
    maxQuantity: quantity.nullable(),
    required: z.boolean(),
    sortOrder: z.number().int().min(0).max(2147483647),
  })
  .refine((item) => Boolean(item.catalogItemId) !== Boolean(item.alternativeGroupId));

export const bundleEstimateInput = z.object({
  bundleId: uuid,
  customerName: text,
  email: z.email().max(254).optional(),
  phone: text.optional(),
  eventDate: z.iso.date().optional(),
  eventType: text.optional(),
  venue: text.optional(),
  durationDays: z.number().int().min(1).max(365),
  guests: z.number().int().min(0).max(1000000).optional(),
  description: z.string().trim().min(1).max(10000),
  comment: z.string().trim().max(10000).optional(),
  performer: text.optional(),
  rider: z.string().trim().max(10000).optional(),
});

export const websiteLeadSchema = bundleEstimateInput.extend({
  requestId: uuid,
  proposal: z.object({
    id: text,
    version: text,
    title: text,
    url: z.url({ protocol: /^https?$/ }).max(2048),
    priceFromRub: z.number().int().min(0).max(999999999).optional(),
    reviewRider: z.boolean().default(false),
  }),
  items: z
    .array(snapshotItemSchema)
    .min(1)
    .max(200)
    .refine(
      (items) => new Set(items.map((item) => item.roleCode)).size === items.length,
      "Повторяющиеся роли в комплекте",
    ),
});

type Item = z.infer<typeof snapshotItemSchema>;
type Bundle = {
  id: string;
  code: string;
  name: string;
  description: string | null;
  event_type: string | null;
  guests_min: number | null;
  guests_max: number | null;
  version: number;
  active: boolean;
};

const bundleFields = "id,code,name,description,event_type,guests_min,guests_max,version";

export async function listIntegrationBundles(page: number) {
  const query = new URLSearchParams({
    fields: bundleFields,
    "filter[active][_eq]": "true",
    sort: "name,id",
    limit: "21",
    offset: String((page - 1) * 20),
  });
  const { data } = await directus<Bundle[]>(`/items/bundle_templates?${query}`);
  return { items: data.slice(0, 20), page, pageSize: 20, hasNext: data.length > 20 };
}

export async function loadBundleSnapshot(bundleId: string) {
  const query = new URLSearchParams({
    fields: bundleFields,
    "filter[id][_eq]": bundleId,
    "filter[active][_eq]": "true",
    limit: "1",
  });
  const {
    data: [bundle],
  } = await directus<Bundle[]>(`/items/bundle_templates?${query}`);
  if (!bundle) return null;
  const itemQuery = new URLSearchParams({
    fields:
      "role_code,role_name,catalog_item_id,alternative_group_id,base_quantity,quantity_mode,step_size,quantity_per_step,min_quantity,max_quantity,required,sort_order",
    "filter[bundle_template_id][_eq]": bundleId,
    sort: "sort_order,role_code",
    limit: "-1",
  });
  const { data } = await directus<Array<Record<string, unknown>>>(
    `/items/bundle_template_items?${itemQuery}`,
  );
  const optionalNumber = (value: unknown) => (value == null ? null : Number(value));
  const items = data.map((item) =>
    snapshotItemSchema.parse({
      roleCode: item.role_code,
      roleName: item.role_name,
      catalogItemId: item.catalog_item_id,
      alternativeGroupId: item.alternative_group_id,
      baseQuantity: Number(item.base_quantity),
      quantityMode: item.quantity_mode,
      stepSize: optionalNumber(item.step_size),
      quantityPerStep: optionalNumber(item.quantity_per_step),
      minQuantity: optionalNumber(item.min_quantity),
      maxQuantity: optionalNumber(item.max_quantity),
      required: item.required,
      sortOrder: item.sort_order,
    }),
  );
  return { ...bundle, items };
}

type Catalog = {
  id: string;
  name: string;
  item_id: string;
  estimate_billing_mode: "standard" | "person_shift";
  uses_rental_coefficients: boolean;
};
type Candidate = {
  alternative_group_id: string;
  catalog_item_id: string;
  quantity_multiplier: string;
  priority: number;
};
type Source = {
  id: string;
  catalog_item_id: Catalog;
  available_count: string;
  base_price_rub: string;
  stock_unit: string;
  source_name: string;
};

async function priceBundle(items: Item[], durationDays: number, guests?: number) {
  const groupIds = [...new Set(items.flatMap((item) => item.alternativeGroupId ?? []))];
  const candidates = groupIds.length
    ? (
        await directus<Candidate[]>(
          `/items/alternative_group_items?limit=-1&sort=priority,id&fields=alternative_group_id,catalog_item_id,quantity_multiplier,priority&filter[active][_eq]=true&filter[alternative_group_id][active][_eq]=true&filter[alternative_group_id][_in]=${groupIds.join(",")}`,
        )
      ).data
    : [];
  const catalogIds = [
    ...new Set([
      ...items.flatMap((item) => item.catalogItemId ?? []),
      ...candidates.map((item) => item.catalog_item_id),
    ]),
  ];
  const sources = catalogIds.length
    ? (
        await directus<Source[]>(
          `/items/stock_sources?limit=-1&sort=selection_rank,base_price_rub,id&fields=id,available_count,base_price_rub,stock_unit,source_name,catalog_item_id.id,catalog_item_id.name,catalog_item_id.item_id,catalog_item_id.estimate_billing_mode,catalog_item_id.uses_rental_coefficients&filter[active][_eq]=true&filter[source_assignment_status][_eq]=confirmed&filter[availability_status][_eq]=available&filter[base_price_rub][_gt]=0&filter[catalog_item_id][active][_eq]=true&filter[catalog_item_id][_in]=${catalogIds.join(",")}`,
        )
      ).data
    : [];
  const remaining = new Map(sources.map((source) => [source.id, Number(source.available_count)]));

  return items.flatMap((item) => {
    const rule = bundleQuantity(item, guests);
    const warnings: string[] = [];
    if (rule.needsReview) warnings.push("Уточнить количество");
    if (rule.quantity === 0 && !item.required && !rule.needsReview) return [];
    if (rule.quantity === 0 && !rule.needsReview) warnings.push("Уточнить количество");
    const amount = Math.max(1, Math.ceil(rule.quantity));
    const options = item.catalogItemId
      ? [{ catalog_item_id: item.catalogItemId, quantity_multiplier: 1 }]
      : candidates.filter(
          (candidate) => candidate.alternative_group_id === item.alternativeGroupId,
        );
    const selected = options.flatMap((option) => {
      const quantity = Math.ceil(amount * Number(option.quantity_multiplier));
      const source = sources.find(
        (source) =>
          source.catalog_item_id.id === option.catalog_item_id &&
          (remaining.get(source.id) ?? 0) >= quantity,
      );
      return source ? [{ source, quantity }] : [];
    })[0];
    const source = selected?.source;
    const catalog = source?.catalog_item_id;
    if (selected)
      remaining.set(
        selected.source.id,
        (remaining.get(selected.source.id) ?? 0) - selected.quantity,
      );
    else warnings.push("Нет подтверждённого источника с достаточным остатком и ценой");

    const billingMode = catalog?.estimate_billing_mode ?? "standard";
    if (billingMode === "person_shift") warnings.push("Уточнить количество смен");
    return [
      {
        role_code: item.roleCode,
        item_name_snapshot: catalog?.name ?? item.roleName,
        item_id_snapshot: catalog?.item_id ?? null,
        catalog_item_id: catalog?.id ?? null,
        unit_snapshot: source?.stock_unit ?? "шт",
        quantity: selected?.quantity ?? amount,
        unit_price_rub: source?.base_price_rub ?? 0,
        billing_mode: billingMode,
        uses_rental_coefficients: catalog?.uses_rental_coefficients ?? false,
        duration_multiplier:
          billingMode === "standard" && catalog?.uses_rental_coefficients
            ? rentalCoefficient(durationDays)
            : 1,
        selection_reason: source ? `Источник: ${source.source_name}` : null,
        warnings,
        sort_order: item.sortOrder,
      },
    ];
  });
}

export async function loadIntegrationBundle(bundleId: string) {
  const bundle = await loadBundleSnapshot(bundleId);
  if (!bundle) return null;

  const {
    data: [pricing],
  } = await directus<Array<{ budget_min_rub: string | null }>>(
    `/items/bundle_templates?fields=budget_min_rub&limit=1&filter[id][_eq]=${bundle.id}`,
  );
  let price = pricing?.budget_min_rub == null ? null : Number(pricing.budget_min_rub);

  if (price === null) {
    const rows = await priceBundle(bundle.items, 1, bundle.guests_min ?? undefined);
    if (rows.length && rows.every((row) => row.warnings.length === 0)) {
      price = rows.reduce(
        (sum, row) => sum + Number(row.unit_price_rub) * row.quantity * row.duration_multiplier,
        0,
      );
    }
  }

  return {
    ...bundle,
    priceFromRub: price !== null && price >= 0 && price <= 999999999 ? Math.ceil(price) : null,
  };
}

type Estimate = { id: string; public_id: string };

export async function findWebsiteEstimate(requestId: string) {
  const {
    data: [estimate],
  } = await directus<Estimate[]>(
    `/items/estimates?fields=id,public_id&limit=1&filter[website_request_id][_eq]=${requestId}`,
  );
  return estimate;
}

export async function saveBundleEstimate(
  input: Omit<z.infer<typeof bundleEstimateInput>, "bundleId"> & { bundleId?: string },
  items: Item[] | null,
  website?: { requestId: string; title: string; url: string },
) {
  const bundleItems = items
    ? await priceBundle(items, input.durationDays, input.guests)
    : undefined;
  if (bundleItems?.length === 0) throw new Error("В комплекте нет позиций для расчёта");

  const { data } = await directus<Estimate>("/items/estimates?fields=id,public_id", {
    method: "POST",
    body: JSON.stringify({
      customer_name: input.customerName,
      customer_email: input.email,
      customer_phone: input.phone,
      original_request: input.description,
      event_date: input.eventDate,
      event_type: input.eventType,
      guests_count: input.guests,
      duration_days: input.durationDays,
      selected_bundle_id: input.bundleId,
      website_request_id: website?.requestId,
      status: "draft",
      parsed_request: {
        bundleItems,
        website,
        venue: input.venue,
        comment: input.comment,
        performer: input.performer,
        rider: input.rider,
      },
    }),
  });
  return data;
}

export async function receiveWebsiteLead(input: z.infer<typeof websiteLeadSchema>) {
  async function storedLead() {
    const {
      data: [request],
    } = await directus<Array<{ payload: unknown }>>(
      `/items/website_estimate_requests?fields=payload&limit=1&filter[form_variant][_eq]=proposal&filter[id][_eq]=${input.requestId}`,
    );
    return request && websiteLeadSchema.parse(request.payload);
  }

  let lead = await storedLead();
  if (!lead) {
    try {
      await directus("/items/website_estimate_requests", {
        method: "POST",
        body: JSON.stringify({ id: input.requestId, payload: input }),
      });
      lead = input;
    } catch (error) {
      lead = await storedLead();
      if (!lead) throw error;
    }
  }

  const existing = await findWebsiteEstimate(lead.requestId);
  if (existing) return existing;
  try {
    return await saveBundleEstimate(lead, lead.items, {
      ...lead.proposal,
      requestId: lead.requestId,
    });
  } catch (error) {
    const concurrent = await findWebsiteEstimate(lead.requestId);
    if (concurrent) return concurrent;
    throw error;
  }
}
