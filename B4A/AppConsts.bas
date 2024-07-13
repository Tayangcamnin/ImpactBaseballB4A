B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module AppConsts (Application constants
' These are constants that can be used througout the application


'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Public Const COACH_SINGLE_ID As String = "C-1"
	Public Const COACH_DATA_VERSION As Int = 1
	Public Const COACH_INVALID_ID As String = "C-0"
	
	Public Const ATHLETE_DATA_VERSION As Int = 1
	Public Const ATHLETE_INVALID_ID As String = "A-0"
	
	Public Const DEFAULT_ORG_ID As String = "Org-0"
End Sub