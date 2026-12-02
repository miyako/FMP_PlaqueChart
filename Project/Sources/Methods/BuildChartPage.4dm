// BuildChartPage -- writes a substituted chart template to a temporary HTML
// file and returns its POSIX path for the ChartEditor / ChartViewer web
// areas (load it with WA OPEN URL(*; area; "file://"+$path); on macOS the
// URL must carry the protocol, and the POSIX path already starts with "/".
// WA SET PAGE CONTENT must not be used after WA OPEN URL).
//
//	BuildChartPage($mode; $patientID; $staffName; $initialJSON) -> $path
//
// $mode is "editor" (MainHTML: the interactive chart; substitutes
// __PATIENTID__ and __STAFFNAME__) or "viewer" (showOnlyHTML: the read-only
// chart; substitutes __JSON__). Falls back to the Resources template files
// when the ChartTool table is not seeded.
//
// The editor page gets a FileMaker.PerformScript shim injected before
// </head>: the template calls FileMaker.PerformScript('wv_save', json) and
// only FileMaker's web viewer provides that object. The shim forwards to
// $4d.wv_save with the patient ID / staff name baked in at build time --
// the template reads patientId from an EMPTY span (its number is rendered
// outside the span, see docs/findings.md), so the JSON's own patientId is
// unusable -- and routes the result to $4d.wv_saved, which gives the user
// the feedback the FileMaker script's window closing provided. The
// injection happens at page-build time because On End URL Loading never
// fired for these areas on 21.2 LTS (macOS), so a post-load
// WA Evaluate JavaScript injection could not be timed.
#DECLARE($mode : Text; $patientID : Text; $staffName : Text; $initialJSON : Text) -> $path : Text

var $template : Text
var $tool : cs.ChartToolEntity
var $file : 4D.File

$tool:=ds.ChartTool.all().first()
If ($mode="viewer")
	If ($tool=Null)
		$template:=File("/RESOURCES/chartShowOnly.html.tpl").getText()
	Else
		$template:=$tool.showOnlyHTML
	End if
	$template:=Replace string($template; "__JSON__"; $initialJSON)
Else
	If ($tool=Null)
		$template:=File("/RESOURCES/chartMain.html.tpl").getText()
	Else
		$template:=$tool.mainHTML
	End if
	$template:=Replace string($template; "</head>"; "<script>window.FileMaker={PerformScript:function(name,param){$4d.wv_save(param,'__PATIENTID__','__STAFFNAME__',function(r){$4d.wv_saved(r)})}};</script></head>")
	$template:=Replace string($template; "__PATIENTID__"; $patientID)
	$template:=Replace string($template; "__STAFFNAME__"; $staffName)
End if

$file:=Folder(Convert path system to POSIX(Temporary folder)).file("FMP_PlaqueChart_"+$mode+"_"+Generate UUID+".html")
$file.setText($template)
$path:=$file.path
