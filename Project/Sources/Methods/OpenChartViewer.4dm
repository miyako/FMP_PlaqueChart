// OpenChartViewer -- opens the read-only chart window for one exam result.
//
//	OpenChartViewer($result)
//
// The window title carries the patient ID so a second viewer for the same
// patient is reused instead of duplicated (4dstartup pattern).
#DECLARE($result : cs.ExamResultEntity)

var $window : Integer
var $title : Text
var $left; $top; $right; $bottom : Integer
var $params : Object

$title:=Localized string("Title_ChartViewer")+" - "+$result.patientID
ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
var $i : Integer
For ($i; 1; Size of array($windows))
	If (Window process($windows{$i})=Current process) && (Get window title($windows{$i})=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $windows{$i})
		SET WINDOW RECT($left; $top; $right; $bottom; $windows{$i})
		return
	End if
End for

$params:=New object("examResult"; $result)
$window:=Open form window("ChartViewer"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("ChartViewer"; $params; *)
