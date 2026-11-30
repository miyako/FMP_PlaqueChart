// btnView -- opens the read-only chart viewer for the selected result.
If (FORM Event.code=On Clicked)
	If (Form.currentResult=Null)
		return
	End if
	OpenChartViewer(Form.currentResult)
End if
