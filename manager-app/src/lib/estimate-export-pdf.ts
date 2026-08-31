import "server-only";

import path from "node:path";
import PDFDocument from "pdfkit";

import type { ExportEstimate, ExportEstimateItem } from "@/lib/estimate-export";
import { formatMultiplier, formatNumber } from "@/lib/estimate-export";
import type { EstimateSection } from "@/lib/estimate-sections";

const regularFont = path.join(
  process.cwd(),
  "node_modules",
  "dejavu-fonts-ttf",
  "ttf",
  "DejaVuSans.ttf",
);
const boldFont = path.join(
  process.cwd(),
  "node_modules",
  "dejavu-fonts-ttf",
  "ttf",
  "DejaVuSans-Bold.ttf",
);

type Column = { label: string; width: number; align?: "left" | "right" | "center" };

export function createEstimatePdf(
  estimate: ExportEstimate,
  sections: EstimateSection<ExportEstimateItem>[],
  loading: boolean,
) {
  return new Promise<Buffer>((resolve, reject) => {
    const doc = new PDFDocument({
      size: "A4",
      margin: 34,
      info: {
        Title: loading
          ? `Погрузочная таблица ${estimate.public_id}`
          : `Смета ${estimate.public_id}`,
        Author: "Make Smeta",
      },
    });
    const chunks: Buffer[] = [];
    doc.on("data", (chunk) => chunks.push(Buffer.from(chunk)));
    doc.on("error", reject);
    doc.on("end", () => resolve(Buffer.concat(chunks)));
    doc.registerFont("Regular", regularFont);
    doc.registerFont("Bold", boldFont);

    const pageWidth = doc.page.width - doc.page.margins.left - doc.page.margins.right;
    const columns: Column[] = loading
      ? [
          { label: "Наименование", width: pageWidth - 94 },
          { label: "Количество", width: 94, align: "right" },
        ]
      : [
          { label: "Наименование", width: pageWidth - 294 },
          { label: "Кол-во", width: 45, align: "right" },
          { label: "Ед.", width: 38 },
          { label: "Ставка", width: 70, align: "right" },
          { label: "Коэфф.", width: 61, align: "right" },
          { label: "Сумма", width: 80, align: "right" },
        ];

    const drawTitle = () => {
      doc
        .font("Bold")
        .fontSize(19)
        .fillColor("#172033")
        .text(
          loading ? `Погрузочная таблица ${estimate.public_id}` : `Смета ${estimate.public_id}`,
        );
      doc.font("Regular").fontSize(9).fillColor("#64748b").text("Make Smeta", { continued: false });
      doc.moveDown(0.8);
      const meta = [
        ["Заказчик", estimate.customer_name || "—"],
        ["Мероприятие", estimate.event_type || "—"],
        [
          "Дата",
          estimate.event_date
            ? new Intl.DateTimeFormat("ru-RU").format(new Date(`${estimate.event_date}T00:00:00`))
            : "—",
        ],
        ...(loading ? [] : [["Дней аренды", String(estimate.duration_days)]]),
      ];
      meta.forEach(([label, value]) => {
        const y = doc.y;
        doc
          .font("Regular")
          .fontSize(9)
          .fillColor("#64748b")
          .text(label, doc.page.margins.left, y, { width: 105 });
        doc
          .fillColor("#172033")
          .text(value, doc.page.margins.left + 110, y, { width: pageWidth - 110 });
      });
      doc.moveDown(0.7);
    };

    const drawHeader = () => {
      const y = doc.y;
      doc.rect(doc.page.margins.left, y, pageWidth, 25).fill("#172033");
      let x = doc.page.margins.left;
      columns.forEach((column) => {
        doc
          .font("Bold")
          .fontSize(7.5)
          .fillColor("#ffffff")
          .text(column.label, x + 5, y + 8, {
            width: column.width - 10,
            align: column.align || "left",
            lineBreak: false,
          });
        x += column.width;
      });
      doc.y = y + 25;
    };

    const ensureSpace = (height: number) => {
      if (doc.y + height <= doc.page.height - doc.page.margins.bottom - 16) return;
      doc.addPage();
      drawHeader();
    };

    drawTitle();
    drawHeader();
    sections.forEach((section) => {
      ensureSpace(24);
      const sectionY = doc.y;
      doc.rect(doc.page.margins.left, sectionY, pageWidth, 22).fill("#e8edf3");
      doc
        .font("Bold")
        .fontSize(8)
        .fillColor("#334155")
        .text(section.name.toUpperCase(), doc.page.margins.left + 6, sectionY + 6, {
          width: pageWidth - 12,
        });
      doc.y = sectionY + 22;

      section.items.forEach((item) => {
        doc.font("Regular").fontSize(loading ? 9.5 : 8.2);
        const nameHeight = doc.heightOfString(item.item_name_snapshot, {
          width: columns[0].width - 10,
        });
        const rowHeight = Math.max(loading ? 28 : 24, nameHeight + 11);
        ensureSpace(rowHeight);
        const y = doc.y;
        doc
          .moveTo(doc.page.margins.left, y + rowHeight)
          .lineTo(doc.page.margins.left + pageWidth, y + rowHeight)
          .strokeColor("#dbe2ea")
          .lineWidth(0.5)
          .stroke();
        const values = loading
          ? [item.item_name_snapshot, `${formatNumber(item.quantity)} ${item.unit_snapshot}`]
          : [
              item.item_name_snapshot,
              formatNumber(item.quantity),
              item.unit_snapshot,
              formatNumber(item.unit_price_rub),
              formatMultiplier(item),
              formatNumber(item.line_total_rub),
            ];
        let x = doc.page.margins.left;
        values.forEach((value, index) => {
          const column = columns[index];
          doc
            .font(index === values.length - 1 && !loading ? "Bold" : "Regular")
            .fontSize(loading ? 9.5 : 8.2)
            .fillColor("#172033")
            .text(String(value), x + 5, y + 7, {
              width: column.width - 10,
              align: column.align || "left",
              height: rowHeight - 8,
              ellipsis: true,
            });
          x += column.width;
        });
        doc.y = y + rowHeight;
      });
    });

    if (!loading) {
      ensureSpace(76);
      const labelX = doc.page.margins.left + pageWidth - 235;
      const valueX = doc.page.margins.left + pageWidth - 95;
      [
        ["Подытог", estimate.subtotal_rub],
        ["Скидка", estimate.discount_rub],
      ].forEach(([label, value]) => {
        doc
          .font("Regular")
          .fontSize(9)
          .fillColor("#64748b")
          .text(label, labelX, doc.y, { width: 130 });
        doc
          .fillColor("#172033")
          .text(`${label === "Скидка" ? "− " : ""}${formatNumber(value)} ₽`, valueX, doc.y - 11, {
            width: 95,
            align: "right",
          });
      });
      doc
        .moveTo(labelX, doc.y + 3)
        .lineTo(doc.page.margins.left + pageWidth, doc.y + 3)
        .strokeColor("#172033")
        .lineWidth(1)
        .stroke();
      doc
        .moveDown(0.55)
        .font("Bold")
        .fontSize(12)
        .fillColor("#172033")
        .text("К оплате", labelX, doc.y, { width: 130 });
      doc.text(`${formatNumber(estimate.total_rub)} ₽`, valueX, doc.y - 15, {
        width: 95,
        align: "right",
      });
    }

    doc.end();
  });
}
