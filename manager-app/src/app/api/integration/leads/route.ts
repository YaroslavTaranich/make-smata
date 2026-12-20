import { revalidatePath } from "next/cache";
import { receiveWebsiteLead, websiteLeadSchema } from "@/lib/bundle-estimates";
import { readIntegrationLead } from "@/lib/integration-lead";

export async function POST(request: Request) {
  const input = await readIntegrationLead(request, websiteLeadSchema);
  if (input instanceof Response) return input;

  try {
    const estimate = await receiveWebsiteLead(input);
    revalidatePath("/estimates");
    revalidatePath("/");
    return Response.json({
      estimateId: estimate.id,
      publicId: estimate.public_id,
      estimatePath: `/estimates/${estimate.id}`,
    });
  } catch {
    return Response.json(
      { error: "Estimate unavailable, retry with the same request ID" },
      { status: 503 },
    );
  }
}
