import "server-only";
import { createHash, timingSafeEqual } from "node:crypto";

export function requireIntegrationAccess(request: Request) {
  const token = process.env.FOURSTAGE_INTEGRATION_TOKEN;
  if (!token) return Response.json({ error: "Integration unavailable" }, { status: 503 });

  const hash = (value: string) => createHash("sha256").update(value).digest();
  const supplied = request.headers.get("authorization") ?? "";
  if (!timingSafeEqual(hash(supplied), hash(`Bearer ${token}`))) {
    return Response.json({ error: "Unauthorized" }, { status: 401 });
  }
}
