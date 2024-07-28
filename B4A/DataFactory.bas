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

	Private SingleDataMgr As DataManager

End Sub

' Call once before calling other functions in this module
Public Sub InitDataFactory
	SingleDataMgr.Initialize
	
	ImpLog.LogInfo("DataFactory Initialized")
End Sub

Public Sub GetDataManager As DataManager
	If (Not(SingleDataMgr.IsInitialized)) Then
		SingleDataMgr.Initialize
	End If
	Return SingleDataMgr
End Sub