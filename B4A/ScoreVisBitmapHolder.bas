B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.1
@EndOfDesignText@
Sub Class_Globals

	Private BitmapWidth As Int
	Private BitmapHeight As Int
	Dim BackBitmapScale As B4XBitmap
	Private LevelToBackBitmapMap As Map
	
	Private xui As XUI
	Private ScoreVisSubDir As String 
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	ScoreVisSubDir = ScoreVisHelper.GetScoreVisSubDir
	LevelToBackBitmapMap.Initialize
End Sub


Public Sub SetupForVariant(VisualVarient As Int, Width As Int, Height As Int)
	BitmapWidth = Width
	BitmapHeight = Height
	
	Dim BackBitmapNone As B4XBitmap
	Dim BackBitmapVeryLow As B4XBitmap
	Dim BackBitmapLow As B4XBitmap
	Dim BackBitmapMed As B4XBitmap
	Dim BackBitmapHigh As B4XBitmap
	
	
	If (Not(Width == Height)) Then
		ImpLog.LogWarn("ScoreVisBitmapHolder created with non equal height and width")
	End If
	
	Dim Prefix As String = VisualVarient & "_"
	'If (VisualVarient > 0) Then
	'	Prefix = VisualVarient & "_"
	'End If
	
	BackBitmapNone = xui.LoadBitmapResize(ScoreVisSubDir, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, Width, Height, True)
	BackBitmapVeryLow = xui.LoadBitmapResize(ScoreVisSubDir, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_VERY_LOW_FILENAME, Width, Height, True)
	BackBitmapLow = xui.LoadBitmapResize(ScoreVisSubDir, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_LOW_FILENAME, Width, Height, True)
	BackBitmapMed = xui.LoadBitmapResize(ScoreVisSubDir, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_MED_FILENAME, Width, Height, True)
	BackBitmapHigh = xui.LoadBitmapResize(ScoreVisSubDir, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_HIGH_FILENAME, Width, Height, True)
	
	If (File.Exists(ScoreVisSubDir, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_SCALE_FILENAME)) Then
		BackBitmapScale = xui.LoadBitmapResize(ScoreVisSubDir, Prefix & AppConsts.ASSETS_SCORE_BACKGROUND_SCALE_FILENAME, Width, Height, True)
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
		BitmapToUse = xui.LoadBitmapResize(ScoreVisSubDir, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, BitmapWidth, BitmapHeight, True)
	End If
	
	Return BitmapToUse
End Sub


' Clone a bitmap holder.  Note that new bitmaps are not created for the new 
' bitmap holder, rather the new bitmap holder will just point to the same bitmaps
' that this instance points to.
Public Sub ShallowClone As ScoreVisBitmapHolder
	Dim NewHolder As ScoreVisBitmapHolder
	NewHolder.Initialize
	NewHolder.BitmapWidth = BitmapWidth
	NewHolder.BitmapHeight = BitmapHeight
	NewHolder.BackBitmapScale = BackBitmapScale
	For Each OneLevel As Int In LevelToBackBitmapMap.Keys
		NewHolder.LevelToBackBitmapMap.Put(OneLevel, LevelToBackBitmapMap.Get(OneLevel))
	Next
	Return NewHolder
End Sub
