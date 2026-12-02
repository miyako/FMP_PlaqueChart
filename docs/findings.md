# Findings — porting 「プラークチャート」 to 4D 21.2 LTS (macOS)

Everything below was reproduced during this port. Items marked
**(generalises)** are not specific to this project and are candidates for
the skill library.

## Web areas

### `WA OPEN URL` needs a protocol prefix on macOS (generalises)

`WA OPEN URL(*; area; File($path).platformPath)` fails **silently** on
macOS: `platformPath` is an HFS path (`Macintosh HD:private:var:…`) and the
web area stays black — no `onUrlLoadingError`, no event, nothing. The docs
say HFS paths are accepted; in practice the URL must carry the protocol.
The working form is:

```4d
WA OPEN URL(*; "area"; "file://"+$posixPath)
```

The POSIX path already starts with `/`, so `"file://"+path` yields the
correct three-slash URL. `"file:///"+path` produces a malformed
four-slash URL. Also: `4D.File` has **no** `.url` property (returns
Undefined), and `File($url)` with a `file://` string throws "A valid posix
path was expected" — keep paths and URLs strictly separate.

### `On End URL Loading` never fired (generalises?)

On 21.2 LTS (build 100711, macOS, app launched from the CLI), the form
events `onBeginUrlLoading` / `onEndUrlLoading` / `onUrlLoadingError` never
fired — for local `file://` pages *and* for `https://www.4d.com`, with
both the embedded and the system engine, while the page visibly loaded
(verified with a window capture). Consequence for the port: the
`FileMaker.PerformScript` shim could not be injected post-load; it is
injected into the HTML at page-build time instead (before `</head>`).

### `FORM SCREENSHOT` cannot capture web area content (generalises)

`FORM SCREENSHOT` renders the form **offscreen**; the web area comes out
black even though the on-screen window shows the page. It also never
drives the web area (no load events during the offscreen render). To
capture a form that hosts a web area, capture the real window with macOS
`screencapture`:

```bash
# window id via CGWindowListCopyWindowInfo (owner "4D", window title)
screencapture -x -l <windowID> out.png
```

The bundled `dialog_screenshot` chain is still the right tool for
web-area-free forms.

### `$4d` requires the embedded engine (generalises)

With `"webEngine": "system"` the page has no `$4d` object (`typeof $4d` →
`undefined`); with `"webEngine": "embedded"` and *Access 4D methods*
(`"methodsAccessibility": "all"`) it appears. The bridge works end to end:
`$4d.wv_save(json, …, function(r){})` called the project method and the
entity was saved.

### `$4d` method calls are asynchronous (generalises)

A `$4d.someMethod(…)` call from JavaScript returns immediately; the 4D
method runs when the form process gets control back. Querying the
database in the *same* event tick sees no record — verify on a later
event (timer, callback).

### `WA Evaluate JavaScript` returns the value

`WA Evaluate JavaScript(*; area; code; Is text)` — the result is the
function result, **not** a 5th parameter (passing one is a runtime error
that pops an alert and hangs a CLI run). `WA EXECUTE JAVASCRIPT FUNCTION`
on the other hand takes the result variable as a parameter
`(*; area; functionName; result; params…)`. Wrap page calls in
`try{...}catch(e){...}` inside the JS when you need the error text.

### Inject shims at page-build time

The template calls `FileMaker.PerformScript('wv_save', json)` — an object
that only FileMaker's web viewer provides. Injecting

```js
window.FileMaker={PerformScript:function(name,param){
  $4d.wv_save(param,'<patientID>','<staffName>',function(){})}};
```

before `</head>` (with the values substituted at build time) keeps the
stored template byte-identical to the FileMaker original and avoids every
timing question.

## Forms

### Entity-selection list boxes need `listboxType: "collection"` (generalises)

A list box whose columns use `This.<attribute>` against an entity selection
renders **zero rows** unless the form JSON also declares
`"listboxType": "collection"`. The property is not inferred from the data
source, and the missing rows look like a data problem, not a form problem.

### A `$4d` callback may chain into another `$4d` method, and that method can close the dialog (generalises)

The save flow that finally matched the original's behaviour: the page's
`FileMaker.PerformScript` shim calls `$4d.wv_save(..., function(r){
$4d.wv_saved(r) })` — a **second** `$4d` call from inside the first call's
JS callback works (the callback runs after the first method returned, in
the form's process). `wv_saved` then does the post-save work in the form's
own process: refresh an open list via `CALL FORM($listWindow; Formula(
LoadExamResults("")))` (same-process CALL FORM is fine) and `ACCEPT` —
which closes the `DIALOG(...; *)` form exactly like an accept button.
Without this, a web-area save is **silent**: the record commits, the
callback result is discarded, the window stays open, and the user reads
"the save button doesn't do anything". Both the silent success and a
swallowed failure look identical, because the embedded engine does not
display JavaScript `alert()` dialogs either.

### `WA Evaluate JavaScript` from plain method code can hang; from a form event it works (generalises)

With the editor form shown via `DIALOG(...; *)` in worker 1,
`WA Evaluate JavaScript(*; area; ...)` called from **plain method code**
after the dialog opened hung (empty result, process idle) — even after
`ACTIVATE WINDOW` on the form's window. The identical call from the
form's own **event context** (an `On Timer` form event) returned
immediately and correctly. When driving a web area programmatically, run
the call from a form event (`SET TIMER` + `On Timer`, with `onTimer`
declared in the form's `events` array — forgetting that declaration makes
the timer silently never fire), not from the method that opened the
dialog.

## 4D language / ORDA

### `Folder(Temporary folder)` throws (generalises)

`Folder(Temporary folder)` passes a *system* path and throws "A valid
posix path was expected". Use
`Folder(Convert path system to POSIX(Temporary folder))`.

### Saving `""` to a text field round-trips as NULL (generalises)

After `$entity.comment:=""` + `save()`, the in-memory entity reads `""`,
but a **reloaded** entity reads `Null`. This matches the FileMaker dump
(empty comment → NULL), so the port accepts it; test comparisons must be
null-safe (`($v=Null) || ($v="")`).

### Error 15 "This operation is not compatible with the two arguments"

Number vs text (or text vs Null) comparisons/assignments produce this
generic error — here: assigning the dump's *text* `redRatio` ("9") to an
integer field, then comparing number vs text in the seed-match test. The
fix was `Num()` at seed time plus null-safe comparisons in the test.

### Misc

- `Int()`, not `Integer()`; no `Else if` (nest `If`); no C-style `For`.
- `DELAY PROCESS(Current process; ticks)`, not `DELAY CURRENT PROCESS`.
- After `DIALOG($form; $formObj; *)`, the form runs in another process:
  read state through the shared `$formObj`, never through `Form` from the
  launching process (a runtime error alert there hangs a CLI run).
- A killed full-4D run leaves a process holding the data file; later runs
  hang at startup with 「データベースを開くことができません」. Clean up by
  **PID** (`ps aux | grep <project>.4DProject`, then `kill -9 <pid>`) —
  never `pkill -9 -f "4D.app/Contents/MacOS/4D"`, which also kills every
  other 4D project the user has open. Wrap runs in `timeout -s KILL`.

## FileMaker dump quirks

- `着色割合` (redRatio) dumps as TEXT ("9", "14", "10") though it is a
  percentage — see above.
- Empty comments dump as NULL.
- The chart editor page reads `patientId` from `<span id='patientId'>`,
  but the original layout renders the patient number **outside** that
  span (`<span id='patientId'></span>__PATIENTID__`), so the saved JSON's
  `patientId` is always empty. The port compensates by passing the real
  values through the injected shim.

## Test harness

### The tool4d LSP checker under-reports vs the IDE Check Syntax (generalises)

`tool4d-lsp-stdio check-syntax` / `validate` reported **0 diagnostics** on
code that 4D's own Check Syntax (which writes
`Data/Logs/<project>_errors.xml`) flagged: `If (Not(CONFIRM(...)))` and
`If (DIALOG("StaffEdit")=1)` — `CONFIRM` and `DIALOG` return nothing,
they set the `OK` system variable — and an interprocess variable used
without an explicit declaration (`<>TestErrLog:=New collection()`;
fixed with `var <>TestErrLog : Collection` in each using method). The
LSP pass is parser-grade; before delivering, also read the errors XML
(or run the IDE Check Syntax). Measured on 21.2 LTS (100695).

The IDE check also rejected the first repair attempt: `Not(OK)` — `OK`
is a **Longint** system variable, so it cannot be passed to `Not`
(「変数"OK"のタイプは 倍長整数 から ブール に変更できません」); compare
`If (OK=0)` instead. And declaring the same interprocess variable with
`var <>x : T` in two methods is a redefinition (warning 520.19) — declare
it once (a compiler declarations method) or avoid the shared variable
entirely; the error handler now owns its output files directly.

`Test_Headless` (tool4d, headless) validates: template byte-equality
against the dump, page generation for both modes (placeholders replaced,
shim present in the editor page only), seed-vs-dump record match
(null-safe), and a `wv_save` round-trip. Results go to
`output/test_headless.json`; each runtime error becomes its own
`output/test_errors/<UUID>.json` via `Test_ErrHandler` + `ON ERR CALL`
(one file per error: 21.2 LTS `4D.File` has no `.exists`, and
`File.open("append")` cannot create a missing file, so read-modify-write
and append-to-one-file both need an existence check that does not exist).
