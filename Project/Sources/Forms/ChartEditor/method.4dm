// ChartEditor form method
//
// On Load: substitute the template placeholders (BuildChartPage also injects
// the FileMaker.PerformScript shim into the page), write the temporary page
// and load it with a file:// URL. The web area must use the embedded engine
// with "Access 4D methods" enabled for $4d to exist in the page.
If (FORM Event.code=On Load)
	Form.chartPath:=BuildChartPage("editor"; Form.patientID; Form.staffName; "")
	WA OPEN URL(*; "chartArea"; "file://"+Form.chartPath)
End if
