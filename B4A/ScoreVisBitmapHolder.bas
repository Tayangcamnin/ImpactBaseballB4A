B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.1
@EndOfDesignText@
Sub Class_Globals
	
	Private BackBitmapNone As B4XBitmap
	Private BackBitmapVeryLow As B4XBitmap
	Private BackBitmapLow As B4XBitmap
	Private BackBitmapMed As B4XBitmap
	Private BackBitmapHigh As B4XBitmap
	Private BackBitmapScale As B4XBitmap
	
	Private LevelToBackBitmapMap As Map
	
	Private xui As XUI
	
	Private BitmapWidth As Int
	Private BitmapHeight As Int

End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize(VisualVarient As Int, Width As Int, Height As Int)
	LevelToBackBitmapMap.Initialize
	
	BitmapWidth = Width
	BitmapHeight = Height
	
	If (Not(Width == Height)) Then
		ImpLog.LogWarn("ScoreVisBitmapHolder created with non equal height and width")
	End If
	
	Dim Prefix As String = VisualVarient & "_"
	'If (VisualVarient > 0) Then
	'	Prefix = VisualVarient & "_"
	'End If
	
	BackBitmapNone = xui.LoadBitmapResize(File.DirAssets, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, Width, Height, True)
	BackBitmapVeryLow = xui.LoadBitmapResize(File.DirAssets, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_VERY_LOW_FILENAME, Width, Height, True)
	BackBitmapLow = xui.LoadBitmapResize(File.DirAssets, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_LOW_FILENAME, Width, Height, True)
	BackBitmapMed = xui.LoadBitmapResize(File.DirAssets, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_MED_FILENAME, Width, Height, True)
	BackBitmapHigh = xui.LoadBitmapResize(File.DirAssets, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_HIGH_FILENAME, Width, Height, True)
	
	If (File.Exists(File.DirAssets, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_SCALE_FILENAME)) Then
		BackBitmapScale = xui.LoadBitmapResize(File.DirAssets, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_SCALE_FILENAME, Width, Height, True)
	Else
		BackBitmapScale = Null
	End If

	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_NONE, BackBitmapNone)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_VERY_LOW, BackBitmapVeryLow)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_LOW, BackBitmapLow)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_MED, BackBitmapMed)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_HIGH, BackBitmapHigh)
End Sub

Public Sub GetBitmapWidth As Int
	Return BitmapWidth
End Sub


Public Sub GetBitmapHeight As Int
	Return BitmapHeight
End Sub

Public Sub GetBackgroundBitmapForScore(Score As Int, ForUseWithScale As Boolean) As B4XBitmap
	Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(Score)
	Dim BitmapToUse As B4XBitmap = Null
	If (ForUseWithScale) Then
		BitmapToUse = BackBitmapScale
	End If
	
	If (BitmapToUse == Null Or (Not(BitmapToUse.IsInitialized))) Then
		BitmapToUse = LevelToBackBitmapMap.Get(Level)
	End If
	
	If (BitmapToUse == Null Or (Not(BitmapToUse.IsInitialized))) Then
		ImpLog.LogWarn("ScoreVisBitmapHolder did not find bitmap for height " & BitmapHeight & " width " & BitmapWidth & " score " & Score)
		BitmapToUse = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, BitmapWidth, BitmapHeight, True)
	End If
	
	Return BitmapToUse
End Sub