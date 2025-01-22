B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
' A coach class to mirror the persistant data for a coach

Sub Class_Globals

	' A Type to contain all the data within a coach instance.  Keep it as a separate type so that 
	' its easy to serialize in and out.
	' Note if CoachData Changes after release, then AppConsts.COACH_DATA_VERSION should be incremented 
	' and the reading and writing needs to be updated to handle the changes
	Type CoachData (CoachDataVer As Int, CoachId As String, FirstName As String, LastName As String, NickName As String, EmailAddress As String, PhoneNumber As String, OrgId As String)
	Private Data As CoachData

End Sub

'Initializes the object.
'Coaches are initialized with invalid coach id. This is one way to determine if the coach
'was originally created from persistent data store or if it was just created in memory,
Public Sub Initialize
	Data.CoachId = AppConsts.COACH_INVALID_ID
	Data.FirstName = ""
	Data.LastName = ""
	Data.NickName = ""
	Data.EmailAddress = ""
	Data.PhoneNumber = ""
	'Data.OrgId = AppConsts.DEFAULT_ORG_ID
	Data.OrgId = AppVars.SettingsGetOrgId
	Data.CoachDataVer = AppConsts.COACH_DATA_VERSION
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
'After initialization no fields will be null but they may be empty strings.
Public Sub SetAll(InitCoachId As String, InitFirstName As String, InitLastName As String, InitNickName As String, InitEmailAddress As String, InitPhoneNumber As String, InitOrgId As String)
	
	Data.CoachId = ImpStr.StrNoNull(InitCoachId)
	Data.FirstName = ImpStr.StrNoNull(InitFirstName)
	Data.LastName = ImpStr.StrNoNull(InitLastName)
	Data.NickName = ImpStr.StrNoNull(InitNickName)
	Data.EmailAddress = ImpStr.StrNoNull(InitEmailAddress)
	Data.PhoneNumber = ImpStr.StrNoNull(InitPhoneNumber)
	Data.OrgId = ImpStr.StrNoNull(InitOrgId)
	
	Data.CoachDataVer = AppConsts.COACH_DATA_VERSION
	
End Sub


' Clears all fields of the class as though it was just initialized with all empty strings
Public Sub Clear()
	Data.CoachId = ""
	Data.FirstName = ""
	Data.LastName = ""
	Data.NickName = ""
	Data.EmailAddress = ""
	Data.PhoneNumber = ""
	Data.OrgId = ""
End Sub

' Copy values from Src instance to Dest instance
' Return true if worked or false if did not work
Private Sub CopyCoach(Src As Coach, Dest As Coach) As Boolean
	If ((Src == Null) Or (Not(Src.IsInitialized)) Or (Dest == Null) Or (Not(Dest.IsInitialized))) Then
		Return False
	End If
	Return CopyCoachData(Src.Data, Dest.Data)

End Sub


' Copy values in the Src custom type instance to the Dest custom type instance
' Return True if worked or false if did not work.
Private Sub CopyCoachData (Src As CoachData, Dest As CoachData) As Boolean
	If ((Src == Null) Or (Dest == Null)) Then
		Return False
	End If
	Dest.CoachId = Src.CoachId
	Dest.CoachDataVer = Src.CoachDataVer
	Dest.EmailAddress = Src.EmailAddress
	Dest.FirstName = Src.FirstName
	Dest.LastName = Src.LastName
	Dest.NickName = Src.NickName
	Dest.OrgId = Src.OrgId
	Dest.PhoneNumber = Src.PhoneNumber	
	Return True
End Sub

' Set the data in this instance to the values from the source value
' Return True if worked or false if did not work.
Public Sub AssignCoachDataFrom(Src As CoachData) As Boolean
	Return CopyCoachData(Src, Data)
End Sub

' Set the data in this instance to the values from the source value
' Return True if worked or false if did not work.
Public Sub AssignFrom(Src As Coach) As Boolean
	Return CopyCoach(Src, Me)
End Sub


' Create a copy of this instance's data and return it
Public Sub GetCoachData() As CoachData
	Dim RetData As CoachData
	If (CopyCoachData(Data, RetData) == False) Then
		Return Null
	End If
	Return RetData
End Sub


' Get the text to display to identify this coach.  
' It could be the nickname, or the first name or the 
' last name or generic coach depending on the member values set.
Public Sub GetDisplayText() As String
	If (Not(ImpStr.StrNullOrEmpty(GetNickName))) Then
		Return GetNickName
	Else If (Not(ImpStr.StrNullOrEmpty(GetLastName))) Then
		Return "Coach " & GetLastName
	Else If (Not(ImpStr.StrNullOrEmpty(GetFirstName))) Then
		Return "Coach " & GetFirstName	
	Else
		Return "Coach" 	
	End If
End Sub


' coach's ID get/set. Calling set with null results in empty string
Public Sub SetCoachId (NewValue As String)
	Data.CoachId = NewValue
End Sub

Public Sub GetCoachId() As String
	Return Data.CoachId
End Sub


' Sets the first name.  if null passed then it will be set to empty string
Public Sub SetFirstName(NewValue As String)
	Data.FirstName = ImpStr.StrNoNull(NewValue)
End Sub

Public Sub GetFirstName() As String
	Return Data.FirstName
End Sub


' Nickname get/set. Calling set with null results in empty string
Public Sub SetNickName(NewValue As String)
	Data.NickName = ImpStr.StrNoNull(NewValue)
End Sub
Public Sub GetNickName() As String
	Return Data.NickName
End Sub

' Last name get/set.  Calling set with null results in empty string
Public Sub SetLastName(NewValue As String)
	Data.LastName = ImpStr.StrNoNull(NewValue)
End Sub
public Sub GetLastName() As String
	Return Data.LastName
End Sub


' Phone Number get/set. Calling set with null results in empty string
Public Sub SetPhoneNumber(NewValue As String)
	Data.PhoneNumber = ImpStr.StrNoNull(NewValue)
End Sub
Public Sub GetPhoneNumber() As String
	Return Data.PhoneNumber
End Sub


'EmailAddress get/set. Calling set with null results in empty string
Public Sub GetEmailAddress() As String
	Return Data.EmailAddress
End Sub
Public Sub SetEmailAddress(NewValue As String)
	Data.EmailAddress = ImpStr.StrNoNull(NewValue)
End Sub


'OrgId Get/Set. Calling set with null results in empty string
Public Sub GetOrgId() As String
	Return Data.OrgId
End Sub
Public Sub SetOrgId(NewValue As String)
	Data.OrgId = ImpStr.StrNoNull(NewValue)
End Sub

