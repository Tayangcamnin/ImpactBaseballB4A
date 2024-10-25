B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

	' A Session Brief is a shortened version of a session that can be used when the whole session with 
	' sample data is not required.  It has enough simple data to display and refer to the actual full session
	' if needed.
	Type SessionBriefData (SessionId As String, AthleteId As String, SessionDateTimeTicks As Long, SessionDurationTicks As Long, _
	                       SessionMotion As Int, SessionHanded As Int, SessionName As String)
	
	' number of fields in the SessionBriefData type
	Private SESS_BRIEF_NUM_FIELDS As Int = 7
	
	Private SESS_BRIEF_SEP As String = ","
	Private SESS_BRIEF_STRING_QUOTE As String = "'"

End Sub

' Create a new clone of the passed SessionHeaderData instance
' and return the new SessionBriefData
Public Sub CloneSessionBrief(SessBrief As SessionBriefData) As SessionBriefData
	Dim NewSessBrief As SessionBriefData
	NewSessBrief.Initialize
	NewSessBrief.SessionId = SessBrief.SessionId
	NewSessBrief.AthleteId = SessBrief.AthleteId
	NewSessBrief.SessionDateTimeTicks = SessBrief.SessionDateTimeTicks
	NewSessBrief.SessionDurationTicks = SessBrief.SessionDurationTicks
	NewSessBrief.SessionMotion = SessBrief.SessionMotion
	NewSessBrief.SessionHanded = SessBrief.SessionHanded
	NewSessBrief.SessionName = SessBrief.SessionName
	
	Return NewSessBrief
End Sub


' Copies internal values from source to destination session brief instances
' both instances must already be initialized
Public Sub SessionBriefCopy(SrcSessBrief As SessionBriefData, DestSessBrief As SessionBriefData)
	DestSessBrief.SessionId = SrcSessBrief.SessionId
	DestSessBrief.AthleteId = SrcSessBrief.AthleteId
	DestSessBrief.SessionDateTimeTicks = SrcSessBrief.SessionDateTimeTicks
	DestSessBrief.SessionDurationTicks = SrcSessBrief.SessionDurationTicks
	DestSessBrief.SessionMotion = SrcSessBrief.SessionMotion
	DestSessBrief.SessionHanded = SrcSessBrief.SessionHanded
	DestSessBrief.SessionName = SrcSessBrief.SessionName
End Sub


' Copies values from source Session to destination SessionBriefData instances
' both instances must already be initialized
Public Sub SessionBriefCopyFromSession(SrcSess As Session, DestSessBrief As SessionBriefData)
	DestSessBrief.SessionId = SrcSess.GetSessionId
	DestSessBrief.AthleteId = SrcSess.GetSessionAthleteId
	DestSessBrief.SessionDateTimeTicks = SrcSess.GetDateTimeTicks
	DestSessBrief.SessionDurationTicks = SrcSess.GetSessionDurationTicks
	DestSessBrief.SessionMotion = SrcSess.GetMotion
	DestSessBrief.SessionHanded = SrcSess.GetHanded
	DestSessBrief.SessionName = SrcSess.GetName
End Sub

' Creates and returns a string that has all the info in the sesson brief encoded
' into it.  The string can be used to create a session brief via the
' SessionBriefCreateFromString subroutine
' SessBrief is the SessionBriefData for which a strin will be created.
Public Sub SessionBriefToString(SessBrief As SessionBriefData) As String
	Dim BriefBuild As StringBuilder
	BriefBuild.Initialize
	
	BriefBuild.Append(SessBrief.SessionId)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.AthleteId)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.SessionDateTimeTicks)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.SessionDurationTicks)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.SessionMotion)
	BriefBuild.Append(SESS_BRIEF_SEP)

	BriefBuild.Append(SessBrief.SessionHanded)
	BriefBuild.Append(SESS_BRIEF_SEP)

	
	BriefBuild.Append(SESS_BRIEF_STRING_QUOTE)
	BriefBuild.Append(SessBrief.SessionName)
	BriefBuild.Append(SESS_BRIEF_STRING_QUOTE)
	
	Return BriefBuild.ToString

End Sub


' Create and return a new SessionBriefData from a string.
' The string must be of the format that SessionBriefToString creates
' BriefStr is the string that should be turned into a SessionBriefData
' Returns the newly created SessionBriefData instance if worked
' or Null if did not work.
Public Sub CreateSessionBriefFromString(BriefStr As String) As SessionBriefData
	Try
		Dim FieldArr() As String
		FieldArr = Regex.Split(SESS_BRIEF_SEP, BriefStr)
	
		If (Not(FieldArr.Length == SESS_BRIEF_NUM_FIELDS)) Then
			ImpLog.LogError("SessionBriefHelper- Wrong number of fields in brief string")
			Return Null
		End If


		Dim NewSessBrief As SessionBriefData
		NewSessBrief.Initialize
		
		NewSessBrief.SessionId = FieldArr(0).Trim
		NewSessBrief.AthleteId = FieldArr(1).Trim
		NewSessBrief.SessionDateTimeTicks = FieldArr(2).Trim
		NewSessBrief.SessionDurationTicks = FieldArr(3).Trim
		NewSessBrief.SessionMotion = FieldArr(4).Trim
		NewSessBrief.SessionHanded = FieldArr(5).Trim
		
		Dim NameField As String = FieldArr(6).Trim
		If (Not(NameField.StartsWith(SESS_BRIEF_STRING_QUOTE))) Then
			ImpLog.LogError("SessionBriefHelper- Session Name no start quote in brief string")
			Return Null
		End If
		If (Not(NameField.EndsWith(SESS_BRIEF_STRING_QUOTE))) Then
			ImpLog.LogError("SessionBriefHelper- Session Name no end quote in brief string")
			Return Null
		End If
		If (NameField.Length < ((SESS_BRIEF_STRING_QUOTE.Length*2) + 1)) Then
			ImpLog.LogError("SessionBriefHelper- Session Name empty in brief string")
			Return Null
		End If
		NewSessBrief.SessionName = NameField.SubString2(1, NameField.Length-1)
		
		Return NewSessBrief
	Catch
		ImpLog.LogError("SessionBriefHelper- Invalid Brief string")
		Return Null
	End Try	
End Sub


' Creates a new SessionBriefData instance that represents a Session and returns it.
' Sess is the session for which a SessionBriefData will be created
' Returns the newly created SessionBriefData that represents the passed session
Public Sub CreateSessionBriefForSession(Sess As Session) As SessionBriefData
	Dim NewBrief As SessionBriefData
	NewBrief.Initialize
	SessionBriefCopyFromSession(Sess, NewBrief)
	Return NewBrief
End Sub

Public Sub SessionBriefIsMotionPitching(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionMotion, AppConsts.MOTION_PITCHING) == AppConsts.MOTION_PITCHING)

End Sub

Public Sub SessionBriefIsMotionHitting(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionMotion, AppConsts.MOTION_HITTING) == AppConsts.MOTION_HITTING)
End Sub
	

Public Sub SessionBriefIsRightHanded(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionHanded, AppConsts.HANDED_RIGHT) == AppConsts.HANDED_RIGHT)

End Sub

Public Sub SessionBriefIsLeftHanded(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionHanded, AppConsts.HANDED_LEFT) == AppConsts.HANDED_LEFT)
End Sub

Public Sub SessionBriefGetDurationDisplayText(SessBrief As SessionBriefData) As String
	
	Dim SessMin As Int = SessBrief.SessionDurationTicks / DateTime.TicksPerMinute
	Dim SessSec As Int = (SessBrief.SessionDurationTicks / DateTime.TicksPerSecond) - (SessMin * 60)
	
	Return NumberFormat(SessMin, 2, 0) & ":" & NumberFormat(SessSec, 2, 0)
End Sub
