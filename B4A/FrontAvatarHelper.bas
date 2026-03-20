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

	Private Const FRONTAVATAR_PACK_ZIP_FILE_NAME As String = "frontavatar_pack.zip"
	Private Const FRONTAVATAR_PACK_SUBDIR As String = "frontavatar_pack"
	Private Const FRONTHEATMAP_PACK_ZIP_FILE_NAME As String = "frontheatmap_pack.zip"
	Private Const FRONTHEATMAP_PACK_SUBDIR As String = "frontheatmap_pack"

	Public Const IMG_FT_RT_FOREARM As String = "FT_RT_FOREARM"
	Public Const IMG_FT_RT_DELT As String    = "FT_RT_DELT"
	Public Const IMG_FT_RT_BICEPT As String  = "FT_RT_BICEPT"
	Public Const IMG_FT_RT_PECK As String    = "FT_RT_PECK"
	Public Const IMG_FT_RT_UP_AB As String   = "FT_RT_UP_AB"
	Public Const IMG_FT_RT_LOW_AB As String  = "FT_RT_LOW_AB"
	Public Const IMG_FT_RT_THIGH As String   = "FT_RT_THIGH"
	Public Const IMG_FT_RT_TIB As String     = "FT_RT_TIB"
	
	' Front Avatar Left Side Top Muscles
	Public Const IMG_FT_LF_PECK As String     = "FT_LF_PECK"
	Public Const IMG_FT_LF_UP_AB As String    = "FT_LF_UP_AB"
	Public Const IMG_FT_LF_LOW_AB As String   = "FT_LF_LOW_AB"
	Public Const IMG_FT_LF_THIGH As String    = "FT_LF_THIGH"
	Public Const IMG_FT_LF_TIB As String      = "FT_LF_TIB"
	Public Const IMG_FT_LF_DELT As String     = "FT_LF_DELT"
	Public Const IMG_FT_LF_BICEPT As String   = "FT_LF_BICEPT"
	Public Const IMG_FT_LF_FOREARM As String  = "FT_LF_FOREARM"
End Sub

Public Sub InitFrontAvatarHelper
	PopulateFrontAvatarPackSubDir
	PopulateFrontHeatMapPackSubDir
End Sub

Private Sub PopulateFrontAvatarPackSubDir As Boolean
	Dim RetVal As Boolean = True
	Dim AlreadyInstalled As Boolean = AppVars.SettingsGetFrontAvatarPackInstalled
	RetVal = FileHelper.PopulateDirWithZip(FRONTAVATAR_PACK_ZIP_FILE_NAME, FRONTAVATAR_PACK_SUBDIR, AlreadyInstalled)

	If (RetVal) Then
		AppVars.SettingsSetFrontAvatarPackInstalled(True)
	End If
	
	Return RetVal
End Sub

' Populate Front HeatMap pack to sub directory
Private Sub PopulateFrontHeatMapPackSubDir As Boolean
	Dim RetVal As Boolean = True
	Dim AlreadyInstalled As Boolean = AppVars.SettingsGetFrontHeatMapPackInstalled
	RetVal = FileHelper.PopulateDirWithZip(FRONTHEATMAP_PACK_ZIP_FILE_NAME, FRONTHEATMAP_PACK_SUBDIR, AlreadyInstalled)

	If (RetVal) Then
		AppVars.SettingsSetFrontHeatMapPackInstalled(True)
	End If
	
	Return RetVal
End Sub

Public Sub GetFrontAvatarSubDir As String
	Return FRONTAVATAR_PACK_SUBDIR
End Sub

' Return Front HeatMap pack sub directory
Public Sub GetFrontHeatMapSubDir As String
	Return FRONTHEATMAP_PACK_SUBDIR
End Sub