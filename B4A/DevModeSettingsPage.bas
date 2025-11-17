B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore

	Private MenuHelper As PageMenuHelper

	Private DefaultAppCalibMap As Map
	Private MultAppCalibMap As Map
	Private EDITING_DEFAULT_MAP As String = "EditDefaultMap"
	Private EDITING_MULTIPLIER_MAP As String = "EditMultiplierMap"

	Private DevSetScrollView As B4XView 'ignore
	Private DevSetBigPanel As Panel 'ignore
	Private DevSetSaveLabel As Label 'ignore
	Private DevSetEditCalibDefaultLabel As Label 'ignore
	Private DevSetEditCalibMultLabel As Label 'ignore
	Private DevSetCalibAfterPairB4XSwitch As B4XSwitch 'ignore
	Private DevSetCalibForceDefaultsB4XSwitch As B4XSwitch 'ignore
	Private DevSetResetCalibDefaultsLabel As Label 'ignore
	Private DevSetResetCalibMultLabel As Label 'ignore
	Private DevSetCalibMovAvgSizeEditText As EditText 'ignore
	Private DevSetCalibEnableMultsB4XSwitch As B4XSwitch 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	DefaultAppCalibMap = CalibrationHelper.CreateDefaultAppCalibMap
	MultAppCalibMap.Initialize
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1

	'load the layout to Root
	Root.LoadLayout(PageConsts.DEV_MODE_SETTINGS_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.DEV_MODE_SETTINGS_PAGE_TITLE)
	
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	' setup the scroll view
	Dim TempScrollView As ScrollView = DevSetScrollView
	DevSetBigPanel.RemoveView
	TempScrollView.Panel.AddView(DevSetBigPanel, 0, 0, DevSetScrollView.Width-(AppConsts.DEFAULT_CONTROL_SPACING), DevSetBigPanel.Height)
	DevSetScrollView.ScrollViewContentHeight = DevSetBigPanel.Height

	' Save button setup
	UiHelper.LabelButtonEnable(DevSetSaveLabel, True)
	
	' Edit default calibration button setup
	UiHelper.LabelButtonEnable(DevSetEditCalibDefaultLabel, True)
	
	' Reset Calibration defaults button setup
	UiHelper.LabelButtonEnable(DevSetResetCalibDefaultsLabel, True)

	' Edit calibration multiplier button setup
	UiHelper.LabelButtonEnable(DevSetEditCalibMultLabel, True)
	
	' Reset calibration multiplier button setup
	UiHelper.LabelButtonEnable(DevSetResetCalibMultLabel, True)
	

	
End Sub

Public Sub SetUpPage
	SettingsToPage
End Sub

Public Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	SettingsToPage
End Sub

Public Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
	
End Sub

' update page UI to reflect the currently saved settings
Private Sub SettingsToPage
	
	' Do we send calibration data to the core devices immediately after pairing
	DevSetCalibAfterPairB4XSwitch.Value = AppVars.SettingsGetCalibrateAfterPair
	
	' Force default calibration
	DevSetCalibForceDefaultsB4XSwitch.Value = AppVars.SettingsGetCalibForceDefault
	
	' calibration number of samples to use for moving avg
	DevSetCalibMovAvgSizeEditText.Text = AppVars.SettingsGetCalibNumMovAvgSamples
	
	' Enable calibration multipliers
	DevSetCalibEnableMultsB4XSwitch.Value = AppVars.SettingsGetCalibEnableMults

End Sub


' Update settings to reflect the current state of UI of this page.
Private Sub PageToSettings
	
	' Do we send calibration data to core immediately after pairing
	AppVars.SettingsSetCalibratAfterPair(DevSetCalibAfterPairB4XSwitch.Value)
	
	' Do we force default calibration values rather than use athlete specific calibration
	AppVars.SettingsSetCalibForceDefault(DevSetCalibForceDefaultsB4XSwitch.Value)

	' The number of samples to use for moving average while calibrating
	If (DevSetCalibMovAvgSizeEditText.Text.Length < 1) Then
		AppVars.SettingsSetCalibNumMovAvgSamples(1)
	Else
		Dim NumSamples As Int = DevSetCalibMovAvgSizeEditText.Text
		AppVars.SettingsSetCalibNumMovAvgSamples(NumSamples)
	End If
	
	' are calibration multipliers enabled
	AppVars.SettingsSetCalibEnableMults(DevSetCalibEnableMultsB4XSwitch.Value)
	
End Sub



Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
			ImpLog.LogError("DevModeSettingsPage - Menu item " & Tag & " not handled")
	End If
End Sub


' Handle the save button click by saving the UI state into the app settings
Private Sub DevSetSaveLabel_Click
	PageToSettings
	B4XPages.ClosePage(Me)
End Sub


' Edit calibration multiplier map button clicked
Private Sub DevSetEditCalibMultLabel_Click
	
	' Get the calibration multiplier map from its file.
	MultAppCalibMap = CalibrationHelper.CreateMultAppCalibMap
	If ((MultAppCalibMap == Null) Or (Not(MultAppCalibMap.IsInitialized))) Then
		' error reading map
		ImpToast.ShowError(Me, "Error reading calibration multiplier map")
		ImpLog.LogError("DevModeSettingsPage - could not read calibration multiplier map")
	Else
		' we did read the mult map so open the edit page with it.
		Dim CalibEdit As CalibrationEditPage = B4XPages.GetPage(PageConsts.CALIBRATION_EDIT_PAGE_ID)
		CalibEdit.SetAppCalibMapToEditWithCallback(MultAppCalibMap, False, Me, EDITING_MULTIPLIER_MAP)
		B4XPages.ShowPage(PageConsts.CALIBRATION_EDIT_PAGE_ID)
	End If
	
End Sub


' Edit calibration default map button clicked
Private Sub DevSetEditCalibDefaultLabel_Click

	' get the calibration default map from its file
	DefaultAppCalibMap = CalibrationHelper.CreateDefaultAppCalibMap
	If ((DefaultAppCalibMap == Null) Or (Not(DefaultAppCalibMap.IsInitialized))) Then
		' error reading map
		ImpToast.ShowError(Me, "Error reading calibration default map")
		ImpLog.LogError("DevModeSettingsPage - could not read calibration default map")
	Else
		' we did read the default file so now open the edit calib map page with it.
		Dim CalibEdit As CalibrationEditPage = B4XPages.GetPage(PageConsts.CALIBRATION_EDIT_PAGE_ID)
		CalibEdit.SetAppCalibMapToEditWithCallback(DefaultAppCalibMap, False, Me, EDITING_DEFAULT_MAP)
		B4XPages.ShowPage(PageConsts.CALIBRATION_EDIT_PAGE_ID)
	End If

End Sub


' Callback sub called from CalibrationEditPage when save is clicked
Public Sub CalibEdit_Save(RefObj As Object)
	ImpLog.LogInfo("DevModeSettingsPage - in CalibEdit_Save callback")
	If (RefObj == EDITING_DEFAULT_MAP) Then
		ImpLog.LogInfo("DevModeSettingsPage - saving calibration default map")
		If (Not(CalibrationHelper.SaveDefaultAppCalibMap(DefaultAppCalibMap))) Then
			ImpLog.LogError("DevModeSettingsPage - could not save calibration default map")
		End If
		
	Else If (RefObj == EDITING_MULTIPLIER_MAP) Then
		ImpLog.LogInfo("DevModeSettingsPage - saving calibration multiplier map")
		If (Not(CalibrationHelper.SaveMultAppCalibMap(MultAppCalibMap))) Then
			ImpLog.LogError("DevModeSettingsPage - could not save calibration multiplier map")
		End If
		
	Else 
		ImpLog.LogError("DevModeSettingPage - Unexpected reference object in CalibEdit_Save")

	End If
End Sub


Private Sub DevSetResetCalibDefaultsLabel_Click
	Dim Worked As Boolean = CalibrationHelper.ResetCalibDefaults
	If (Worked) Then
		ImpToast.ShowSuccess(Root, "Default calibration values reset")
	Else
		ImpToast.ShowError(Root, "Could not reset default calibration values")
	End If
End Sub

Private Sub DevSetResetCalibMultLabel_Click
	Dim Worked As Boolean = CalibrationHelper.ResetCalibMultipliers
	If (Worked) Then
		ImpToast.ShowSuccess(Root, "Calibration multiplier values reset")
	Else
		ImpToast.ShowError(Root, "Could not reset calibration multiplier values")
	End If
	
End Sub

Private Sub DevSetCalibMovAvgSizeEditText_FocusChanged (HasFocus As Boolean)
	
End Sub