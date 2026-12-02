// wv_saved -- the second half of the chart editor's save bridge. The shim
// BuildChartPage injects calls $4d.wv_save(json; patientID; staffName; cb)
// and routes the result here: on success the editor window closes (the
// original FileMaker script committed and closed its card window) and an
// open exam-result list refreshes; on failure the window stays open and the
// error is reported.
//
// Runs in the form's process (the web area's $4d calls are queued there), so
// ACCEPT ends the editor's DIALOG the same way an accept button would.
#DECLARE($ok : Object)

If ($ok.success)
	RefreshExamResultList
	ACCEPT
Else
	var $message : Text
	If ($ok.error=Null)
		$message:=""
	Else
		$message:=String($ok.error)
	End if
	ALERT(Localized string("Alert_SaveFailed")+$message)
End if
