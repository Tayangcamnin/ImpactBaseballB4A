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

	'''''''''''''''''''''''''''''''''''''''''' MUSCLE IDs '''''''''''''''''''''''''''''''''''''
	' Back Avatar Right Side Top Muscles
	' These must be in order left to right moving down before moving to the right
	' which is the order in which the rectangles for each bitmap must be calculated
	
	Public Const BK_FIRST As Int  = 0  ' First Muscle
	Public Const BK_INVALID As Int = -1 ' an invalid muscle id for avatar.
		
	' Back Left side muscles
	Public Const BK_LF_FOREARM As Int = BK_FIRST + 0 ' X in doc
	Public Const BK_LF_TRICEPT As Int = BK_FIRST + 1 ' X in doc
	Public Const BK_LF_TRAP As Int    = BK_FIRST + 2 ' X in doc
	Public Const BK_LF_GLUTE As Int   = BK_FIRST + 3 ' X in doc,
	Public Const BK_LF_THIGH As Int   = BK_FIRST + 4 ' X in doc
	Public Const BK_LF_CALF As Int    = BK_FIRST + 5 ' X in doc

	
	' Back Avatar Right Side Top Muscles
	Public Const BK_RT_TRAP As Int     = BK_FIRST + 6 ' X in doc
	Public Const BK_RT_GLUTE As Int   = BK_FIRST + 7 ' X in doc,
	Public Const BK_RT_THIGH As Int   = BK_FIRST + 8 ' X in doc
	Public Const BK_RT_CALF As Int    = BK_FIRST + 9 ' X in doc
	Public Const BK_RT_TRICEPT As Int = BK_FIRST + 10 ' X in doc
	Public Const BK_RT_FOREARM As Int = BK_FIRST + 11 ' X in doc
	

	Public Const BK_LAST As Int  = BK_RT_FOREARM         ' last muscle
	Public Const BK_COUNT As Int = BK_LAST - BK_FIRST + 1 ' number of muscles



End Sub

Public Sub InitBackAvatarHelper
	
End Sub