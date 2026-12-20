import { z } from "zod";
import { listIntegrationBundles } from "@/lib/bundle-estimates";
import { requireIntegrationAccess } from "@/lib/integration-auth";

export async function GET(request: Request) {
  const denied = requireIntegrationAccess(request);
  if (denied) return denied;
  const page = z.coerce
    .number()
    .int()
    .min(1)
    .max(100000)
    .safeParse(new URL(request.url).searchParams.get("page") ?? 1);
  if (!page.success) return Response.json({ error: "Invalid page" }, { status: 400 });
  try {
    return Response.json(await listIntegrationBundles(page.data));
  } catch {
    return Response.json({ error: "Bundle list unavailable" }, { status: 503 });
  }
}
