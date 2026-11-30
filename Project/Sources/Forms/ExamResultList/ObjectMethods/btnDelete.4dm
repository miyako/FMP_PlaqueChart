// btnDelete -- deletes the selected exam result after confirmation.
If (FORM Event.code=On Clicked)
	var $status : Object

	If (Form.currentResult=Null)
		return
	End if
	If (Not(CONFIRM(Localized string("Alert_DeleteResult"))))
		return
	End if
	$status:=Form.currentResult.drop()
	If ($status.success)
		LoadExamResults(Form.searchText)
	Else
		ALERT(Localized string("Alert_SaveFailed")+$status.errors[0].message)
	End if
End if
