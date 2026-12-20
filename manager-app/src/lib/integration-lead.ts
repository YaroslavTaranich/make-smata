import type { z } from "zod";
import { requireIntegrationAccess } from "./integration-auth";

export async function readIntegrationLead<T>(request: Request, schema: z.ZodType<T>) {
  const denied = requireIntegrationAccess(request);
  if (denied) return denied;

  const reader = request.body?.getReader();
  if (!reader) return Response.json({ error: "Expected JSON body" }, { status: 400 });
  const chunks: Uint8Array[] = [];
  let size = 0;
  let body: unknown;
  try {
    for (;;) {
      const { value, done } = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > 512 * 1024) {
        await reader.cancel();
        return Response.json({ error: "Request too large" }, { status: 413 });
      }
      chunks.push(value);
    }
    body = JSON.parse(Buffer.concat(chunks).toString("utf8"));
  } catch {
    return Response.json({ error: "Invalid JSON" }, { status: 400 });
  }

  const input = schema.safeParse(body);
  if (!input.success) {
    return Response.json(
      {
        error: "Invalid lead",
        fields: input.error.issues.map((issue) => issue.path.join(".")),
      },
      { status: 400 },
    );
  }
  return input.data;
}
