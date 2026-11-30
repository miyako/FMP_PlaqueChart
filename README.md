# プラークチャート (Plaque Chart) — 4D port

A 4D port of the Claris FileMaker sample
[「プラークチャート」](https://content.claris.com/jpapps/0129)
(provider 株式会社DBPowers): a dental plaque chart whose interactive HTML
page runs in a web area and saves exam results back into the database
through 4D's JavaScript bridge.

Requires **4D 21.2 LTS** or later (developed and tested on macOS with
21.2 build 100711).

## Running

Open `Project/FMP_PlaqueChart.4DProject` in 4D and run it. On first launch
`Start` seeds the demo data (3 staff, 4 exam results, the chart templates)
and opens the Home hub:

- **検査結果** — list of saved charts; double-click a row to open the
  read-only chart viewer.
- **スタッフ** — staff list / editor.
- **プラークチャート作成** — enter a patient number, pick a staff member
  and open the interactive chart. Clicking tooth surfaces toggles
  red/missing; 保存 saves an `ExamResult` record through the web area.

The UI is localised (Japanese default, `en.lproj` included); the chart
pages themselves are the original FileMaker templates and stay in
Japanese.

## How the chart page works

The original FileMaker solution stores two complete HTML documents in a
table (`MainHTML`, `showOnlyHTML`) and shows them in web viewers. The port
keeps that design:

- `BuildChartPage` substitutes the placeholders, injects a
  `FileMaker.PerformScript` shim (the page's 保存 button calls it; in
  FileMaker the web viewer provides it natively) and writes a temporary
  HTML file that the form's web area loads with a `file://` URL.
- The shim forwards the save call to the project method `wv_save` via
  `$4d` (embedded engine + *Access 4D methods*), which finds-or-creates
  the `ExamResult` entity.

See `docs/schema-mapping.md` for the FileMaker → 4D table mapping and
`docs/findings.md` for the gotchas hit during the port (web area URLs,
`$4d` bridging, form events, list box rendering).

## Tests

Headless (tool4d):

```bash
tool4d --project Project/FMP_PlaqueChart.4DProject \
       --startup-method Test_Headless --create-data
```

writes `output/test_headless.json` — template byte-equality against the
FileMaker dump, page generation for both modes, seed-vs-dump record match
and a `wv_save` round-trip. `GenerateSampleData` is idempotent and can be
run on its own to (re)seed.

## Repository layout

```
Project/Sources/          4D project sources (methods, forms, catalog)
Resources/                chart template fallbacks, seed data, XLIFF
docs/ref/                 screenshots of the original FileMaker sample
docs/                     schema mapping and port findings
output/                   test results and captures (gitignored)
```
