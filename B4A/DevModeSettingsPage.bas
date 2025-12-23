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
	Private DevSetSensorConfigVerLabel As Label 'ignore
	Private DevSetSensorConfigB4XPlusMinus As B4XPlusMinus 'ignore
	Private DevSetSensorConfigDescriptionLabel As Label 'ignore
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
	
	DevSetSensorConfigB4XPlusMinus.lblMinus.TextSize = 40
	DevSetSensorConfigB4XPlusMinus.lblMinus.TextColor = Colors.Black
	DevSetSensorConfigB4XPlusMinus.lblPlus.TextSize = 40
	DevSetSensorConfigB4XPlusMinus.lblPlus.TextColor = Colors.Black
	
	Dim SensorConfigShortDescList As List
	SensorConfigShortDescList.Initialize
	Dim ConfigIndex As Int = 0
	For ConfigIndex = AppConsts.SENSOR_CONFIG_VER_FIRST To AppConsts.SENSOR_CONFIG_VER_LAST
		If (AppConsts.SENSOR_CONFIG_VER_SHOW_IN_UI(ConfigIndex) == False) Then
			Continue
		End If
		SensorConfigShortDescList.Add(AppConsts.SENSOR_CONFIG_VER_SHORT_DESC(ConfigIndex))
	Next
	DevSetSensorConfigB4XPlusMinus.SetStringItems(SensorConfigShortDescList)
	DevSetSensorConfigB4XPlusMinus.SelectedValue = AppConsts.SENSOR_CONFIG_VER_SHORT_DESC(AppConsts.SENSOR_CONFIG_VERSION_DEFAULT)
	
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
	
	' Sensor config
	Dim SensorConfigVer As Int = AppVars.SettingsGetSensorConfigVer
	DevSetSensorConfigB4XPlusMinus.SelectedValue = AppConsts.SENSOR_CONFIG_VER_SHORT_DESC(SensorConfigVer)
	SetSensorConfigLongDescription(SensorConfigVer)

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
	
	Dim NewSensorConfigVer As Int = GetSensorConfigVerFromPage
	If (NewSensorConfigVer <> -1) Then
		If (AppVars.SettingsGetSensorConfigVer <> NewSensorConfigVer) Then
			AppVars.SettingsSetSensorConfigVer(NewSensorConfigVer)
			SessionHelper.SetSensorConfigForCurrentVersion
		End If
	End If
	
End Sub



Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
			ImpLog.LogError("DevModeSettingsPage - Menu item " & Tag & " not handled")
	End If
End Sub


' Call like this: 
'    Wait For (ShowMessage(MessageForUser, Title)) Complete (Result As Boolean)
' Always returns True
Private Sub ShowMessage(MessageForUser As String, Title As String) As ResumableSub
	Dim UserMsgBox As Object = xui.Msgbox2Async(MessageForUser, Title, "OK", "", "", Null)
	Wait For (UserMsgBox) Msgbox_Result(Result As Int)
	Return True
End Sub

' Handle the save button click by saving the UI state into the app settings
Private Sub DevSetSaveLabel_Click
	
	Dim OrigSensorConfigVer As Int = AppVars.SettingsGetSensorConfigVer
	PageToSettings
	If (AppVars.SettingsGetSensorConfigVer <> OrigSensorConfigVer) Then
		' sensor config changed, show warning
		Wait For (ShowMessage("Sensor configuration was changed.  Only garments matching the new configuration can be used and only sessions recorded with the new configuration will be shown.", "Sensor Config Changed")) Complete (Result As Boolean)
	End If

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

Private Sub SetSensorConfigLongDescription(SensorConfigVer As Int)
	DevSetSensorConfigDescriptionLabel.Text = AppConsts.SENSOR_CONFIG_VER_LONG_DESC(SensorConfigVer)
	If (SensorConfigVer == AppConsts.SENSOR_CONFIG_VERSION_DEFAULT) Then
		DevSetSensorConfigDescriptionLabel.Text = DevSetSensorConfigDescriptionLabel.Text & " (Default)"
	End If
End Sub

Private Sub DevSetSensorConfigB4XPlusMinus_ValueChanged (Value As Object)
	Dim NewSensorConfigVer As Int = GetSensorConfigVerFromPage
	SetSensorConfigLongDescription(NewSensorConfigVer)
End Sub



' Returns the currently selected sensor config version from the page or -1 if error
Private Sub GetSensorConfigVerFromPage As Int
	Dim NewConfigVerShortDesc As String = DevSetSensorConfigB4XPlusMinus.SelectedValue
	For ConfigIndex = AppConsts.SENSOR_CONFIG_VER_FIRST To AppConsts.SENSOR_CONFIG_VER_LAST
		If (NewConfigVerShortDesc == AppConsts.SENSOR_CONFIG_VER_SHORT_DESC(ConfigIndex)) Then
			' this is the short description that was selected in the UI, get the index, it is the config version to use
			Return ConfigIndex
		End If
	Next
	
	' Should really never get here
	ImpLog.LogError("SettingsPage - could not find the sensor config short description")
	Return -1
End Sub


