import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { SpreadsheetFile, Workbook } from "@oai/artifact-tool";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const projectDir = path.resolve(scriptDir, "..", "..");
const outputDir = path.join(
  projectDir,
  "outputs",
  "019f9d9b-d616-7c60-9811-d2c5be3a1229",
  "spreadsheets",
);
const sampleDir = path.join(projectDir, "samples", "spreadsheets");
const previewDir = path.join(
  projectDir,
  "outputs",
  "019f9d9b-d616-7c60-9811-d2c5be3a1229",
  "spreadsheet-previews",
);

await fs.mkdir(outputDir, { recursive: true });
await fs.mkdir(sampleDir, { recursive: true });
await fs.mkdir(previewDir, { recursive: true });

const products = [
  {
    slug: "01-block-puzzle-ua-30d",
    name: "Block Quest",
    accent: "#38BDF8",
    baseSpend: 4200,
    cpm: 6.2,
    ctr: 0.023,
    cvr: 0.37,
    d1: 0.31,
    d7: 0.91,
  },
  {
    slug: "02-color-sort-ua-30d",
    name: "Color Flow",
    accent: "#A78BFA",
    baseSpend: 3600,
    cpm: 5.7,
    ctr: 0.026,
    cvr: 0.34,
    d1: 0.28,
    d7: 0.84,
  },
  {
    slug: "03-word-puzzle-ua-30d",
    name: "Word Trails",
    accent: "#34D399",
    baseSpend: 5100,
    cpm: 7.1,
    ctr: 0.021,
    cvr: 0.32,
    d1: 0.35,
    d7: 1.02,
  },
  {
    slug: "04-merge-game-ua-30d",
    name: "Merge Harbor",
    accent: "#FB923C",
    baseSpend: 6800,
    cpm: 8.0,
    ctr: 0.028,
    cvr: 0.30,
    d1: 0.38,
    d7: 1.08,
  },
  {
    slug: "05-number-puzzle-ua-30d",
    name: "Number Garden",
    accent: "#F472B6",
    baseSpend: 2900,
    cpm: 5.4,
    ctr: 0.019,
    cvr: 0.41,
    d1: 0.25,
    d7: 0.78,
  },
];

const channels = ["Meta Ads", "TikTok Ads", "Google Ads", "Unity Ads"];
const campaigns = ["Broad Value", "Puzzle Hooks", "Playable Test", "Retargeting"];
const startDate = new Date(Date.UTC(2026, 5, 27));

function rounded(value, digits = 0) {
  const scale = 10 ** digits;
  return Math.round(value * scale) / scale;
}

function makeRows(product, productIndex) {
  const rows = [];
  for (let day = 0; day < 30; day += 1) {
    const date = new Date(startDate.getTime() + day * 86_400_000);
    const wave = Math.sin((day + productIndex) / 3.2);
    const weekday = day % 7;
    const spend = rounded(
      product.baseSpend * (0.88 + day * 0.006 + wave * 0.075 + (weekday >= 5 ? 0.045 : 0)),
      2,
    );
    const cpm = product.cpm * (0.95 + Math.cos(day / 4.5) * 0.06);
    const impressions = Math.round((spend / cpm) * 1000);
    const ctr = product.ctr * (0.96 + Math.sin(day / 5.1) * 0.07);
    const clicks = Math.round(impressions * ctr);
    const cvr = product.cvr * (0.97 + Math.cos(day / 6.3) * 0.06);
    const installs = Math.max(1, Math.round(clicks * cvr));
    const d1Revenue = rounded(spend * product.d1 * (0.96 + Math.sin(day / 4.8) * 0.08), 2);
    const d7Revenue = rounded(spend * product.d7 * (0.97 + day * 0.0025 + Math.cos(day / 5.4) * 0.06), 2);
    rows.push([
      date,
      channels[(day + productIndex) % channels.length],
      campaigns[(Math.floor(day / 3) + productIndex) % campaigns.length],
      spend,
      impressions,
      clicks,
      installs,
      d1Revenue,
      d7Revenue,
      null,
      null,
      null,
      null,
      null,
    ]);
  }
  return rows;
}

function styleDashboard(sheet, product) {
  sheet.showGridLines = false;
  sheet.getRange("A1:H1").merge();
  sheet.getRange("A1").values = [[`${product.name} · 30-Day User Acquisition`]];
  sheet.getRange("A1:H1").format = {
    fill: "#0F172A",
    font: { bold: true, color: "#FFFFFF", size: 22 },
    verticalAlignment: "center",
  };
  sheet.getRange("A1:H1").format.rowHeight = 38;

  sheet.getRange("A2:H2").merge();
  sheet.getRange("A2").values = [[
    "Synthetic benchmark sample · 2026-06-27 to 2026-07-26 · USD · not production data",
  ]];
  sheet.getRange("A2:H2").format = {
    fill: "#1E293B",
    font: { color: "#CBD5E1", italic: true, size: 10 },
    verticalAlignment: "center",
  };
  sheet.getRange("A2:H2").format.rowHeight = 24;

  const cards = [
    ["A4:B4", "A5:B6", "TOTAL SPEND", "=SUM('UA 30D Data'!D2:D31)", "$#,##0"],
    ["C4:D4", "C5:D6", "INSTALLS", "=SUM('UA 30D Data'!G2:G31)", "#,##0"],
    ["E4:F4", "E5:F6", "BLENDED CPI", "=SUM('UA 30D Data'!D2:D31)/SUM('UA 30D Data'!G2:G31)", "$0.00"],
    ["G4:H4", "G5:H6", "D7 ROAS", "=SUM('UA 30D Data'!I2:I31)/SUM('UA 30D Data'!D2:D31)", "0.0%"],
    ["A8:B8", "A9:B10", "IMPRESSIONS", "=SUM('UA 30D Data'!E2:E31)", "#,##0"],
    ["C8:D8", "C9:D10", "CLICKS", "=SUM('UA 30D Data'!F2:F31)", "#,##0"],
    ["E8:F8", "E9:F10", "CTR", "=SUM('UA 30D Data'!F2:F31)/SUM('UA 30D Data'!E2:E31)", "0.00%"],
    ["G8:H8", "G9:H10", "D1 ROAS", "=SUM('UA 30D Data'!H2:H31)/SUM('UA 30D Data'!D2:D31)", "0.0%"],
  ];

  for (const [labelRange, valueRange, label, formula, numberFormat] of cards) {
    sheet.getRange(labelRange).merge();
    sheet.getRange(valueRange).merge();
    const labelCell = labelRange.split(":")[0];
    const valueCell = valueRange.split(":")[0];
    sheet.getRange(labelCell).values = [[label]];
    sheet.getRange(valueCell).formulas = [[formula]];
    sheet.getRange(labelRange).format = {
      fill: "#E2E8F0",
      font: { bold: true, color: "#475569", size: 9 },
      verticalAlignment: "center",
    };
    sheet.getRange(valueRange).format = {
      fill: "#F8FAFC",
      font: { bold: true, color: "#0F172A", size: 20 },
      verticalAlignment: "center",
      numberFormat,
      borders: { preset: "outside", style: "thin", color: "#CBD5E1" },
    };
  }

  sheet.getRange("A12:H12").merge();
  sheet.getRange("A12").values = [["DAILY SPEND AND INSTALLS TREND"]];
  sheet.getRange("A12:H12").format = {
    fill: product.accent,
    font: { bold: true, color: "#FFFFFF", size: 10 },
    verticalAlignment: "center",
  };

  sheet.getRange("A14:C14").values = [["Date", "Spend (USD)", "Installs"]];
  const labels = [];
  const formulas = [];
  for (let index = 0; index < 30; index += 1) {
    const date = new Date(startDate.getTime() + index * 86_400_000);
    labels.push([date.toLocaleDateString("en-US", { month: "short", day: "numeric", timeZone: "UTC" })]);
    const sourceRow = index + 2;
    formulas.push([
      `='UA 30D Data'!D${sourceRow}`,
      `='UA 30D Data'!G${sourceRow}`,
    ]);
  }
  sheet.getRange("A15:A44").values = labels;
  sheet.getRange("B15:C44").formulas = formulas;
  sheet.getRange("A14:C44").format.borders = {
    preset: "inside",
    style: "thin",
    color: "#E2E8F0",
  };
  sheet.getRange("A14:C14").format = {
    fill: "#334155",
    font: { bold: true, color: "#FFFFFF" },
  };
  sheet.getRange("B15:B44").format.numberFormat = "$#,##0";
  sheet.getRange("C15:C44").format.numberFormat = "#,##0";

  const chart = sheet.charts.add("line", sheet.getRange("A14:C44"));
  chart.title = `${product.name}: Daily Spend and Installs`;
  chart.titleTextStyle.fontSize = 13;
  chart.hasLegend = true;
  chart.xAxis = { axisType: "textAxis", textStyle: { fontSize: 8 } };
  chart.yAxis = { numberFormatCode: "#,##0" };
  chart.setPosition("E14", "M31");

  sheet.getRange("A47:H48").merge();
  sheet.getRange("A47").values = [[
    "Definitions: CPI = spend ÷ installs; CTR = clicks ÷ impressions; IPM = installs per 1,000 impressions; ROAS = attributed revenue ÷ spend.",
  ]];
  sheet.getRange("A47:H48").format = {
    fill: "#F1F5F9",
    font: { color: "#475569", size: 10 },
    wrapText: true,
    verticalAlignment: "center",
    borders: { preset: "outside", style: "thin", color: "#CBD5E1" },
  };

  sheet.getRange("A:H").format.columnWidth = 16;
  sheet.getRange("A:A").format.columnWidth = 13;
  sheet.freezePanes.freezeRows(2);
}

function styleSourceData(sheet, product, rows) {
  sheet.showGridLines = false;
  const headers = [
    "Date",
    "Channel",
    "Campaign",
    "Spend (USD)",
    "Impressions",
    "Clicks",
    "Installs",
    "D1 Revenue (USD)",
    "D7 Revenue (USD)",
    "CPI (USD)",
    "CTR",
    "IPM",
    "D1 ROAS",
    "D7 ROAS",
  ];
  sheet.getRange("A1:N1").values = [headers];
  sheet.getRange("A2:N31").values = rows;
  sheet.getRange("J2").formulas = [["=D2/G2"]];
  sheet.getRange("J2:J31").fillDown();
  sheet.getRange("K2").formulas = [["=F2/E2"]];
  sheet.getRange("K2:K31").fillDown();
  sheet.getRange("L2").formulas = [["=G2/E2*1000"]];
  sheet.getRange("L2:L31").fillDown();
  sheet.getRange("M2").formulas = [["=H2/D2"]];
  sheet.getRange("M2:M31").fillDown();
  sheet.getRange("N2").formulas = [["=I2/D2"]];
  sheet.getRange("N2:N31").fillDown();

  sheet.getRange("A1:N1").format = {
    fill: "#0F172A",
    font: { bold: true, color: "#FFFFFF", size: 9 },
    wrapText: true,
    verticalAlignment: "center",
  };
  sheet.getRange("A1:N1").format.rowHeight = 32;
  sheet.getRange("A2:N31").format.font = { name: "Aptos", size: 9, color: "#1E293B" };
  sheet.getRange("A2:N31").format.borders = {
    insideHorizontal: { style: "thin", color: "#E2E8F0" },
  };
  sheet.getRange("A2:A31").format.numberFormat = "yyyy-mm-dd";
  sheet.getRange("D2:D31").format.numberFormat = "$#,##0.00";
  sheet.getRange("E2:G31").format.numberFormat = "#,##0";
  sheet.getRange("H2:J31").format.numberFormat = "$#,##0.00";
  sheet.getRange("K2:K31").format.numberFormat = "0.00%";
  sheet.getRange("L2:L31").format.numberFormat = "0.0";
  sheet.getRange("M2:N31").format.numberFormat = "0.0%";

  sheet.getRange("A:A").format.columnWidth = 12;
  sheet.getRange("B:B").format.columnWidth = 15;
  sheet.getRange("C:C").format.columnWidth = 17;
  sheet.getRange("D:D").format.columnWidth = 14;
  sheet.getRange("E:I").format.columnWidth = 14;
  sheet.getRange("J:N").format.columnWidth = 12;
  sheet.freezePanes.freezeRows(1);
  const table = sheet.tables.add(
    "A1:N31",
    true,
    `UA_${product.slug.replaceAll("-", "_")}Table`,
  );
  table.style = "TableStyleMedium2";
}

const verification = [];

for (let productIndex = 0; productIndex < products.length; productIndex += 1) {
  const product = products[productIndex];
  const workbook = Workbook.create();
  const dashboard = workbook.worksheets.add("Dashboard");
  const source = workbook.worksheets.add("UA 30D Data");
  const rows = makeRows(product, productIndex);

  styleSourceData(source, product, rows);
  styleDashboard(dashboard, product);

  const dashboardCheck = await workbook.inspect({
    kind: "table",
    range: "Dashboard!A1:H12",
    include: "values,formulas",
    tableMaxRows: 12,
    tableMaxCols: 8,
    maxChars: 6000,
  });
  const sourceCheck = await workbook.inspect({
    kind: "table",
    range: "UA 30D Data!A1:N8",
    include: "values,formulas",
    tableMaxRows: 8,
    tableMaxCols: 14,
    maxChars: 6000,
  });
  const errors = await workbook.inspect({
    kind: "match",
    searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
    options: { useRegex: true, maxResults: 100 },
    summary: "final formula error scan",
    maxChars: 3000,
  });

  const dashboardPreview = await workbook.render({
    sheetName: "Dashboard",
    range: "A1:M48",
    scale: 1,
    format: "png",
  });
  const sourcePreview = await workbook.render({
    sheetName: "UA 30D Data",
    range: "A1:N31",
    scale: 1,
    format: "png",
  });
  await fs.writeFile(
    path.join(previewDir, `${product.slug}-dashboard.png`),
    new Uint8Array(await dashboardPreview.arrayBuffer()),
  );
  await fs.writeFile(
    path.join(previewDir, `${product.slug}-data.png`),
    new Uint8Array(await sourcePreview.arrayBuffer()),
  );

  const xlsx = await SpreadsheetFile.exportXlsx(workbook);
  const outputPath = path.join(outputDir, `${product.slug}.xlsx`);
  const samplePath = path.join(sampleDir, `${product.slug}.xlsx`);
  await xlsx.save(outputPath);
  await fs.copyFile(outputPath, samplePath);

  verification.push({
    product: product.name,
    outputPath,
    samplePath,
    dashboard: dashboardCheck.ndjson,
    source: sourceCheck.ndjson,
    formulaErrors: errors.ndjson,
  });
}

console.log(JSON.stringify(verification, null, 2));
