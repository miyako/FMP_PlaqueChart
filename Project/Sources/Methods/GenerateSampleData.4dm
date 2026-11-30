// GenerateSampleData -- seeds the demo data set.
//
// Called by Start when the database is empty. Also runnable by hand
// (tool4d --startup-method) to rebuild the data after deleting it.
//
// The data is the original FileMaker sample (プラークチャート, Claris
// jpapps 0129), extracted from the .fmp12 file with fmptools (fmp2json):
// 3 staff, 4 exam results and 1 single-row chart-tool config record.
// Names keep the original full-width spaces. The per-surface chart state
// stays verbatim in ExamResult.chartJSON; the HTML templates and the logo
// are seeded from Resources files so the seeded ChartTool row matches the
// dump byte for byte. The FileMaker audit columns (作成情報タイムスタンプ,
// 作成者, ...) and the per-session globals (gFilter, gスタッフ, g患者番号)
// are not ported; see docs/schema-mapping.md.
#DECLARE

var $seed : Object
var $status : Object

If (ds.Staff.all().length>0)
	return
End if

// --- staff (tbl_スタッフ) ----------------------------------------------------
var $staffSeed : Collection
var $s : Object
var $staff : cs.StaffEntity

$staffSeed:=New collection()
$staffSeed.push(New object("uuid"; "2C8581F6-437A-4452-804C-E4660F26F338"; "name"; "山田　太郎"))
$staffSeed.push(New object("uuid"; "4ADB9D14-38EF-45D7-9930-8EC90EA4BDF1"; "name"; "鈴木　花子"))
$staffSeed.push(New object("uuid"; "51C71C89-5098-43DE-96F3-39F402E9C08B"; "name"; "佐藤　一郎"))

For each ($s; $staffSeed)
	$staff:=ds.Staff.new()
	$staff.name:=$s.name
	$staff.sourceUUID:=$s.uuid
	$status:=$staff.save()
	If (Not($status.success))
		ALERT(Localized string("Alert_SeedFailed")+$status.errors[0].message)
		return
	End if
End for each

// --- exam results (tbl_検査結果) ---------------------------------------------
var $results : Collection
var $r : Object
var $result : cs.ExamResultEntity

$results:=JSON Parse(File("/RESOURCES/seed/examResults.json").getText(); Is collection)
For each ($r; $results)
	$result:=ds.ExamResult.new()
	$result.patientID:=$r.patientID
	$result.staffName:=$r.staffName
	$result.chartJSON:=$r.chartJSON
	$result.redRatio:=Num($r.redRatio)
	If ($r.comment=Null)
		$result.comment:=""
	Else
		$result.comment:=$r.comment
	End if
	$result.sourceUUID:=$r.sourceUUID
	$result.createdAt:=!2023-08-28!
	$result.createdAtTime:=Time("06:32:00")
	$status:=$result.save()
	If (Not($status.success))
		ALERT(Localized string("Alert_SeedFailed")+$status.errors[0].message)
		return
	End if
End for each

// --- chart tool (tbl_チャート作成ツール, single-row config) -------------------
var $tool : cs.ChartToolEntity

$tool:=ds.ChartTool.new()
$tool.logoBase64:=File("/RESOURCES/appLogo.b64.txt").getText()
$tool.mainHTML:=File("/RESOURCES/chartMain.html.tpl").getText()
$tool.showOnlyHTML:=File("/RESOURCES/chartShowOnly.html.tpl").getText()
$status:=$tool.save()
If (Not($status.success))
	ALERT(Localized string("Alert_SeedFailed")+$status.errors[0].message)
	return
End if
