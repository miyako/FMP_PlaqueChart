// LoadStaffList -- (re)loads the staff list into the current form.
#DECLARE

Form.staff:=ds.Staff.all().orderBy("name")
Form.currentStaff:=Null
Form.statusText:=Replace string(Localized string("Status_Count"); "{1}"; String(Form.staff.length))
