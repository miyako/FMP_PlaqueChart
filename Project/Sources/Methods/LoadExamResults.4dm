// LoadExamResults -- (re)loads the exam result list into the current form.
//
//	LoadExamResults($searchText)
//
// Pass "" to show every result. The search matches the patient ID; this is
// the port of the FileMaker 検査結果.gFilter list filter (a per-session
// global in FileMaker becomes form data here).
#DECLARE($searchText : Text)

var $selection : cs.ExamResultSelection

If (Length($searchText)>0)
	$selection:=ds.ExamResult.query("patientID = :1"; "@"+$searchText+"@")
Else
	$selection:=ds.ExamResult.all()
End if

Form.results:=$selection.orderBy("createdAt desc, ID desc")
Form.currentResult:=Null
Form.statusText:=Replace string(Localized string("Status_Count"); "{1}"; String($selection.length))
