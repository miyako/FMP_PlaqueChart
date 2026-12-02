// btnDelete -- deletes the selected exam result after confirmation.
If (FORM Event.code=On Clicked)
	var $status : Object

	If (Form.currentResult=Null)
		return
	End if
	CONFIRM(Localized string("Alert_DeleteResult"))
	If (Not(OK))
		return
	End if
	$status:=Form.currentResult.drop()
	If ($status.success)
		LoadExamResults(Form.searchText)
	Else
		ALERT(Localized string("Alert_SaveFailed")+$status.errors[0].message)
	End if
End if
