// RefreshExamResultList -- reloads the exam-result list window's data when
// that window is open (no-op otherwise). Called after the chart editor saves
// so the list reflects the new or updated record.
//
// LoadExamResults must run in the list window's own form context, hence the
// CALL FORM (the list may share the process with the caller).
#DECLARE

var $title : Text
$title:=Localized string("Title_ExamResults")

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
var $i : Integer
For ($i; 1; Size of array($windows))
	If (Window process($windows{$i})=Current process) && (Get window title($windows{$i})=$title)
		CALL FORM($windows{$i}; Formula(LoadExamResults("")))
		return
	End if
End for
