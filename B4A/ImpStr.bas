B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module ImpStr ((Core) Impact String module)
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

End Sub

' Call once in app before calling any other methods
Public Sub InitImpStr
	
	
	ImpLog.LogInfo("ImpStr Initialized")
End Sub

' Return passed string or if passed string is null then return empty string
' never return null
Public Sub StrNoNull(InStr As String) As String
	If (InStr == Null) Then
		Return ""
	Else
		Return InStr
	End If
End Sub


' Returns true if passed string is either null or empty
' Returns False if passed string is not null and  not empty
Public Sub StrNullOrEmpty (InStr As String) As Boolean
	If ((InStr == Null) Or (InStr.Length == 0)) Then
		Return True
	End If
	Return False
End Sub
