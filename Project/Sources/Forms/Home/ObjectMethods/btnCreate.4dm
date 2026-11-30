// btnCreate -- validates the staff / patient selection and opens the chart
// editor window.
If (FORM Event.code=On Clicked)
	If (Form.staffSel=Null) || (Form.staffSel.index<0) || (Form.staffSel.index>=Form.staffKeys.length)
		ALERT(Localized string("Alert_SelectStaff"))
		return
	End if
	If (Length(Form.patientID)=0)
		ALERT(Localized string("Alert_EnterPatient"))
		return
	End if
	OpenChartEditor(Form.patientID; Form.staffSel.values[Form.staffSel.index])
End if
