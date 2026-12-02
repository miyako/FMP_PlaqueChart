// btnDelete -- deletes the selected staff member after confirmation.
If (FORM Event.code=On Clicked)
	var $status : Object

	If (Form.currentStaff=Null)
		return
	End if
	CONFIRM(Localized string("Alert_DeleteStaff"))
	If (Not(OK))
		return
	End if
	$status:=Form.currentStaff.drop()
	If ($status.success)
		LoadStaffList
	Else
		ALERT(Localized string("Alert_SaveFailed")+$status.errors[0].message)
	End if
End if
