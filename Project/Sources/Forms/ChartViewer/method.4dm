// ChartViewer form method
//
// On Load: substitute __JSON__ in the read-only template with the record's
// chart state, write the temporary page and load it with a file:// URL. No
// shim is needed: showOnlyHTML never calls FileMaker.PerformScript.
If (FORM Event.code=On Load)
	Form.chartPath:=BuildChartPage("viewer"; ""; ""; Form.examResult.chartJSON)
	WA OPEN URL(*; "chartArea"; "file://"+Form.chartPath)
End if
