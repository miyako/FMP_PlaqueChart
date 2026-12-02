// btnEdit -- opens the staff edit dialog for the selected staff member.
If (FORM Event.code=On Clicked)
	var $status : Object

	If (Form.currentStaff=Null)
		return
	End if
	Form.staffName:=Form.currentStaff.name
	DIALOG("StaffEdit")
	If (OK=1)
		Form.currentStaff.name:=Form.staffName
		$status:=Form.currentStaff.save()
		If (Not($status.success))
			ALERT(Localized string("Alert_SaveFailed")+$status.errors[0].message)
		End if
	End if
	LoadStaffList
End if
