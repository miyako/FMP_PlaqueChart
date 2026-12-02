//%attributes = {"invisible":true}
// Test_ErrHandler -- ON ERR CALL handler for the headless test: appends the
// last error to an interprocess log so a run full of swallowed errors still
// leaves evidence.
#DECLARE

var <>TestErrLog : Collection
var $errs : Collection
var $file : 4D.File

$errs:=Last errors
If (<>TestErrLog=Null)
	<>TestErrLog:=New collection()
End if
<>TestErrLog.push($errs)

$file:=File("/PACKAGE/output/test_errors.json")
Folder("/PACKAGE/output").create()
$file.setText(JSON Stringify(<>TestErrLog; *))
