B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.1
@EndOfDesignText@
Sub Class_Globals
	Private HoldingPanel As Panel
	Private BackBitmapNone As B4XBitmap
	Private BackBitmapVeryLow As B4XBitmap
	Private BackBitmapLow As B4XBitmap
	Private BackBitmapMed As B4XBitmap
	Private BackBitmapHigh As B4XBitmap
	
	Dim LevelToBackBitmapMap As Map	
	
	Private Const SCORE_BBLABEL_INDEX As Int = 0
	
	Dim xui As XUI

End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize (PanelForVisual As Panel)
	
'	If ((RootView == Null) Or (Not(RootView.IsInitialized))) Then
'		RootView = B4XPages.GetManager.GetTopPage.Root
'	End If

	HoldingPanel = PanelForVisual
	HoldingPanel.LoadLayout("ScoreVisLayout")
	
	Dim TextEng As BCTextEngine
	TextEng.Initialize(PanelForVisual)

	'TextEngine.Initialize(Root)

	HoldingPanel.Color = Colors.ARGB(128, 230, 230, 230)
	'NewScorePanel.SetColorAndBorder(Colors.ARGB(255, 255, 0, 0), 2dip, Colors.ARGB(255, 0, 0, 0), 20dip)
	
	
'	Dim NumViews As Int = HoldingPanel.NumberOfViews
'	ImpLog.LogDebug("Num Views: " & NumViews)
'	Dim Index As Int
'	For Index = 0 To NumViews - 1
'		Dim TempView As View = HoldingPanel.GetView(Index)
'		ImpLog.LogDebug("veiw number " & Index & "is a " & GetType(TempView))
'		If (Index == SCORE_BBLABEL_INDEX) Then
'			
'			'Dim TempBBLabel As BBLabel = TempView.Tag
'			ImpLog.LogDebug("veiw number " & Index & " has tag of type " & GetType(TempView.Tag))
'			Dim TempBBLabel As BBLabel = TempView.Tag.As(BBLabel)
'			TempBBLabel.mBase.Color = Colors.ARGB(0, 0, 0, 0)
'			TempBBLabel.Text = $"[B][TextSize=50]${91}[/TextSize][/B]"$
'		End If
'	Next
	
	LevelToBackBitmapMap.Initialize
	
	BackBitmapNone = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapVeryLow = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_VERY_LOW_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapLow = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_LOW_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapMed = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_MED_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapHigh = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_HIGH_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)

	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_NONE, BackBitmapNone)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_VERY_LOW, BackBitmapVeryLow)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_LOW, BackBitmapLow)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_MED, BackBitmapMed)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_HIGH, BackBitmapHigh)
	
	'SetScore(91)
	GetScoreBBLabel.Text = $"[B][TextSize=50] [/TextSize][/B]"$

End Sub



Private Sub SetBackgroundForScore(Score As Int)
	Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(Score)
	Dim BitmapToUse As B4XBitmap = LevelToBackBitmapMap.Get(Level)
	If (BitmapToUse == Null) Then
		BitmapToUse = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	End If
	
	HoldingPanel.SetBackgroundImage(BitmapToUse)
End Sub

Private Sub GetScoreBBLabel As BBLabel
	Dim TempView As View = HoldingPanel.GetView(SCORE_BBLABEL_INDEX)
	Return TempView.Tag.As(BBLabel)
End Sub

Public Sub SetScore(NewScore As Int)
	SetBackgroundForScore(NewScore)
	GetScoreBBLabel.Text = $"[B][TextSize=50]${NewScore}[/TextSize][/B]"$
End Sub