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
	
'	Private Const TOP_OFFSET As Int = 0
'	Private Const BOT_OFFSET As Int = 16
'	
'	' Front Avatar Right Side Top Muscles
'	Public Const FT_RT_FOREARM As Int = TOP_OFFSET + 5 ' 6 in doc
'	Public Const FT_RT_DELT As Int    = TOP_OFFSET + 7 ' 8 in doc
'	Public Const FT_RT_BICEPT As Int  = TOP_OFFSET + 4 ' 5 in doc, only in pitcher motion
'	Public Const FT_RT_PECK As Int    = TOP_OFFSET + 4 ' 5 in doc, only in hitter motion
'	Public Const FT_RT_UP_AB As Int   = TOP_OFFSET + 3 ' 4 in doc, aka just ab
'	Public Const FT_RT_LOW_AB As Int  = TOP_OFFSET + 1 ' 2 in doc, aka oblique
'	
'	' Front Avatar Right Side Bottom Muscles
'	Public Const FT_RT_THIGH As Int   = BOT_OFFSET + 1   ' 2 in doc
'	Public Const FT_RT_TIB As Int     = BOT_OFFSET + 3   ' 4 in doc, only in pitcher motion
'	
'	' Front Avatar Left Side Top Muscles
'	Public Const FT_LF_FOREARM As Int  = TOP_OFFSET + 12  ' 13 in doc
'	Public Const FT_LF_DELT As Int     = TOP_OFFSET + 10  ' 11 in doc
'	Public Const FT_LF_BICEPT As Int   = TOP_OFFSET + 13  ' 14 in doc, only in pitcher motion
'	Public Const FT_LF_PECK As Int     = TOP_OFFSET + 13  ' 14 in doc, only in hitter motion
'	Public Const FT_LF_UP_AB As Int    = TOP_OFFSET + 14  ' 15 in doc, aka just ab
'	Public Const FT_LF_LOW_AB As Int   = TOP_OFFSET + 0   ' 1 in doc, aka oblique
'	
'	' Front Avatar Left Side Bottom Muscles
'	Public Const FT_LF_THIGH As Int = BOT_OFFSET + 9 ' 10 in doc
'	Public Const FT_LF_TIB As Int   = BOT_OFFSET + 8 ' 9 in doc, only in pitcher motion
	
	
	'''''''''''''''''''''''''''''''''''''''''' MUSCLE IDs '''''''''''''''''''''''''''''''''''''
	' Front Avatar Right Side Top Muscles
	' These must be in order left to right moving down before moving to the right
	' which is the order in which the rectangles for each bitmap must be calculated
	
	Public Const FT_FIRST As Int  = 0  ' First Muscle
	Public Const FT_INVALID As Int = -1 ' an invalid muscle id for front avatar.
		
	Public Const FT_RT_FOREARM As Int = FT_FIRST + 0 ' 6 in doc
	Public Const FT_RT_DELT As Int    = FT_FIRST + 1 ' 8 in doc
	Public Const FT_RT_BICEPT As Int  = FT_FIRST + 2 ' 5 in doc, only in pitcher motion
	Public Const FT_RT_PECK As Int    = FT_FIRST + 3 ' 5 in doc, only in hitter motion
	Public Const FT_RT_UP_AB As Int   = FT_FIRST + 4 ' 4 in doc, aka just ab
	Public Const FT_RT_LOW_AB As Int  = FT_FIRST + 5 ' 2 in doc, aka oblique
	Public Const FT_RT_THIGH As Int   = FT_FIRST + 6  ' 2 in doc
	Public Const FT_RT_TIB As Int     = FT_FIRST + 7  ' 4 in doc, only in pitcher motion
	
	' Front Avatar Left Side Top Muscles
	Public Const FT_LF_PECK As Int     = FT_FIRST + 8 ' 14 in doc, only in hitter motion
	Public Const FT_LF_UP_AB As Int    = FT_FIRST + 9 ' 15 in doc, aka just ab
	Public Const FT_LF_LOW_AB As Int   = FT_FIRST + 10 ' 1 in doc, aka oblique
	Public Const FT_LF_THIGH As Int    = FT_FIRST + 11 ' 10 in doc
	Public Const FT_LF_TIB As Int      = FT_FIRST + 12 ' 9 in doc, only in pitcher motion
	Public Const FT_LF_DELT As Int     = FT_FIRST + 13 ' 11 in doc
	Public Const FT_LF_BICEPT As Int   = FT_FIRST + 14 ' 14 in doc, only in pitcher motion
	Public Const FT_LF_FOREARM As Int  = FT_FIRST + 15 ' 13 in doc
	

	Public Const FT_LAST As Int  = FT_LF_FOREARM         ' last muscle
	Public Const FT_COUNT As Int = FT_LAST - FT_FIRST + 1 ' number of muscles

End Sub

Public Sub InitFrontAvatar
	'
End Sub