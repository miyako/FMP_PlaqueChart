// lbResults -- double-click opens the read-only chart viewer.
If (FORM Event.code=On Double Clicked) && (Form.currentResult#Null)
	OpenChartViewer(Form.currentResult)
End if
