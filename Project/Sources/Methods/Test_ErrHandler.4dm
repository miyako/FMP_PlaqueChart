//%attributes = {"invisible":true}
// Test_ErrHandler -- ON ERR CALL handler for the headless test: writes each
// error as its own JSON file under output/test_errors/ so a run full of
// swallowed errors still leaves evidence. One file per error avoids every
// existence/append question (21.2 LTS 4D.File has no .exists, and
// File.open("append") cannot create a missing file).
#DECLARE

var $errs : Collection

$errs:=Last errors
Folder("/PACKAGE/output/test_errors").create()
File("/PACKAGE/output/test_errors/"+Generate UUID+".json").setText(JSON Stringify($errs; *))
