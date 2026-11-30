// btnOK -- validates the name and accepts the dialog.
If (FORM Event.code=On Clicked)
	If (Length(Form.staffName)=0)
		ALERT(Localized string("Alert_EnterName"))
		return
	End if
	ACCEPT
End if
