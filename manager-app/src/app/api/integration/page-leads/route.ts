import { revalidatePath } from "next/cache";
import { directus } from "@/lib/directus";
import { readIntegrationLead } from "@/lib/integration-lead";
import { pageLeadSchema } from "@/lib/page-lead";

export async function POST(request: Request) {
  const input = await readIntegrationLead(request, pageLeadSchema);
  if (input instanceof Response) return input;

  const leadId = input.requestId;
  try {
    await directus("/items/website_estimate_requests?fields=id", {
      method: "POST",
      body: JSON.stringify({ id: leadId, form_variant: input.formVariant, payload: input }),
    });
  } catch {
    // A concurrent insert or a lost response can both leave a committed lead.
    const existing = await directus<Array<{ form_variant: string }>>(
      `/items/website_estimate_requests?fields=form_variant&limit=1&filter[id][_eq]=${leadId}`,
    ).catch(() => null);
    const stored = existing?.data[0];
    if (!stored) {
      return Response.json({ error: "Retry with the same request ID" }, { status: 503 });
    }
    if (stored.form_variant !== input.formVariant) {
      return Response.json({ error: "Request ID already in use" }, { status: 409 });
    }
    return Response.json({ leadId });
  }

  revalidatePath("/leads");
  return Response.json({ leadId }, { status: 201 });
}
