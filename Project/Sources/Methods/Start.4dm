// Start -- opens the Home hub window (4dstartup pattern).
//
// Called without parameters by On Startup (or a menu item): hops to worker 1.
// Called with a parameter (by itself, through CALL WORKER): opens the window.
#DECLARE($params : Object)

var $title : Text
var $window; $left; $top; $right; $bottom : Integer

If (Count parameters=0)
	// always hop to the application process first
	CALL WORKER(1; Current method name; {})
	return
End if

// worker 1 from here on: already open? bring it to the front instead of opening a duplicate
$title:=Localized string("App_Title")

// first launch: seed the demo data (returns early when data already exists)
GenerateSampleData

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
var $i : Integer
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return
	End if
End for

SET MENU BAR(1)
$window:=Open form window("Home"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Home"; *)
