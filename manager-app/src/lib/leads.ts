import "server-only";
import { z } from "zod";
import { directus } from "./directus";
import {
  findWebsiteEstimate,
  loadBundleSnapshot,
  saveBundleEstimate,
  websiteLeadSchema,
} from "./bundle-estimates";
import type { pageLeadSchema } from "./page-lead";

export const leadStatuses = {
  new: "Новая",
  in_progress: "В работе",
  closed: "Закрыта",
};
export const leadStatusSchema = z.enum(["new", "in_progress", "closed"]);
export const formLabels = {
  short: "Короткая форма",
  extended: "Подробная форма",
  proposal: "Предложение",
};

type Proposal = z.infer<typeof websiteLeadSchema>;
type PageLead = z.infer<typeof pageLeadSchema>;
type Lead = {
  id: string;
  created_at: string;
  status: keyof typeof leadStatuses | null;
  form_variant: keyof typeof formLabels;
  payload: (PageLead | Proposal) & {
    proposal?: Proposal["proposal"];
    items?: Proposal["items"];
    equipment?: string[];
    pageUrl?: string;
  };
  bundle_status: "published" | "none" | "captured" | "empty" | "unavailable";
  bundle_snapshot: Awaited<ReturnType<typeof loadBundleSnapshot>>;
};

export function sourceUrl(lead: Lead) {
  return lead.payload.pageUrl ?? lead.payload.proposal?.url;
}

export function originalBundle(lead: Lead) {
  const { proposal, items, bundleId } = lead.payload;
  if (proposal && items && bundleId) return { id: bundleId, name: proposal.title, items };
  return lead.bundle_snapshot;
}

export function receivedAt(date: string) {
  return new Intl.DateTimeFormat("ru-RU", {
    dateStyle: "short",
    timeStyle: "short",
    timeZone: "Europe/Moscow",
  }).format(new Date(date));
}

const fields = "id,created_at,status,form_variant,payload,bundle_status,bundle_snapshot";
export async function getLead(id: string) {
  const { data } = await directus<Array<Lead & { manager_notes: string | null }>>(
    `/items/website_estimate_requests?fields=${fields},manager_notes&filter[id][_eq]=${id}&limit=1`,
  );
  return data[0];
}

export async function listLeads(page: number, status?: keyof typeof leadStatuses) {
  const size = 20;
  const query = new URLSearchParams({
    fields,
    sort: "-created_at,id",
    limit: String(size + 1),
    offset: String((page - 1) * size),
  });
  if (status) query.set("filter[status][_eq]", status);
  const { data } = await directus<Lead[]>(`/items/website_estimate_requests?${query}`);
  const rows = data.slice(0, size);
  const linked = new Map<string, string>();
  if (rows.length) {
    const ids = rows.map((row) => row.id).join(",");
    const { data: estimates } = await directus<
      Array<{ website_request_id: string; public_id: string }>
    >(
      `/items/estimates?fields=website_request_id,public_id&filter[website_request_id][_in]=${ids}&limit=${size}`,
    );
    for (const estimate of estimates) linked.set(estimate.website_request_id, estimate.public_id);
  }
  return { rows, linked, hasNext: data.length > size };
}

export const draftSchema = z.object({
  id: z.uuid(),
  selection: z.union([z.literal("manual"), z.literal("snapshot"), z.uuid()]),
  description: z.string().trim().max(10000),
  days: z.coerce.number().int().min(1).max(365),
});

export async function draftFromLead(input: z.infer<typeof draftSchema>) {
  const existing = await findWebsiteEstimate(input.id);
  if (existing) return existing;
  const lead = await getLead(input.id);
  if (!lead) return null;
  const { payload } = lead;
  let bundle = null;
  if (input.selection === "snapshot") bundle = originalBundle(lead);
  else if (input.selection !== "manual") bundle = await loadBundleSnapshot(input.selection);
  if (input.selection !== "manual" && !bundle?.items.length) return null;
  const description = input.description || (bundle && `Основание — комплект «${bundle.name}»`);
  if (!description) return null;

  try {
    return await saveBundleEstimate(
      {
        ...payload,
        bundleId: bundle?.id,
        description,
        durationDays: input.days,
      },
      bundle?.items ?? null,
      {
        ...payload.proposal,
        requestId: lead.id,
        title: payload.proposal?.title ?? formLabels[lead.form_variant],
        url: sourceUrl(lead) ?? "",
      },
    );
  } catch (error) {
    // The unique website_request_id also protects separate tabs and concurrent managers.
    const concurrent = await findWebsiteEstimate(input.id);
    if (concurrent) return concurrent;
    throw error;
  }
}
