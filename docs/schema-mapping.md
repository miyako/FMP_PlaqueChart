# Schema mapping: FileMaker → 4D

The source solution 「プラークチャート」 (Claris sample 0129, 株式会社DBPowers)
has three FileMaker tables. This note records how each became a 4D
dataclass, which FileMaker idioms were dropped, and where the original
artefacts (the HTML templates stored in a table field) went.

## Tables

| FileMaker table | 4D dataclass | Notes |
|---|---|---|
| `tbl_スタッフ` | `Staff` | 1 record column. `名前` → `name`. FileMaker's bookkeeping columns (`主キー`, `作成情報タイムスタンプ`, …) are replaced by 4D's own primary key and the unused audit columns are not ported. |
| `tbl_検査結果` | `ExamResult` | One row per saved chart. Mapping below. |
| `tbl_チャート作成ツール` | `ChartTool` | Single-row configuration table holding the two HTML templates. |

## tbl_検査結果 → ExamResult

| FileMaker column | 4D field | Type | Notes |
|---|---|---|---|
| `患者ID` | `patientID` | Text | Kept as text: the original stores `"0001"`, `"1234"` — leading zeros are significant. |
| `スタッフ` | `staffName` | Text | The FileMaker column holds the staff *name* (not a key); the port keeps that denormalisation so the seeded data and the wv_save round-trip stay faithful. |
| `検査結果` | `chartJSON` | Text | The JSON state the chart editor page saves (`patientId`, `staffName`, `rate`, `comment`, `t<i><surface>` per-tooth values). |
| `着色割合` | `redRatio` | Integer | **The FileMaker dump delivers this column as TEXT** (`"9"`, `"14"`), although it is semantically a percentage. The port stores an integer and converts at seed time with `Num()`. |
| `コメント` | `comment` | Text | Empty comments are NULL in the dump. See findings: saving `""` in 4D round-trips as NULL too, so the port matches the original behaviour. |
| `gFilter` | — | — | FileMaker global field used for list filtering; not needed with ORDA `query()`. |
| `PrimaryKey`, timestamps, `CreatedBy`/`ModifiedBy` | — | — | 4D bookkeeping replaces them. |

## tbl_チャート作成ツール → ChartTool

| FileMaker column | 4D field | Notes |
|---|---|---|
| `MainHTML` | `mainHTML` | The interactive chart editor page (a complete HTML document with `__PATIENTID__` / `__STAFFNAME__` placeholders). |
| `showOnlyHTML` | `showOnlyHTML` | The read-only chart page with a `__JSON__` placeholder. |
| `logo` | — | Unused by the sample's layouts; not ported. |
| `gスタッフ`, `g患者番号` | — | FileMaker globals used to hand the selected staff/patient to the web viewer; in 4D the ChartEditor form passes them to `BuildChartPage` directly. |

The template text is kept verbatim (byte-equality against the FileMaker
dump is part of `Test_Headless`). Fallback copies live in
`Resources/chartMain.html.tpl` and `Resources/chartShowOnly.html.tpl` for
when the table is not seeded.

## Data flow through the web area

```
ChartEditor form (On Load)
  └─ BuildChartPage("editor"; patientID; staffName; "")
       ├─ reads ChartTool.mainHTML (or the Resources fallback)
       ├─ injects the FileMaker.PerformScript shim before </head>
       ├─ substitutes __PATIENTID__ / __STAFFNAME__
       └─ writes a temp HTML file, returns its POSIX path
  └─ WA OPEN URL(*; "chartArea"; "file://"+path)

user clicks 保存 in the page
  └─ FileMaker.PerformScript('wv_save', json)   ← template, verbatim
       └─ shim: $4d.wv_save(json, patientID, staffName, callback)
            └─ wv_save (4D method): find-or-create ExamResult, save()
```

The patient ID / staff name are baked into the shim at page-build time
because the template reads `patientId` from an *empty* span (the number is
rendered outside the span — see findings.md), so the JSON the page assembles
carries an unusable patientId.

## Seeding

`GenerateSampleData` seeds the three staff records, the four exam results
(from `Resources/seed/examResults.json`, faithful to the FileMaker dump
including the text-typed `redRatio`) and the ChartTool row from the
templates. It is idempotent: it does nothing when `Staff` already has rows.
