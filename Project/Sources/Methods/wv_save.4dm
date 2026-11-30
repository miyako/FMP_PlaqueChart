// wv_save -- the port of the FileMaker script called from the chart editor's
// JavaScript bridge. The template's save() function calls
// FileMaker.PerformScript('wv_save', json); BuildChartPage injects a shim
// into the generated page that maps that call to
// $4d.wv_save(json; patientID; staffName), so the stored template text
// stays verbatim.
//
//	wv_save($json; $patientID; $staffName) -> $ok : Object
//
// $patientID / $staffName are optional overrides: the template renders the
// patient number OUTSIDE its span (a quirk of the original template, see
// docs/findings.md), so the JSON's own patientId is unreliable. The chart
// editor form passes the values chosen at open time.
#DECLARE($json : Text; $patientID : Text; $staffName : Text) -> $ok : Object

var $o : Object
var $result : cs.ExamResultEntity
var $status : Object

$ok:=New object("success"; False)

$o:=JSON Parse($json)

If (Count parameters>=2) && (Length($patientID)>0)
	$o.patientId:=$patientID
Else
	If ($o.patientId=Null)
		$o.patientId:=""
	Else
		$o.patientId:=String($o.patientId)
	End if
End if
If (Count parameters>=3) && (Length($staffName)>0)
	$o.staffName:=$staffName
Else
	If ($o.staffName=Null)
		$o.staffName:=""
	Else
		$o.staffName:=String($o.staffName)
	End if
End if

If (Length($o.patientId)=0)
	return $ok
End if

// find-or-create by (patient ID, staff): saving the same patient twice
// updates the existing chart (the original sample's records are unique on
// this pair)
$result:=ds.ExamResult.query("patientID = :1 && staffName = :2"; $o.patientId; $o.staffName).first()
If ($result=Null)
	$result:=ds.ExamResult.new()
	$result.createdAt:=Current date
	$result.createdAtTime:=Current time
End if
$result.patientID:=$o.patientId
$result.staffName:=$o.staffName
$result.chartJSON:=$json
$result.redRatio:=Int($o.rate)
If ($o.comment=Null)
	$result.comment:=""
Else
	$result.comment:=$o.comment
End if

$status:=$result.save()
If ($status.success)
	$ok.success:=True
	$ok.ID:=$result.ID
	$ok.redRatio:=$result.redRatio
Else
	$ok.error:=$status.errors[0].message
End if
