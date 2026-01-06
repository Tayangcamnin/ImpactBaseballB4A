B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	' Note if Athlete Data Changes after release, then AppConsts.ATHLETE_DATA_VERSION should be incremented
	' and the reading and writing code needs to be updated to handle the changes
	Type AthleteData (AthleteDataVer As Int, AthleteId As String, FirstName As String, LastName As String, NickName As String, Handedness As Int, Motion As Int, OrgId As String)
	Private Data As AthleteData
	
	Private ATHLETE_RIGHT_HANDED As Int
	Private ATHLETE_LEFT_HANDED As Int
	Private ATHLETE_HANDED_NOT_SET As Int
	
	Private ATHLETE_MOTION_PITCHING As Int
	Private ATHLETE_MOTION_HITTING As Int
	Private ATHLETE_MOTION_NOT_SET As Int
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	ATHLETE_RIGHT_HANDED = AppConsts.HANDED_RIGHT
	ATHLETE_LEFT_HANDED = AppConsts.HANDED_LEFT
	ATHLETE_HANDED_NOT_SET = AppConsts.HANDED_UNKNOWN
	
	ATHLETE_MOTION_PITCHING = AppConsts.MOTION_PITCHING
	ATHLETE_MOTION_HITTING = AppConsts.MOTION_HITTING
	ATHLETE_MOTION_NOT_SET = AppConsts.MOTION_UNKNOWN
	
	Data.AthleteDataVer = AppConsts.ATHLETE_DATA_VERSION
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.FirstName = ""
	Data.LastName = ""
	Data.NickName = ""
	Data.Handedness = ATHLETE_HANDED_NOT_SET
	Data.Motion = ATHLETE_MOTION_NOT_SET
	'Data.OrgId = AppConsts.DEFAULT_ORG_ID
	Data.OrgId = AppVars.SettingsGetOrgId
	
	ATHLETE_RIGHT_HANDED = AppConsts.HANDED_RIGHT
	ATHLETE_LEFT_HANDED = AppConsts.HANDED_LEFT
	ATHLETE_HANDED_NOT_SET = AppConsts.HANDED_UNKNOWN
	
	ATHLETE_MOTION_PITCHING = AppConsts.MOTION_PITCHING
	ATHLETE_MOTION_HITTING = AppConsts.MOTION_HITTING
	ATHLETE_MOTION_NOT_SET = AppConsts.MOTION_UNKNOWN
End Sub


' Clears all data for this athlete and sets the athlete id to invalid id
Public Sub Clear()
	Data.AthleteDataVer = AppConsts.ATHLETE_DATA_VERSION
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.FirstName = ""
	Data.LastName = ""
	Data.NickName = ""
	Data.Handedness = ATHLETE_HANDED_NOT_SET
	Data.Motion = ATHLETE_MOTION_NOT_SET
	'Data.OrgId = AppConsts.DEFAULT_ORG_ID
	Data.OrgId = AppVars.SettingsGetOrgId
End Sub


' Sets all the data fields for the athlete.  
Public Sub SetAll(InAthleteId As String, InFirstName As String, InLastName As String, InNickName As String, InHandedness As Int, InMotion As Int, InOrgId As String)
	Data.AthleteDataVer = AppConsts.ATHLETE_DATA_VERSION
	Data.AthleteId = InAthleteId
	Data.FirstName = InFirstName
	Data.LastName = InLastName
	Data.NickName = InNickName
	Data.Handedness = InHandedness
	Data.Motion = InMotion
	Data.OrgId = InOrgId
End Sub

' Copy values from Src Athlete to Dest Athlete
' Return true if worked or false if did not work
Private Sub CopyAthlete(Src As Athlete, Dest As Athlete) As Boolean
	If ((Src == Null) Or (Not(Src.IsInitialized)) Or (Dest == Null) Or (Not(Dest.IsInitialized))) Then
		Return False
	End If
	
	Dim RetVal As Boolean = CopyAthleteData(Src.Data, Dest.Data)
	If (Not(RetVal)) Then
		' There was an error copying the athlete so clear all data 
		' rather than leave it in a half baked state.
		Dest.Clear
	End If
	Return RetVal
End Sub


' Copy values in Src AthleteData to the Dest AthleteData
' Return True if worked or false if did not work.
' does not set the data version
Private Sub CopyAthleteData(Src As AthleteData, Dest As AthleteData) As Boolean
	If (Src == Null Or Dest == Null) Then
		Return False
	End If
	
	Dest.AthleteDataVer = Src.AthleteDataVer
	Dest.AthleteId = Src.AthleteId
	Dest.OrgId = Src.OrgId
	Dest.FirstName = Src.FirstName
	Dest.LastName = Src.LastName
	Dest.NickName = Src.NickName
	Dest.Handedness = Src.Handedness 
	Dest.Motion = Src.Motion
	Return True

End Sub

' Copy the passed AthleteData to this instance's athlete's data
Public Sub AssignAthleteDataFrom(Src As AthleteData) As Boolean
	If (Src == Null Or Data == Null) Then
		Return False
	End If
	
	Return CopyAthleteData(Src, Data)
End Sub

' Copy all values of the passed source athlete to this instance
Public Sub AssignFrom(Src As Athlete)
	CopyAthlete(Src, Me)
End Sub

' Create a copy of this athlete's AthleteData instance and return it
Public Sub GetAthleteData() As AthleteData
	Dim RetData As AthleteData
	If (CopyAthleteData(Data, RetData) == False) Then
		Return Null
	End If
	Return RetData
End Sub

' Get the text to display to identify this athlete.  
' It could be the nickname, or the first name or the 
Public Sub GetDisplayText() As String
	If (Not(ImpStr.StrNullOrEmpty(GetNickName))) Then
		Return GetNickName
	Else If (Not(ImpStr.StrNullOrEmpty(GetFirstName))) Then
		Return GetFirstName
	Else If (Not(ImpStr.StrNullOrEmpty(GetLastName))) Then
		Return GetLastName
	Else
		Return ""
	End If
End Sub


' Athlete's ID get/set. Calling set with null results in empty string
' The Athlete ID is a unique ID for the athlete within the Org
Public Sub SetAthleteId (NewValue As String)
	Data.AthleteId = NewValue
End Sub

Public Sub GetAthleteId() As String
	Return Data.AthleteId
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

' Right handednes get/set.  An athlete can only be right handed or left handed
' not both for now.
Public Sub SetRightHanded()
	Data.Handedness = ATHLETE_RIGHT_HANDED
End Sub
public Sub IsRightHanded() As Boolean
	Return (Bit.And(Data.Handedness, ATHLETE_RIGHT_HANDED) == ATHLETE_RIGHT_HANDED)
End Sub

' Right handednes get/set.  An athlete can only be right handed or left handed
' not both for now.
Public Sub SetLeftHanded()
	Data.Handedness = ATHLETE_LEFT_HANDED
End Sub
Public Sub IsLeftHanded() As Boolean
	Return (Bit.And(Data.Handedness, ATHLETE_LEFT_HANDED) == ATHLETE_LEFT_HANDED)
End Sub
Public Sub ClearHandedNess()
	Data.Handedness = ATHLETE_HANDED_NOT_SET
End Sub

' Motion Pitching get/set.  An athlete can only be a pitcher or a hitter, 
' not both for now.
Public Sub SetMotionPitching()
	Data.Motion = ATHLETE_MOTION_PITCHING
End Sub
Public Sub IsMotionPitching() As Boolean
	Return (Bit.And(Data.Motion, ATHLETE_MOTION_PITCHING) == ATHLETE_MOTION_PITCHING)
End Sub
Public Sub ClearMotion()
	Data.Motion = ATHLETE_MOTION_NOT_SET
End Sub


' Motion Hitting get/set.  An athlete can only be a pitcher or a hitter, 
' not both for now.
Public Sub SetMotionHitting()
	Data.Motion = ATHLETE_MOTION_HITTING
End Sub
public Sub IsMotionHitting() As Boolean
	Return (Bit.And(Data.Motion, ATHLETE_MOTION_HITTING) == ATHLETE_MOTION_HITTING)
End Sub

' Data Version Get
Public Sub GetAthleteDataVersion() As Int
	Return Data.AthleteDataVer
End Sub

' OrgId Get
Public Sub GetOrgId() As String
	Return Data.OrgId
End Sub

Public Sub GetAvatarFileName As String
	Dim AvatarFileName As String = "avatar_" & GetAthleteId & ".jpg"
	Return AvatarFileName
End Sub