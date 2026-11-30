// ExamResultEntity -- computed display attributes for the 検査結果 port.
Class extends Entity

// Saved date as text (localized short format); empty when unknown.
Function get dateText -> $dateText : Text

$dateText:=""
If (This.createdAt#Null)
	$dateText:=String(This.createdAt)
End if
