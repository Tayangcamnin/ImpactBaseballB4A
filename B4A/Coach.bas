B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
' A coach class to mirror the persistant data for a coach

Sub Class_Globals
	Private CoachId As String
	Private FirstName As String
	Private LastName As String
	Private NickName As String
	Private EmailAddress As String
	Private PhoneNumber As String
	Private OrgId As String
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
'After initialization no fields will be null but they may be empty strings.
Public Sub Initialize(InitCoachId As String, InitFirstName As String, InitLastName As String, InitNickName As String, InitEmailAddress As String, InitPhoneNumber As String, InitOrgId As String)
	
	CoachId = Utilities.StrNoNull(InitCoachId)
	FirstName = Utilities.StrNoNull(InitFirstName)
	LastName = Utilities.StrNoNull(InitLastName)
	NickName = Utilities.StrNoNull(InitNickName)
	EmailAddress = Utilities.StrNoNull(InitEmailAddress)
	PhoneNumber = Utilities.StrNoNull(InitPhoneNumber)
	OrgId = Utilities.StrNoNull(InitOrgId)
	
End Sub


' Clears all fields of the class as though it was just initialized with all empty strings
Public Sub Clear()
	CoachId = ""
	FirstName = ""
	LastName = ""
	NickName = ""
	EmailAddress = ""
	PhoneNumber = ""
	OrgId = ""
End Sub


Public Sub CopyFrom(Src As Coach)
	CoachId = Src.CoachId
	FirstName = Src.FirstName
	LastName = Src.LastName
	NickName = Src.NickName
	EmailAddress = Src.EmailAddress
	PhoneNumber = Src.PhoneNumber
	OrgId = Src.OrgId
End Sub

' Get the text to display to identify this coach.  
' It could be the nickname, or the first name or the 
' last name or generic coach depending on the member values set.
Public Sub GetDisplayText() As String
	If (Not(Utilities.StrNullOrEmpty(NickName))) Then
		Return NickName
	Else If (Not(Utilities.StrNullOrEmpty(LastName))) Then
		Return "Coach " & LastName
	Else If (Not(Utilities.StrNullOrEmpty(FirstName))) Then
		Return "Coach " & FirstName	
	Else
		Return "Coach" 	
	End If
End Sub


' coach's ID get/set. Calling set with null results in empty string
Public Sub SetCoachId (NewValue As String)
	CoachId = NewValue
End Sub

Public Sub GetCoachId() As String
	Return CoachId
End Sub


' Sets the first name.  if null passed then it will be set to empty string
Public Sub SetFirstName(NewValue As String)
	FirstName = Utilities.StrNoNull(NewValue)
End Sub

Public Sub GetFirstName() As String
	Return FirstName
End Sub


' Nickname get/set. Calling set with null results in empty string
Public Sub SetNickName(NewValue As String)
	NickName = Utilities.StrNoNull(NewValue)
End Sub
Public Sub GetNickName() As String
	Return NickName
End Sub

' Last name get/set.  Calling set with null results in empty string
Public Sub SetLastName(NewValue As String)
	LastName = Utilities.StrNoNull(NewValue)
End Sub
public Sub GetLastName() As String
	Return LastName
End Sub


' Phone Number get/set. Calling set with null results in empty string
Public Sub SetPhoneNumber(NewValue As String)
	PhoneNumber = Utilities.StrNoNull(NewValue)
End Sub
Public Sub GetPhoneNumber() As String
	Return PhoneNumber
End Sub


'EmailAddress get/set. Calling set with null results in empty string
Public Sub GetEmailAddress() As String
	Return EmailAddress
End Sub
Public Sub SetEmailAddress(NewValue As String)
	EmailAddress = Utilities.StrNoNull(NewValue)
End Sub


'OrgId Get/Set. Calling set with null results in empty string
Public Sub GetOrgId() As String
	Return OrgId
End Sub
Public Sub SetOrgId(NewValue As String)
	OrgId = Utilities.StrNoNull(NewValue)
End Sub

