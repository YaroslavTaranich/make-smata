"use server";

import { rentalCoefficient } from "@/lib/bundle-calculation";
import {
  bundleEstimateInput,
  loadBundleSnapshot,
  saveBundleEstimate,
} from "@/lib/bundle-estimates";
import { revalidatePath } from "next/cache";
import { z } from "zod";
import { directus } from "@/lib/directus";
import type { ActionState } from "@/lib/action-state";
import { draftFromLead, draftSchema, leadStatusSchema } from "@/lib/leads";
import { redirect } from "next/navigation";

const leadUpdate = z.object({
  id: z.uuid(),
  status: leadStatusSchema.nullable(),
  manager_notes: z.string().trim().max(10000),
});

export async function updateLead(_: ActionState, formData: FormData): Promise<ActionState> {
  const input = leadUpdate.safeParse({
    id: formData.get("id"),
    status: formData.get("status") || null,
    manager_notes: formData.get("manager_notes"),
  });
  if (!input.success) return failure(new Error("Проверьте статус и заметки"));
  const { id, status, manager_notes } = input.data;
  try {
    await directus(`/items/website_estimate_requests/${id}`, {
      method: "PATCH",
      body: JSON.stringify({ status, manager_notes: manager_notes || null }),
    });
    revalidatePath("/leads");
    revalidatePath(`/leads/${id}`);
    return success("Заявка сохранена");
  } catch {
    return failure(new Error("Не удалось сохранить заявку. Повторите попытку."));
  }
}

export async function createLeadEstimate(_: ActionState, formData: FormData): Promise<ActionState> {
  const input = draftSchema.safeParse(Object.fromEntries(formData));
  if (!input.success) return failure(new Error("Проверьте комплект, срок аренды и описание"));
  let estimate;
  try {
    estimate = await draftFromLead(input.data);
    if (!estimate) return failure(new Error("Укажите задачу или выберите доступный комплект"));
  } catch {
    return failure(
      new Error("Не удалось создать смету. Проверьте комплект или повторите попытку."),
    );
  }
  revalidatePath("/leads");
  revalidatePath(`/leads/${input.data.id}`);
  revalidatePath("/estimates");
  revalidatePath("/");
  redirect(`/estimates/${estimate.id}`);
}

function success(message: string, href?: string): ActionState {
  return { status: "success", message, nonce: Date.now(), href };
}
function failure(error: unknown): ActionState {
  const message =
    error instanceof z.ZodError
      ? (error.issues[0]?.message ?? "Проверьте заполненные поля")
      : error instanceof Error
        ? error.message
        : "Не удалось сохранить изменения";
  return { status: "error", message, nonce: Date.now() };
}

function categoryUsesRentalCoefficients(categoryCode: string) {
  return !["transport", "personnel", "consumable"].includes(categoryCode);
}

const sourceSchema = z.object({
  id: z.string().uuid(),
  catalog_item_id: z.string().uuid(),
  category_id: z.string().uuid(),
  source_target: z.string().min(1),
  available_count: z.coerce.number().int().min(0),
  base_price_rub: z.coerce.number().int().min(0),
  availability_status: z.enum(["available", "on_request", "unavailable"]),
  selection_rank: z.coerce.number().int().min(0),
});

async function resolveSourceTarget(sourceTarget: string) {
  if (sourceTarget === "own")
    return { source_type: "own", partner_id: null, source_name: "Собственный склад" };
  const partnerId = z.string().uuid("Выберите корректного партнёра").parse(sourceTarget);
  const { data: partner } = await directus<{ id: string; name: string; active: boolean }>(
    `/items/partners/${partnerId}?fields=id,name,active`,
  );
  if (!partner.active) throw new Error("Выбранный партнёр выключен");
  return { source_type: "partner", partner_id: partner.id, source_name: partner.name };
}

export async function updateCatalogSource(
  _: ActionState,
  formData: FormData,
): Promise<ActionState> {
  try {
    const value = sourceSchema.parse(Object.fromEntries(formData));
    const [{ data: category }, sourceTarget] = await Promise.all([
      directus<{ code: string }>(`/items/categories/${value.category_id}?fields=code`),
      resolveSourceTarget(value.source_target),
    ]);
    await Promise.all([
      directus(`/items/catalog_items/${value.catalog_item_id}`, {
        method: "PATCH",
        body: JSON.stringify({
          category_id: value.category_id,
          uses_rental_coefficients: categoryUsesRentalCoefficients(category.code),
        }),
      }),
      directus(`/items/stock_sources/${value.id}`, {
        method: "PATCH",
        body: JSON.stringify({
          ...sourceTarget,
          source_assignment_status: "confirmed",
          available_count: value.available_count,
          base_price_rub: value.base_price_rub,
          availability_status: value.availability_status,
          selection_rank: value.selection_rank,
        }),
      }),
    ]);
    revalidatePath("/catalog");
    revalidatePath("/");
    return success("Товар и источник сохранены");
  } catch (error) {
    return failure(error);
  }
}

const catalogNameSchema = z.object({
  id: z.string().uuid(),
  name: z.string().trim().min(2, "Название слишком короткое"),
});
export async function updateCatalogItemName(
  _: ActionState,
  formData: FormData,
): Promise<ActionState> {
  try {
    const value = catalogNameSchema.parse(Object.fromEntries(formData));
    await directus(`/items/catalog_items/${value.id}`, {
      method: "PATCH",
      body: JSON.stringify({ name: value.name }),
    });
    revalidatePath("/catalog");
    revalidatePath("/estimates");
    revalidatePath("/bundles");
    return success("Название позиции сохранено");
  } catch (error) {
    return failure(error);
  }
}

const catalogReviewSchema = z.object({ id: z.string().uuid() });
export async function markCatalogItemReviewed(
  _: ActionState,
  formData: FormData,
): Promise<ActionState> {
  try {
    const { id } = catalogReviewSchema.parse(Object.fromEntries(formData));
    await directus(`/items/catalog_items/${id}`, {
      method: "PATCH",
      body: JSON.stringify({ normalization_status: "verified", review_note: null }),
    });
    revalidatePath("/catalog");
    return success("Позиция отмечена как проверенная");
  } catch (error) {
    return failure(error);
  }
}

const createCatalogItemSchema = z.object({
  item_id: z.string().trim().optional(),
  name: z.string().trim().min(2),
  category_id: z.string().uuid(),
  item_type: z.enum([
    "equipment",
    "kit",
    "consumable",
    "personnel",
    "transport",
    "delivery",
    "service",
  ]),
  subcategory: z.string().trim().optional(),
  brand: z.string().trim().optional(),
  model: z.string().trim().optional(),
  description: z.string().trim().optional(),
  system_family: z.string().trim().optional(),
  compatibility_group: z.string().trim().optional(),
  use_tags: z.string().trim().optional(),
  stock_unit: z.string().trim().min(1),
  billing_unit: z.enum(["item_day", "shift", "hour", "kilometer", "trip", "fixed"]),
  estimate_billing_mode: z.enum(["standard", "person_shift"]),
  normalization_status: z.enum(["verified", "needs_review"]),
  source_target: z.string().min(1),
  available_count: z.coerce.number().int().min(0),
  base_price_rub: z.coerce.number().int().min(0),
  availability_status: z.enum(["available", "on_request", "unavailable"]),
  price_basis: z.enum(["day1", "shift", "unit", "km", "person"]),
  selection_rank: z.coerce.number().int().min(0),
  source_notes: z.string().trim().optional(),
});

export async function createCatalogItem(_: ActionState, formData: FormData): Promise<ActionState> {
  let createdItemId: string | null = null;
  try {
    const value = createCatalogItemSchema.parse(Object.fromEntries(formData));
    const [{ data: category }, sourceTarget] = await Promise.all([
      directus<{ code: string }>(`/items/categories/${value.category_id}?fields=code`),
      resolveSourceTarget(value.source_target),
    ]);
    const stableItemId = value.item_id || `MAN-${Date.now()}`;
    const { data: item } = await directus<{ id: string }>("/items/catalog_items", {
      method: "POST",
      body: JSON.stringify({
        item_id: stableItemId,
        active: true,
        item_type: value.item_type,
        category_id: value.category_id,
        subcategory: value.subcategory || null,
        brand: value.brand || null,
        model: value.model || null,
        name: value.name,
        description: value.description || null,
        system_family: value.system_family || null,
        compatibility_group: value.compatibility_group || null,
        use_tags: value.use_tags
          ? value.use_tags
              .split(",")
              .map((tag) => tag.trim())
              .filter(Boolean)
          : [],
        available_count: value.available_count,
        stock_unit: value.stock_unit,
        rental_price_day1_rub: value.base_price_rub,
        billing_unit: value.billing_unit,
        normalization_status: value.normalization_status,
        review_note:
          value.normalization_status === "needs_review"
            ? "Добавлено менеджером и требует проверки."
            : null,
        estimate_billing_mode: value.estimate_billing_mode,
        uses_rental_coefficients: categoryUsesRentalCoefficients(category.code),
      }),
    });
    createdItemId = item.id;
    await directus("/items/stock_sources", {
      method: "POST",
      body: JSON.stringify({
        source_id: `SRC-MAN-${Date.now()}`,
        catalog_item_id: item.id,
        ...sourceTarget,
        source_assignment_status: "confirmed",
        available_count: value.available_count,
        stock_unit: value.stock_unit,
        availability_status: value.availability_status,
        base_price_rub: value.base_price_rub,
        price_basis: value.price_basis,
        selection_rank: value.selection_rank,
        active: true,
        last_confirmed_on: new Date().toISOString().slice(0, 10),
        notes: value.source_notes || null,
      }),
    });
    revalidatePath("/catalog");
    revalidatePath("/");
    return success("Позиция и источник добавлены в каталог");
  } catch (error) {
    if (createdItemId) {
      try {
        await directus(`/items/catalog_items/${createdItemId}`, { method: "DELETE" });
      } catch {
        /* best-effort rollback of a new orphan */
      }
    }
    return failure(error);
  }
}

const addCatalogSourceSchema = z.object({
  catalog_item_id: z.string().uuid(),
  source_target: z.string().min(1),
  stock_unit: z.string().trim().min(1),
  available_count: z.coerce.number().int().min(0),
  base_price_rub: z.coerce.number().int().min(0),
  availability_status: z.enum(["available", "on_request", "unavailable"]),
  price_basis: z.enum(["day1", "shift", "unit", "km", "person"]),
  selection_rank: z.coerce.number().int().min(0),
  source_notes: z.string().trim().optional(),
});

export async function addCatalogSource(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = addCatalogSourceSchema.parse(Object.fromEntries(formData));
    const sourceTarget = await resolveSourceTarget(value.source_target);
    await directus("/items/stock_sources", {
      method: "POST",
      body: JSON.stringify({
        source_id: `SRC-MAN-${Date.now()}`,
        catalog_item_id: value.catalog_item_id,
        ...sourceTarget,
        source_assignment_status: "confirmed",
        available_count: value.available_count,
        stock_unit: value.stock_unit,
        availability_status: value.availability_status,
        base_price_rub: value.base_price_rub,
        price_basis: value.price_basis,
        selection_rank: value.selection_rank,
        active: true,
        last_confirmed_on: new Date().toISOString().slice(0, 10),
        notes: value.source_notes || null,
      }),
    });
    revalidatePath("/catalog");
    revalidatePath("/");
    return success("Дополнительный источник добавлен");
  } catch (error) {
    return failure(error);
  }
}

const partnerSchema = z.object({
  name: z.string().trim().min(2, "Укажите название партнёра"),
  selection_rank: z.coerce.number().int().min(20),
});
export async function createPartner(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = partnerSchema.parse(Object.fromEntries(formData));
    await directus("/items/partners", {
      method: "POST",
      body: JSON.stringify({
        partner_id: `PRT-${Date.now()}`,
        name: value.name,
        selection_rank: value.selection_rank,
        active: true,
      }),
    });
    revalidatePath("/partners");
    revalidatePath("/");
    return success("Партнёр добавлен");
  } catch (error) {
    return failure(error);
  }
}

const categorySchema = z.object({
  id: z.string().uuid(),
  name: z.string().trim().min(2),
  sort_order: z.coerce.number().int().min(0),
});
export async function updateCategory(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = categorySchema.parse(Object.fromEntries(formData));
    await directus(`/items/categories/${value.id}`, {
      method: "PATCH",
      body: JSON.stringify({
        name: value.name,
        sort_order: value.sort_order,
        active: formData.get("active") === "on",
      }),
    });
    revalidatePath("/categories");
    revalidatePath("/catalog");
    return success("Категория сохранена");
  } catch (error) {
    return failure(error);
  }
}

const newCategorySchema = z.object({
  name: z.string().trim().min(2),
  sort_order: z.coerce.number().int().min(0),
});
export async function createCategory(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = newCategorySchema.parse(Object.fromEntries(formData));
    await directus("/items/categories", {
      method: "POST",
      body: JSON.stringify({
        code: `category_${Date.now()}`,
        name: value.name,
        sort_order: value.sort_order,
        active: true,
      }),
    });
    revalidatePath("/categories");
    revalidatePath("/catalog");
    return success("Категория создана");
  } catch (error) {
    return failure(error);
  }
}

const bundleSchema = z.object({
  name: z.string().trim().min(3),
  event_type: z.string().trim().optional(),
});
export async function createBundle(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = bundleSchema.parse(Object.fromEntries(formData));
    await directus("/items/bundle_templates", {
      method: "POST",
      body: JSON.stringify({
        code: `bundle_${Date.now()}`,
        name: value.name,
        event_type: value.event_type || null,
        active: true,
        priority: 100,
      }),
    });
    revalidatePath("/bundles");
    return success("Комплект создан — теперь можно открыть и наполнить его");
  } catch (error) {
    return failure(error);
  }
}

const bundleItemSchema = z.object({
  bundle_template_id: z.string().uuid(),
  catalog_item_id: z.string().uuid(),
  role_name: z.string().trim().min(2),
  base_quantity: z.coerce.number().int().positive(),
});
export async function addBundleItem(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = bundleItemSchema.parse(Object.fromEntries(formData));
    await directus("/items/bundle_template_items", {
      method: "POST",
      body: JSON.stringify({
        bundle_template_id: value.bundle_template_id,
        catalog_item_id: value.catalog_item_id,
        role_code: `item_${Date.now()}`,
        role_name: value.role_name,
        quantity_mode: "fixed",
        base_quantity: value.base_quantity,
        required: true,
        allow_manager_override: true,
        sort_order: 100,
      }),
    });
    revalidatePath(`/bundles/${value.bundle_template_id}`);
    return success("Товар добавлен в комплект");
  } catch (error) {
    return failure(error);
  }
}

const bundleItemUpdateSchema = z.object({
  id: z.string().uuid(),
  bundle_template_id: z.string().uuid(),
  base_quantity: z.coerce.number().int().positive(),
  sort_order: z.coerce.number().int().min(0),
});
export async function updateBundleItem(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = bundleItemUpdateSchema.parse(Object.fromEntries(formData));
    await directus(`/items/bundle_template_items/${value.id}`, {
      method: "PATCH",
      body: JSON.stringify({
        base_quantity: value.base_quantity,
        sort_order: value.sort_order,
        required: formData.get("required") === "on",
      }),
    });
    revalidatePath(`/bundles/${value.bundle_template_id}`);
    return success("Позиция комплекта сохранена");
  } catch (error) {
    return failure(error);
  }
}

const bundleItemDeleteSchema = z.object({
  id: z.string().uuid(),
  bundle_template_id: z.string().uuid(),
});
export async function deleteBundleItem(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = bundleItemDeleteSchema.parse(Object.fromEntries(formData));
    await directus(`/items/bundle_template_items/${value.id}`, { method: "DELETE" });
    revalidatePath(`/bundles/${value.bundle_template_id}`);
    return success("Позиция удалена из комплекта");
  } catch (error) {
    return failure(error);
  }
}

const alternativeBundleSchema = z.object({
  bundle_template_id: z.string().uuid(),
  alternative_group_id: z.string().uuid(),
  role_name: z.string().trim().min(2),
  base_quantity: z.coerce.number().int().positive(),
});
export async function addBundleAlternative(
  _: ActionState,
  formData: FormData,
): Promise<ActionState> {
  try {
    const value = alternativeBundleSchema.parse(Object.fromEntries(formData));
    await directus("/items/bundle_template_items", {
      method: "POST",
      body: JSON.stringify({
        bundle_template_id: value.bundle_template_id,
        alternative_group_id: value.alternative_group_id,
        role_code: `alternative_${Date.now()}`,
        role_name: value.role_name,
        quantity_mode: "fixed",
        base_quantity: value.base_quantity,
        required: true,
        allow_manager_override: true,
        sort_order: 100,
      }),
    });
    revalidatePath(`/bundles/${value.bundle_template_id}`);
    return success("Группа альтернатив добавлена в комплект");
  } catch (error) {
    return failure(error);
  }
}

async function recalculateEstimate(estimateId: string) {
  const [{ data: estimate }, { data: items }] = await Promise.all([
    directus<{ discount_rub: string }>(`/items/estimates/${estimateId}?fields=discount_rub`),
    directus<Array<{ line_total_rub: string }>>(
      `/items/estimate_items?limit=-1&filter[estimate_id][_eq]=${estimateId}&fields=line_total_rub`,
    ),
  ]);
  const subtotal = items.reduce((sum, item) => sum + Number(item.line_total_rub), 0);
  const discount = Number(estimate.discount_rub ?? 0);
  await directus(`/items/estimates/${estimateId}`, {
    method: "PATCH",
    body: JSON.stringify({ subtotal_rub: subtotal, total_rub: Math.max(0, subtotal - discount) }),
  });
}

const optionalNonnegativeInteger = z
  .union([z.literal(""), z.coerce.number().int().min(0)])
  .optional();
const estimateSchema = z.object({
  customer_name: z.string().trim().min(2),
  original_request: z.string().trim().min(5),
  customer_email: z.string().trim().optional(),
  customer_phone: z.string().trim().optional(),
  event_date: z.string().optional(),
  event_type: z.string().trim().optional(),
  duration_days: z.coerce.number().int().positive(),
  guests_count: optionalNonnegativeInteger,
  manager_notes: z.string().trim().optional(),
});
export async function createEstimate(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = estimateSchema.parse(Object.fromEntries(formData));
    const { data } = await directus<{ id: string; public_id: string }>("/items/estimates", {
      method: "POST",
      body: JSON.stringify({
        ...value,
        customer_email: value.customer_email || null,
        customer_phone: value.customer_phone || null,
        event_date: value.event_date || null,
        event_type: value.event_type || null,
        guests_count: value.guests_count ? Number(value.guests_count) : null,
        manager_notes: value.manager_notes || null,
        status: "draft",
      }),
    });
    revalidatePath("/estimates");
    revalidatePath("/");
    return success(`Черновик ${data.public_id} создан`, `/estimates/${data.id}`);
  } catch (error) {
    return failure(error);
  }
}

const estimateDetailsSchema = z.object({
  id: z.string().uuid(),
  customer_name: z.string().trim().min(2),
  original_request: z.string().trim().min(5),
  customer_email: z.string().trim().optional(),
  customer_phone: z.string().trim().optional(),
  event_date: z.string().optional(),
  event_type: z.string().trim().optional(),
  duration_days: z.coerce.number().int().positive(),
  guests_count: optionalNonnegativeInteger,
  discount_rub: z.coerce.number().int().min(0),
  manager_notes: z.string().trim().optional(),
});
export async function updateEstimateDetails(
  _: ActionState,
  formData: FormData,
): Promise<ActionState> {
  try {
    const value = estimateDetailsSchema.parse(Object.fromEntries(formData));
    await directus(`/items/estimates/${value.id}`, {
      method: "PATCH",
      body: JSON.stringify({
        customer_name: value.customer_name,
        original_request: value.original_request,
        customer_email: value.customer_email || null,
        customer_phone: value.customer_phone || null,
        event_date: value.event_date || null,
        event_type: value.event_type || null,
        duration_days: value.duration_days,
        guests_count: value.guests_count ? Number(value.guests_count) : null,
        discount_rub: value.discount_rub,
        manager_notes: value.manager_notes || null,
      }),
    });
    const { data: estimateItems } = await directus<
      Array<{ id: string; billing_mode: string; uses_rental_coefficients: boolean }>
    >(
      `/items/estimate_items?limit=-1&filter[estimate_id][_eq]=${value.id}&fields=id,billing_mode,uses_rental_coefficients`,
    );
    await Promise.all(
      estimateItems
        .filter((item) => item.billing_mode === "standard")
        .map((item) =>
          directus(`/items/estimate_items/${item.id}`, {
            method: "PATCH",
            body: JSON.stringify({
              duration_multiplier: item.uses_rental_coefficients
                ? rentalCoefficient(value.duration_days)
                : 1,
            }),
          }),
        ),
    );
    await recalculateEstimate(value.id);
    revalidatePath(`/estimates/${value.id}`);
    revalidatePath("/estimates");
    return success("Данные сметы сохранены");
  } catch (error) {
    return failure(error);
  }
}

const estimateStatusSchema = z.object({
  id: z.string().uuid(),
  status: z.enum(["draft", "calculated", "approved", "rejected"]),
});

export async function updateEstimateStatus(
  _: ActionState,
  formData: FormData,
): Promise<ActionState> {
  try {
    const value = estimateStatusSchema.parse(Object.fromEntries(formData));
    await directus(`/items/estimates/${value.id}`, {
      method: "PATCH",
      body: JSON.stringify({ status: value.status }),
    });
    revalidatePath(`/estimates/${value.id}`);
    revalidatePath("/estimates");
    revalidatePath("/");
    return success("Статус сметы сохранён");
  } catch (error) {
    return failure(error);
  }
}

const estimateItemSchema = z.object({
  estimate_id: z.string().uuid(),
  catalog_item_id: z.string().uuid(),
  item_name_snapshot: z.string().min(1),
  item_id_snapshot: z.string().min(1),
  unit_snapshot: z.string().min(1),
  billing_mode: z.enum(["standard", "person_shift"]),
  shift_count: z.coerce.number().int().positive(),
  quantity: z.coerce.number().int().positive(),
  unit_price_rub: z.coerce.number().int().min(0),
});
export async function addEstimateItem(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = estimateItemSchema.parse(Object.fromEntries(formData));
    const [{ data: estimate }, { data: catalogItem }] = await Promise.all([
      directus<{ duration_days: number }>(
        `/items/estimates/${value.estimate_id}?fields=duration_days`,
      ),
      directus<{ uses_rental_coefficients: boolean }>(
        `/items/catalog_items/${value.catalog_item_id}?fields=uses_rental_coefficients`,
      ),
    ]);
    const durationMultiplier =
      value.billing_mode === "person_shift"
        ? value.shift_count
        : catalogItem.uses_rental_coefficients
          ? rentalCoefficient(estimate.duration_days)
          : 1;
    await directus("/items/estimate_items", {
      method: "POST",
      body: JSON.stringify({
        estimate_id: value.estimate_id,
        catalog_item_id: value.catalog_item_id,
        item_name_snapshot: value.item_name_snapshot,
        item_id_snapshot: value.item_id_snapshot,
        unit_snapshot: value.unit_snapshot,
        billing_mode: value.billing_mode,
        uses_rental_coefficients: catalogItem.uses_rental_coefficients,
        quantity: value.quantity,
        unit_price_rub: value.unit_price_rub,
        duration_multiplier: durationMultiplier,
        is_manual: true,
        sort_order: 100,
      }),
    });
    await recalculateEstimate(value.estimate_id);
    revalidatePath(`/estimates/${value.estimate_id}`);
    revalidatePath("/estimates");
    return success("Позиция добавлена в смету");
  } catch (error) {
    return failure(error);
  }
}

const estimateItemUpdateSchema = z.object({
  id: z.string().uuid(),
  estimate_id: z.string().uuid(),
  billing_mode: z.enum(["standard", "person_shift"]),
  shift_count: z.coerce.number().int().positive(),
  quantity: z.coerce.number().int().positive(),
  unit_price_rub: z.coerce.number().int().min(0),
});
export async function updateEstimateItem(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = estimateItemUpdateSchema.parse(Object.fromEntries(formData));
    await directus(`/items/estimate_items/${value.id}`, {
      method: "PATCH",
      body: JSON.stringify({
        quantity: value.quantity,
        unit_price_rub: value.unit_price_rub,
        ...(value.billing_mode === "person_shift"
          ? { duration_multiplier: value.shift_count }
          : {}),
      }),
    });
    await recalculateEstimate(value.estimate_id);
    revalidatePath(`/estimates/${value.estimate_id}`);
    revalidatePath("/estimates");
    return success("Строка сметы сохранена");
  } catch (error) {
    return failure(error);
  }
}

const estimateItemDeleteSchema = z.object({
  id: z.string().uuid(),
  estimate_id: z.string().uuid(),
});
export async function deleteEstimateItem(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const value = estimateItemDeleteSchema.parse(Object.fromEntries(formData));
    await directus(`/items/estimate_items/${value.id}`, { method: "DELETE" });
    await recalculateEstimate(value.estimate_id);
    revalidatePath(`/estimates/${value.estimate_id}`);
    revalidatePath("/estimates");
    return success("Строка удалена из сметы");
  } catch (error) {
    return failure(error);
  }
}

const duplicateEstimateSchema = z.object({ id: z.string().uuid() });
export async function duplicateEstimate(_: ActionState, formData: FormData): Promise<ActionState> {
  try {
    const { id } = duplicateEstimateSchema.parse(Object.fromEntries(formData));
    const [{ data: source }, { data: items }] = await Promise.all([
      directus<Record<string, unknown>>(
        `/items/estimates/${id}?fields=customer_name,customer_email,customer_phone,original_request,event_date,event_type,venue_type,guests_count,duration_days,budget_rub,selected_bundle_id,discount_rub,manager_notes`,
      ),
      directus<Array<Record<string, unknown>>>(
        `/items/estimate_items?limit=-1&sort=sort_order&filter[estimate_id][_eq]=${id}&fields=catalog_item_id,source_bundle_item_id,role_code,item_name_snapshot,item_id_snapshot,quantity,unit_snapshot,unit_price_rub,duration_multiplier,billing_mode,uses_rental_coefficients,is_manual,selection_reason,warnings,sort_order`,
      ),
    ]);
    const { data: copy } = await directus<{ id: string; public_id: string }>("/items/estimates", {
      method: "POST",
      body: JSON.stringify({
        ...source,
        status: "draft",
        customer_name: source.customer_name ? `${source.customer_name} — копия` : "Копия сметы",
        manager_notes: source.manager_notes
          ? `${source.manager_notes}\nСкопировано из сметы.`
          : "Скопировано из другой сметы.",
      }),
    });
    await Promise.all(
      items.map((item) =>
        directus("/items/estimate_items", {
          method: "POST",
          body: JSON.stringify({ ...item, estimate_id: copy.id }),
        }),
      ),
    );
    await recalculateEstimate(copy.id);
    revalidatePath("/estimates");
    revalidatePath("/");
    return success(`Создан новый черновик ${copy.public_id}`, `/estimates/${copy.id}`);
  } catch (error) {
    return failure(error);
  }
}

export async function createEstimateFromBundle(
  _: ActionState,
  formData: FormData,
): Promise<ActionState> {
  try {
    const input = bundleEstimateInput.parse({
      bundleId: formData.get("bundle_id"),
      customerName: formData.get("customer_name"),
      description: formData.get("description"),
      durationDays: Number(formData.get("duration_days")),
      guests: formData.get("guests") ? Number(formData.get("guests")) : undefined,
    });
    const bundle = await loadBundleSnapshot(input.bundleId);
    if (!bundle?.items.length) throw new Error("Выберите активный комплект с позициями");
    const estimate = await saveBundleEstimate(
      { ...input, eventType: bundle.event_type ?? undefined },
      bundle.items,
    );
    revalidatePath("/estimates");
    revalidatePath("/");
    return success(`Черновик ${estimate.public_id} создан`, `/estimates/${estimate.id}`);
  } catch (error) {
    return failure(error);
  }
}
