// Home form method
If (FORM Event.code=On Load)
	var $staff : cs.StaffEntity

	Form.staffSel:=New object
	Form.staffSel.values:=New collection()
	Form.staffKeys:=New collection()
	For each ($staff; ds.Staff.all().orderBy("name"))
		Form.staffSel.values.push($staff.name)
		Form.staffKeys.push($staff.ID)
	End for each
	// the original sample opens with the first staff preselected and the
	// patient number prefilled (ss-0129-1)
	Form.staffSel.index:=0
	Form.patientID:="0012"
	Form.statusText:=Replace string(Replace string(Localized string("Home_Status"); "{1}"; String(ds.ExamResult.all().length)); "{2}"; String(ds.Staff.all().length))
End if
