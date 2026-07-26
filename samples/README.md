# MLX-VLM Benchmark Sample Pack

This fixed standard pack is embedded in every MLX-VLM Benchmark App Bundle. It
contains fictional, synthetic material for evaluating practical IAA game-company
knowledge-distillation workloads.

The default **Standard Suite · 10** benchmark runs every file in this pack:
all five images followed by all five spreadsheets. Selecting a file in the App
changes its preview only. Testing one file requires explicitly switching to
**Single Sample**.

## Images

1. `01-block-puzzle-gameplay.png`
2. `02-color-sort-gameplay.png`
3. `03-ua-team-chat.png`
4. `04-creative-performance-dashboard.png`
5. `05-qa-release-chat.png`

## Spreadsheets

1. `01-block-puzzle-ua-30d.xlsx`
2. `02-color-sort-ua-30d.xlsx`
3. `03-word-puzzle-ua-30d.xlsx`
4. `04-merge-game-ua-30d.xlsx`
5. `05-number-puzzle-ua-30d.xlsx`

`spreadsheet-previews/` contains one deterministic dashboard PNG for each XLSX.
The App shows the original workbook as the source artifact and sends the matching
PNG to MLX-VLM as its visible input.

Each workbook covers 2026-06-27 through 2026-07-26 and contains a dashboard,
formula-driven KPI cells, a trend chart, and 30 days of campaign data. Monetary
values are synthetic USD amounts. No real company, employee, campaign, or user
data is included.
