import "server-only";

import ExcelJS from "exceljs";

import type { ExportEstimate, ExportEstimateItem } from "@/lib/estimate-export";
import type { EstimateSection } from "@/lib/estimate-sections";

const thinBorder: Partial<ExcelJS.Borders> = {
  top: { style: "thin", color: { argb: "FFCBD5E1" } },
  left: { style: "thin", color: { argb: "FFCBD5E1" } },
  bottom: { style: "thin", color: { argb: "FFCBD5E1" } },
  right: { style: "thin", color: { argb: "FFCBD5E1" } },
};

function multiplier(item: ExportEstimateItem) {
  return Number(item.duration_multiplier);
}

export async function createEstimateWorkbook(
  estimate: ExportEstimate,
  sections: EstimateSection<ExportEstimateItem>[],
) {
  const workbook = new ExcelJS.Workbook();
  workbook.creator = "Make Smeta";
  workbook.created = new Date();
  const sheet = workbook.addWorksheet("Смета", {
    pageSetup: {
      paperSize: 9,
      orientation: "portrait",
      fitToPage: true,
      fitToWidth: 1,
      fitToHeight: 0,
    },
  });
  sheet.views = [{ state: "frozen", ySplit: 9, showGridLines: false }];
  sheet.columns = [
    { key: "name", width: 64 },
    { key: "quantity", width: 11 },
    { key: "rate", width: 14 },
    { key: "multiplier", width: 14 },
    { key: "total", width: 17 },
  ];

  sheet.mergeCells("A1:E1");
  const title = sheet.getCell("A1");
  title.value = `Смета ${estimate.public_id}`;
  title.font = { name: "Arial", size: 20, bold: true, color: { argb: "FF172033" } };
  title.alignment = { horizontal: "center", vertical: "middle" };
  sheet.getRow(1).height = 34;

  const metadata: Array<[string, string | number]> = [
    ["Заказчик", estimate.customer_name || "—"],
    ["Мероприятие", estimate.event_type || "—"],
    [
      "Дата",
      estimate.event_date
        ? new Intl.DateTimeFormat("ru-RU").format(new Date(`${estimate.event_date}T00:00:00`))
        : "—",
    ],
    ["Дней аренды", estimate.duration_days],
  ];
  metadata.forEach(([label, value], index) => {
    const row = sheet.getRow(index + 3);
    row.getCell(1).value = label;
    row.getCell(1).font = { name: "Arial", bold: true, color: { argb: "FF64748B" } };
    sheet.mergeCells(index + 3, 2, index + 3, 5);
    row.getCell(2).value = value;
    row.getCell(2).font = { name: "Arial", color: { argb: "FF172033" } };
  });

  const headerRow = sheet.getRow(9);
  headerRow.values = ["Наименование", "Кол-во", "Аренда, ₽", "Коэфф. / смены", "Сумма, ₽"];
  headerRow.height = 26;
  headerRow.eachCell((cell, columnNumber) => {
    cell.font = { name: "Arial", bold: true, color: { argb: "FFFFFFFF" } };
    cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF172033" } };
    cell.alignment = { vertical: "middle", horizontal: columnNumber === 1 ? "left" : "center" };
  });

  let rowNumber = 10;
  const lineRows: number[] = [];
  sections.forEach((section) => {
    sheet.mergeCells(rowNumber, 1, rowNumber, 5);
    const sectionCell = sheet.getCell(rowNumber, 1);
    sectionCell.value = section.name;
    sectionCell.font = { name: "Arial", bold: true, color: { argb: "FF334155" } };
    sectionCell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFE8EDF3" } };
    sectionCell.alignment = { horizontal: "center", vertical: "middle" };
    sheet.getRow(rowNumber).height = 22;
    rowNumber += 1;

    section.items.forEach((item) => {
      const row = sheet.getRow(rowNumber);
      row.getCell(1).value = item.item_name_snapshot;
      row.getCell(2).value = Number(item.quantity);
      row.getCell(3).value = Number(item.unit_price_rub);
      row.getCell(4).value = multiplier(item);
      row.getCell(5).value = {
        formula: `ROUND(B${rowNumber}*C${rowNumber}*D${rowNumber},0)`,
        result: Number(item.line_total_rub),
      };
      row.eachCell((cell, columnNumber) => {
        cell.font = { name: "Arial", size: 10 };
        cell.border = thinBorder;
        cell.alignment = {
          vertical: "top",
          horizontal: columnNumber === 1 ? "left" : "right",
          wrapText: columnNumber === 1,
        };
      });
      row.getCell(2).numFmt = "#,##0";
      row.getCell(3).numFmt = "#,##0";
      row.getCell(4).numFmt = "0.0#";
      row.getCell(5).numFmt = "#,##0";
      row.height = Math.max(20, Math.ceil(item.item_name_snapshot.length / 65) * 15);
      lineRows.push(rowNumber);
      rowNumber += 1;
    });
  });

  rowNumber += 1;
  const subtotalRow = rowNumber;
  sheet.getCell(subtotalRow, 4).value = "Подытог";
  sheet.getCell(subtotalRow, 5).value = {
    formula: lineRows.length ? lineRows.map((row) => `E${row}`).join("+") : "0",
    result: Number(estimate.subtotal_rub),
  };
  sheet.getCell(subtotalRow + 1, 4).value = "Скидка";
  sheet.getCell(subtotalRow + 1, 5).value = Number(estimate.discount_rub);
  sheet.getCell(subtotalRow + 2, 4).value = "К оплате";
  sheet.getCell(subtotalRow + 2, 5).value = {
    formula: `MAX(0,E${subtotalRow}-E${subtotalRow + 1})`,
    result: Number(estimate.total_rub),
  };
  for (let row = subtotalRow; row <= subtotalRow + 2; row += 1) {
    sheet.getCell(row, 4).font = { name: "Arial", bold: true };
    sheet.getCell(row, 5).font = { name: "Arial", bold: true };
    sheet.getCell(row, 5).numFmt = '#,##0 "₽"';
    sheet.getCell(row, 5).alignment = { horizontal: "right" };
  }
  sheet.getRow(subtotalRow + 2).height = 28;
  sheet.getCell(subtotalRow + 2, 4).border = {
    top: { style: "medium", color: { argb: "FF172033" } },
  };
  sheet.getCell(subtotalRow + 2, 5).border = {
    top: { style: "medium", color: { argb: "FF172033" } },
  };

  sheet.pageSetup.printArea = `A1:E${subtotalRow + 2}`;
  sheet.pageSetup.margins = {
    left: 0.35,
    right: 0.35,
    top: 0.5,
    bottom: 0.5,
    header: 0.2,
    footer: 0.2,
  };
  sheet.headerFooter.oddFooter = "&LMake Smeta&CСтраница &P из &N&R&D";
  return Buffer.from(await workbook.xlsx.writeBuffer());
}
