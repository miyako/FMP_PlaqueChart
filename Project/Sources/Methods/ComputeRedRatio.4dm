// ComputeRedRatio -- recomputes the red-surface percentage from a chart
// JSON exactly as the template's evaluate() does: red surfaces divided by
// surfaces that are not missing. Surface value semantics: 1 = clean,
// -1 = red (plaque), 0 = missing tooth. Keys look like t<quadrant><tooth><surface>.
#DECLARE($json : Text) -> $rate : Integer

var $o : Object
var $keys : Collection
var $key : Text
var $reds; $visible : Integer

$rate:=0
$o:=JSON Parse($json)
$keys:=OB Keys($o)
For each ($key; $keys)
	If ($key="patientId") || ($key="staffName") || ($key="rate") || ($key="comment")
		// metadata, not a surface
	Else
		Case of
			: ($o[$key]=-1)
				$reds:=$reds+1
				$visible:=$visible+1
			: ($o[$key]=0)
				// missing tooth: excluded from the total
		Else
			$visible:=$visible+1
		End case
	End if
End for each
If ($visible>0)
	$rate:=Round(($reds/$visible)*100; 0)
End if
