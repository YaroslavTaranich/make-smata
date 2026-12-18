import { z } from "zod";
import { loadIntegrationBundle } from "@/lib/bundle-estimates";
import { requireIntegrationAccess } from "@/lib/integration-auth";

export async function GET(request: Request, { params }: { params: Promise<{ id: string }> }) {
  const denied = requireIntegrationAccess(request);
  if (denied) return denied;
  const id = z.uuid().safeParse((await params).id);
  if (!id.success) return Response.json({ error: "Invalid bundle ID" }, { status: 400 });
  try {
    const bundle = await loadIntegrationBundle(id.data);
    if (!bundle) return Response.json({ error: "Bundle not found" }, { status: 404 });
    return Response.json(bundle);
  } catch {
    return Response.json({ error: "Bundle unavailable" }, { status: 503 });
  }
}
