import { loadEstimateExportData } from "@/lib/estimate-export";
import { createEstimatePdf } from "@/lib/estimate-export-pdf";
import { createEstimateWorkbook } from "@/lib/estimate-export-xlsx";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

function safeName(value: string) {
  return value.replace(/[^a-zA-Z0-9_-]+/g, "-");
}

export async function GET(
  _: Request,
  context: { params: Promise<{ id: string; format: string }> },
) {
  const { id, format } = await context.params;
  if (!/^[0-9a-f-]{36}$/i.test(id) || !["pdf", "xlsx", "loading-pdf"].includes(format))
    return new Response("Неизвестный формат", { status: 400 });
  try {
    const data = await loadEstimateExportData(id);
    const loading = format === "loading-pdf";
    const outputFormat = format === "xlsx" ? "xlsx" : "pdf";
    const baseName = `${loading ? "loading" : "estimate"}-${safeName(data.estimate.public_id)}`;
    const body =
      outputFormat === "xlsx"
        ? await createEstimateWorkbook(data.estimate, data.sections)
        : await createEstimatePdf(data.estimate, data.sections, loading);
    const filename = `${baseName}.${outputFormat}`;
    return new Response(new Uint8Array(body), {
      headers: {
        "content-type":
          outputFormat === "pdf"
            ? "application/pdf"
            : "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        "content-disposition": `attachment; filename="${filename}"`,
        "cache-control": "no-store",
      },
    });
  } catch (error) {
    console.error(error);
    return new Response("Не удалось сформировать файл", { status: 500 });
  }
}
