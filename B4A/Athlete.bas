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
	
	Public Const ATHLETE_RIGHT_HANDED As Int = 1
	Public Const ATHLETE_LEFT_HANDED As Int = 2
	Public Const ATHLETE_HANDED_NOT_SET As Int = 0
	
	Public Const ATHLETE_MOTION_PITCHING As Int = 1
	Public Const ATHLETE_MOTION_HITTING As Int = 2
	Public Const ATHLETE_MOTION_NOT_SET As Int = 0
	
	Public Const ATHLETE_INVALID_ID As String = "A-0"
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
'	Data.AthleteDataVer = AppConsts.ATHLETE_DATA_VERSION
'	Data.AthleteId = ATHLETE_INVALID_ID
'	Data.FirstName = "Neal"
'	Data.LastName = "Smith"
'	Data.NickName = "Nealster"
'	Data.Handedness = ATHLETE_RIGHT_HANDED
'	Data.Motion = ATHLETE_MOTION_HITTING
'	Data.OrgId = AppConsts.DEFAULT_ORG_ID

	Data.AthleteDataVer = AppConsts.ATHLETE_DATA_VERSION
	Data.AthleteId = ATHLETE_INVALID_ID
	Data.FirstName = ""
	Data.LastName = ""
	Data.NickName = ""
	Data.Handedness = ATHLETE_HANDED_NOT_SET
	Data.Motion = ATHLETE_MOTION_NOT_SET
	Data.OrgId = AppConsts.DEFAULT_ORG_ID
	
End Sub

Public Sub Clear()
	Data.AthleteDataVer = AppConsts.ATHLETE_DATA_VERSION
	Data.AthleteId = ATHLETE_INVALID_ID
	Data.FirstName = ""
	Data.LastName = ""
	Data.NickName = ""
	Data.Handedness = ATHLETE_HANDED_NOT_SET
	Data.Motion = ATHLETE_MOTION_NOT_SET
	Data.OrgId = AppConsts.DEFAULT_ORG_ID
End Sub

Public Sub CopyFromAthleteData(Src As AthleteData)
	Data = Src
End Sub

Public Sub CopyFrom(Src As Athlete)
	Data = Src.Data
End Sub

Public Sub GetAthleteData() As AthleteData
	Return Data
End Sub

' Get the text to display to identify this athlete.  
' It could be the nickname, or the first name or the 
' last name or generic coach depending on the member values set.
Public Sub GetDisplayText() As String
	If (Not(ImpStr.StrNullOrEmpty(GetNickName))) Then
		Return GetNickName
	Else If (Not(ImpStr.StrNullOrEmpty(GetFirstName))) Then
		Return GetFirstName
	Else If (Not(ImpStr.StrNullOrEmpty(GetLastName))) Then
		Return GetLastName
	Else
		Return "Athlete"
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