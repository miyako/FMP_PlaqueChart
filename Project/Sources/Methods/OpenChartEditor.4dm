// OpenChartEditor -- opens the plaque chart editor window for one patient.
//
//	OpenChartEditor($patientID; $staffName)
//
// The window title carries the patient ID so a second editor for the same
// patient is reused instead of duplicated (4dstartup pattern); a different
// patient opens its own window.
#DECLARE($patientID : Text; $staffName : Text)

var $window : Integer
var $title : Text
var $left; $top; $right; $bottom : Integer
var $params : Object

$title:=Localized string("Title_ChartEditor")+" - "+$patientID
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

$params:=New object("patientID"; $patientID; "staffName"; $staffName)
$window:=Open form window("ChartEditor"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("ChartEditor"; $params; *)
