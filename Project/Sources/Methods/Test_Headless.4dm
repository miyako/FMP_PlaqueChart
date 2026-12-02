//%attributes = {"invisible":true}
// Test_Headless -- headless verification of the schema, the seed data and
// the chart logic. Writes a JSON report to output/test_headless.json next
// to the project, then quits. Run with:
//
//	tool4d --project Project/FMP_PlaqueChart.4DProject \
//		--startup-method Test_Headless --data <abs Data path> --create-data
//
// The seeded data must match the fmptools dump of the original
// プラークチャート.fmp12 (Resources/seed/examResults.json and the template
// files were generated from that dump).
#DECLARE

var $report : Object
var $status : Object
var <>TestErrLog : Collection

<>TestErrLog:=New collection()
ON ERR CALL("Test_ErrHandler")

GenerateSampleData

$report:=New object()
$report.staff:=ds.Staff.all().length
$report.examResults:=ds.ExamResult.all().length
$report.chartTool:=ds.ChartTool.all().length

// --- seeded content matches the dump -----------------------------------------
var $seed : Collection
var $s : Object
var $result : cs.ExamResultEntity
var $allOk : Boolean
var $expectedComment : Text
var $commentOk : Boolean

$allOk:=True
$seed:=JSON Parse(File("/RESOURCES/seed/examResults.json").getText(); Is collection)
$report.seedRows:=$seed.length
For each ($s; $seed)
	$result:=ds.ExamResult.query("sourceUUID = :1"; $s.sourceUUID).first()
	If ($result=Null)
		$allOk:=False
	Else
		// the dump stores 着色割合 as text; the port stores it as integer
		// (Num() at seed time). An absent comment seeds as "" which 4D
		// round-trips as NULL on reload -- same as the dump's NULL.
		$expectedComment:=""
		If ($s.comment#Null)
			$expectedComment:=$s.comment
		End if
		$commentOk:=($result.comment=$expectedComment)
		If ($s.comment=Null)
			$commentOk:=($result.comment=Null) || ($result.comment="")
		End if
		If ($result.chartJSON#$s.chartJSON) || ($result.patientID#$s.patientID) || ($result.staffName#$s.staffName) || ($result.redRatio#Num($s.redRatio)) || (Not($commentOk))
			$allOk:=False
			If ($report.mismatch=Null)
				$report.mismatch:=New collection()
			End if
			$report.mismatch.push(New object("patientID"; $s.patientID; "chartJSON"; $result.chartJSON#$s.chartJSON; "patientIDField"; $result.patientID#$s.patientID; "staffName"; $result.staffName#$s.staffName; "redRatio"; $result.redRatio#Num($s.redRatio); "comment"; Not($commentOk); "storedComment"; $result.comment; "expectedComment"; $expectedComment; "storedRatio"; $result.redRatio))
		End if
	End if
End for each
$report.seedMatchesDump:=$allOk

var $tool : cs.ChartToolEntity
$tool:=ds.ChartTool.all().first()
$report.mainHTMLMatches:=($tool.mainHTML=File("/RESOURCES/chartMain.html.tpl").getText())
$report.showOnlyHTMLMatches:=($tool.showOnlyHTML=File("/RESOURCES/chartShowOnly.html.tpl").getText())
$report.logoBase64Matches:=($tool.logoBase64=File("/RESOURCES/appLogo.b64.txt").getText())
$report.mainHTMLLength:=Length($tool.mainHTML)

// --- the stored rate equals the chart JSON's red/visible ratio ----------------
// evaluate() in the template computes reds / surfaces-not-missing; 1=clean,
// -1=red, 0=missing tooth
var $rates : Collection
$rates:=New collection()
For each ($s; $seed)
	$result:=ds.ExamResult.query("sourceUUID = :1"; $s.sourceUUID).first()
	$rates.push(ComputeRedRatio($result.chartJSON))
End for each
$report.recomputedRates:=$rates
$report.storedRates:=$seed.extract("redRatio")

// --- wv_save (the JS bridge target) -------------------------------------------
var $json : Text
var $ok : Object

$json:="{\"patientId\":\"7777\",\"staffName\":\"山田　太郎\",\"rate\":5,\"comment\":\"テスト保存\",\"t11b\":-1,\"t11l\":1,\"t11m\":0,\"t11d\":1}"
$ok:=wv_save($json; "7777"; "山田　太郎")
$report.wvSaveCreated:=$ok.success
$report.wvSaveCount:=ds.ExamResult.query("patientID = :1"; "7777").length
$report.wvSaveRatio:=$ok.redRatio
$report.wvSaveComment:=ds.ExamResult.query("patientID = :1"; "7777").first().comment

// saving again for the same patient+staff updates the existing record
$json:="{\"patientId\":\"7777\",\"staffName\":\"山田　太郎\",\"rate\":8,\"comment\":\"更新\",\"t11b\":-1,\"t11l\":-1,\"t11m\":0,\"t11d\":1}"
$ok:=wv_save($json; "7777"; "山田　太郎")
$report.wvSaveUpdated:=$ok.success
$report.wvSaveCountAfterUpdate:=ds.ExamResult.query("patientID = :1"; "7777").length
$report.wvSaveRatioAfterUpdate:=$ok.redRatio

// the template's patientId span quirk: the JSON's own patientId is empty,
// the override wins
$json:="{\"patientId\":\"\",\"staffName\":\"鈴木　花子\",\"rate\":3,\"comment\":\"\",\"t21b\":-1}"
$ok:=wv_save($json; "8888"; "鈴木　花子")
$report.wvSaveOverride:=$ok.success
$report.wvSaveOverridePatient:=ds.ExamResult.query("patientID = :1"; "8888").first().patientID

// clean the test records up
var $testResult : cs.ExamResultEntity
For each ($testResult; ds.ExamResult.query("patientID = :1 || patientID = :2"; "7777"; "8888"))
	$testResult.drop()
End for each

// --- BuildChartPage ------------------------------------------------------------
var $path : Text
var $file : 4D.File

$path:=BuildChartPage("editor"; "0012"; "山田　太郎"; "")
$file:=File($path)
$report.editorPageExists:=$file.exists
$report.editorPageHasPatientID:=Position("0012"; $file.getText())>0
$report.editorPageHasStaffName:=Position("山田　太郎"; $file.getText())>0
$report.editorPageNoPlaceholder:=(Position("__PATIENTID__"; $file.getText())=0) && (Position("__STAFFNAME__"; $file.getText())=0)
$report.editorPageHasShim:=Position("$4d.wv_save(param,'0012'"; $file.getText())>0
$report.editorPageShimRoutesResult:=Position("$4d.wv_saved(r)"; $file.getText())>0

$result:=ds.ExamResult.query("patientID = :1"; "1234").first()
$path:=BuildChartPage("viewer"; ""; ""; $result.chartJSON)
$file:=File($path)
$report.viewerPageExists:=$file.exists
$report.viewerPageNoPlaceholder:=(Position("__JSON__"; $file.getText())=0)
$report.viewerPageHasData:=Position("patientId"; $file.getText())>0

Folder("/PACKAGE/output").create()
File("/PACKAGE/output/test_headless.json").setText(JSON Stringify($report; *))

QUIT 4D
