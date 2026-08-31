import { collectionCount } from "@/lib/directus";

export async function GET() {
  try {
    await collectionCount("categories");
    return Response.json({ status: "ok" });
  } catch {
    return Response.json({ status: "unavailable" }, { status: 503 });
  }
}
