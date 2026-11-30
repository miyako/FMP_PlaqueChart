// btnGoResults -- opens the exam results list window (reuses it by title).
If (FORM Event.code=On Clicked)
	var $window : Integer
	var $title : Text
	var $left; $top; $right; $bottom : Integer

	$title:=Localized string("Title_ExamResults")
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

	$window:=Open form window("ExamResultList"; Plain form window; Horizontally centered; Vertically centered)
	SET WINDOW TITLE($title; $window)
	DIALOG("ExamResultList"; *)
End if
