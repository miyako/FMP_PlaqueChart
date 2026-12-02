// btnNew -- opens the staff edit dialog for a new staff member.
If (FORM Event.code=On Clicked)
	var $status : Object
	var $staff : cs.StaffEntity

	$staff:=ds.Staff.new()
	Form.staffName:=""
	DIALOG("StaffEdit")
	If (OK=1)
		$staff.name:=Form.staffName
		$status:=$staff.save()
		If (Not($status.success))
			ALERT(Localized string("Alert_SaveFailed")+$status.errors[0].message)
		End if
	End if
	LoadStaffList
End if
