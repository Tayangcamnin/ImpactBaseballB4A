B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private XUI As XUI 'ignore
		
	Private MenuHelper As PageMenuHelper
	Private PageHasChanged As Boolean
	
	Private SettingsScrollView As B4XView 'ignore
	Private SettingsBigPanel As Panel 'ignore
	Private SettingsSaveButton As Button 'ignore
	
	Private SettingsSessionsLabel As Label 'ignore
	Private SettingsSessionsPanel As Panel 'ignore
	
	Private SettingsExportIncludeVideoLabel As Label 'ignore
	Private SettingsExportIncludeVideoB4XSwitch As B4XSwitch 'ignore
	
	Private SettingsExportAsZipLabel As Label 'ignore
	Private SettingsExportAsZipB4XSwitch As B4XSwitch 'ignore
	
	Private SettingsEnhancedSamplesB4XSwitch As B4XSwitch 'ignore
	Private SettingsEnhancedSamplesLabel As Label 'ignore

	Private SettingsEnhancedMovingAvgLabel As Label 'ignore
	Private SettingsEnhancedMovingAvgB4XSwitch As B4XSwitch 'ignore

	Private SettingsLogPanel As Panel 'ignore
	Private SettingsLogLabel As Label 'ignore
	Private SettingsLogLevelLabel As Label 'ignore
	Private SettingsLogLevelB4XComboBox As B4XComboBox 'ignore
	
	Private SettingsDevicePanel As Panel 'ignore
	Private SettingsDeviceLabel As Label 'ignore
	Private SettingsAllowSkipPairingLabel As Label 'ignore
	Private SettingsAllowSkipPairingB4XSwitch As B4XSwitch 'ignore
	Private SettingsExportLogsLabel As Label 'ignore
	Private SettingsLogEnabledLabel As Label 'ignore
	Private SettingsLogToFileLabel As Label 'ignore
	Private SettingsLogEnabledB4XSwitch As B4XSwitch 'ignore
	Private SettingsLogToFileB4XSwitch As B4XSwitch 'ignore
	
	Private Const SETTINGS_MENU_IMPORT_SETTINGS As String = "Import Settings"
	Private Const SETTINGS_MENU_EXPORT_SETTINGS As String = "Export Settings"
	Private Const SETTINGS_MENU_SET_TO_DEFAULTS As String = "Default Settings"
	
	Public ImportSettingsContentChooser As ContentChooser

	Private SettingsCoreImpactPanel As Panel 'ignore
	Private SettingsEnterLicenseKeyLabel As Label 'ignore
	
	Private SettingsLicenseStatusLabel As Label 'ignore
	
	Private SessionScoreVisualLabel As Label 'ignore
	Private ScoreVisPanel As Panel	'ignore
	Private ScoreUi As ScoreVis
	Private ScoreVariantToSet As Int

	Private SettingsShowScoreScaleLabel As Label            	'ignore
	Private SettingsShowScoreScaleB4XSwitch As B4XSwitch		'ignore
	
	Private SettingsSensorConfigB4XPlusMinus As B4XPlusMinus	'ignore
	Private SettingsSensorConfigVerLabel As Label 				'ignore
	Private SettingsSensorConfigDescriptionLabel As Label		'ignore
	Private SettingsCalibMinMultLabel As Label
	Private SettingsCalibMaxMultLabel As Label
	Private SettingsCalibMinMultEditText As EditText
	Private SettingsCalibMaxMultEditText As EditText
	'Private SettingsUseDefaultCalibLabel As Label
	'Private SettingsUseDefaultCalibB4XSwitch As B4XSwitch		'ignore
	Private SettingsPromptIfNoAthCalibLabel As Label
	Private SettingsPromptIfNoAthCalibB4XSwitch As B4XSwitch	'ignore
	Private SettingsCalibAfterPairLabel As Label 'ignore
	Private SettingsCalibAfterPairB4XSwitch As B4XSwitch 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	ImportSettingsContentChooser.Initialize("ImportSettingsContentChooser")
	Return Me
End Sub

Private Sub SetSensorConfigLongDescription(SensorConfigVer As Int)
	SettingsSensorConfigDescriptionLabel.Text = AppConsts.SENSOR_CONFIG_VER_LONG_DESC(SensorConfigVer)
	If (SensorConfigVer == AppConsts.SENSOR_CONFIG_VERSION_DEFAULT) Then
		SettingsSensorConfigDescriptionLabel.Text = SettingsSensorConfigDescriptionLabel.Text & " (Default)"
	End If
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.SETTINGS_LAYOUT_NAME)

	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.SETTINGS_PAGE_TITLE)

	' setup the scroll view
	Dim TempScrollView As ScrollView = SettingsScrollView
	SettingsBigPanel.RemoveView
	TempScrollView.Panel.AddView(SettingsBigPanel, 0, 0, SettingsScrollView.Width-(AppConsts.DEFAULT_CONTROL_SPACING), SettingsBigPanel.Height)
	SettingsScrollView.Height = 100%y
	SettingsScrollView.ScrollViewContentHeight = SettingsBigPanel.Height

	' setup save button
	Dim SaveButDraw As ColorDrawable
	SaveButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	SettingsSaveButton.Background = SaveButDraw
	UiHelper.HorizCenterAndSetWidthInParent(SettingsSaveButton, 100%x * .70)

	'setup core impact settings panel
	SettingsCoreImpactPanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsCoreImpactPanel)

	'setup Session Settings Panel
	SettingsSessionsPanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsSessionsPanel)

	'setup SettingsLogPanel
	SettingsLogPanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsLogPanel)

	'setup SettingsDevicePanel
	SettingsDevicePanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsDevicePanel)
	
	Dim ExpLogButDraw As ColorDrawable
	ExpLogButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	SettingsExportLogsLabel.Background = ExpLogButDraw
	UiHelper.HorizCenterAndSetWidthInParent(SettingsExportLogsLabel, SettingsLogLevelLabel.Width + SettingsLogLevelB4XComboBox.mBase.Width)
	SettingsExportLogsLabel.TextColor = AppConsts.DEFAULT_BUTTON_TEXT_ARGB

	Dim LicKeyButDraw As ColorDrawable
	LicKeyButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	SettingsEnterLicenseKeyLabel.Background = LicKeyButDraw
	UiHelper.HorizCenterAndSetWidthInParent(SettingsEnterLicenseKeyLabel, SettingsExportLogsLabel.Width)
	SettingsEnterLicenseKeyLabel.TextColor = AppConsts.DEFAULT_BUTTON_TEXT_ARGB

	UiHelper.HorizCenterAndSetWidthInParent(SettingsLicenseStatusLabel, SettingsCoreImpactPanel.Width * 0.95)

	' setup export settings label
	'UiHelper.HorizCenterInParent(SettingsExportLabel)

	' setup log settings label
	'UiHelper.HorizCenterInParent(SettingsLogLabel)

	' Setup logging level combo box
	'Dim ComboDraw As ColorDrawable
	'ComboDraw.Initialize(AppConsts.DEFAULT_COMBO_BG_ARGB, AppConsts.DEFAULT_COMBO_RADIUS) 
	'SettingsLogLevelB4XComboBox.cmbBox.Background = ComboDraw

	UiHelper.HorizCenterTwoInParent(SettingsExportIncludeVideoLabel, SettingsExportIncludeVideoB4XSwitch.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsExportAsZipLabel, SettingsExportAsZipB4XSwitch.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsEnhancedSamplesLabel, SettingsEnhancedSamplesB4XSwitch.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsEnhancedMovingAvgLabel, SettingsEnhancedMovingAvgB4XSwitch.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsLogLevelLabel, SettingsLogLevelB4XComboBox.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsLogEnabledLabel, SettingsLogEnabledB4XSwitch.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsLogToFileLabel, SettingsLogToFileB4XSwitch.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsAllowSkipPairingLabel, SettingsAllowSkipPairingB4XSwitch.mBase)

	' The sensor configuration version	
	SettingsSensorConfigVerLabel.Top = SettingsAllowSkipPairingLabel.Top + SettingsAllowSkipPairingLabel.Height + (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsSensorConfigVerLabel)
	
	SettingsSensorConfigB4XPlusMinus.lblMinus.TextSize = 40
	SettingsSensorConfigB4XPlusMinus.lblMinus.TextColor = Colors.Black
	SettingsSensorConfigB4XPlusMinus.lblPlus.TextSize = 40
	SettingsSensorConfigB4XPlusMinus.lblPlus.TextColor = Colors.Black
	SettingsSensorConfigB4XPlusMinus.mBase.Top = SettingsSensorConfigVerLabel.Top + SettingsSensorConfigVerLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	
	Dim SensorConfigShortDescList As List
	SensorConfigShortDescList.Initialize
	Dim ConfigIndex As Int = 0
	For ConfigIndex = AppConsts.SENSOR_CONFIG_VER_FIRST To AppConsts.SENSOR_CONFIG_VER_LAST
		If (AppConsts.SENSOR_CONFIG_VER_SHOW_IN_UI(ConfigIndex) == False) Then
			Continue
		End If
		SensorConfigShortDescList.Add(AppConsts.SENSOR_CONFIG_VER_SHORT_DESC(ConfigIndex))
	Next
	SettingsSensorConfigB4XPlusMinus.SetStringItems(SensorConfigShortDescList)
	SettingsSensorConfigB4XPlusMinus.SelectedValue = AppConsts.SENSOR_CONFIG_VER_SHORT_DESC(AppConsts.SENSOR_CONFIG_VERSION_DEFAULT)

	SettingsSensorConfigB4XPlusMinus.mBase.Width = 0.9 * SettingsDevicePanel.Width
	SettingsSensorConfigB4XPlusMinus.Base_Resize(0.9 * SettingsDevicePanel.Width, SettingsSensorConfigB4XPlusMinus.mBase.Height)
	UiHelper.HorizCenterInParent(SettingsSensorConfigB4XPlusMinus.mBase)

	' Sensor Config description label
	SettingsSensorConfigDescriptionLabel.Top = SettingsSensorConfigB4XPlusMinus.mBase.Top + SettingsSensorConfigB4XPlusMinus.mBase.Height + 2dip
	SettingsSensorConfigDescriptionLabel.Width = SettingsDevicePanel.Width * 0.9
	UiHelper.HorizCenterInParent(SettingsSensorConfigDescriptionLabel)
	
	
	' Calibration stuff
	SettingsPromptIfNoAthCalibLabel.Top = SettingsSensorConfigDescriptionLabel.Top + SettingsSensorConfigDescriptionLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	SettingsPromptIfNoAthCalibB4XSwitch.mBase.Top = SettingsPromptIfNoAthCalibLabel.Top
	UiHelper.HorizCenterTwoInParent(SettingsPromptIfNoAthCalibLabel, SettingsPromptIfNoAthCalibB4XSwitch.mBase)
	
	SettingsCalibMinMultLabel.Top = SettingsPromptIfNoAthCalibLabel.Top + SettingsPromptIfNoAthCalibLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	SettingsCalibMinMultEditText.Top = SettingsCalibMinMultLabel.Top
	UiHelper.HorizCenterTwoInParent(SettingsCalibMinMultLabel, SettingsCalibMinMultEditText)

	SettingsCalibMaxMultLabel.Top = SettingsCalibMinMultLabel.Top + SettingsCalibMinMultLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	SettingsCalibMaxMultEditText.Top = SettingsCalibMaxMultLabel.Top
	UiHelper.HorizCenterTwoInParent(SettingsCalibMaxMultLabel, SettingsCalibMaxMultEditText)

	SettingsCalibAfterPairLabel.Top = SettingsCalibMaxMultLabel.Top + SettingsCalibMaxMultLabel.Height + (3*AppConsts.DEFAULT_CONTROL_SPACING)
	SettingsCalibAfterPairB4XSwitch.mBase.Top = SettingsCalibAfterPairLabel.Top
	UiHelper.HorizCenterTwoInParent(SettingsCalibAfterPairLabel, SettingsCalibAfterPairB4XSwitch.mBase)

	
	' Populate log level combo box
	Dim LogLevelsList As List
	LogLevelsList.Initialize
	For Each OneLevelName As String In ImpLog.LOG_LEVEL_NAMES
		LogLevelsList.Add(OneLevelName)
	Next
	SettingsLogLevelB4XComboBox.SetItems(LogLevelsList)

	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	' Hiding this label and switch.  For now all sessions will be exported as single zip file.
	SettingsExportAsZipLabel.Visible = False
	SettingsExportAsZipB4XSwitch.mBase.Visible = False
	
	SessionScoreVisualLabel.Top = SettingsEnhancedMovingAvgLabel.Top + SettingsEnhancedMovingAvgLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	ScoreVisPanel.Top = SessionScoreVisualLabel.Top + SessionScoreVisualLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	
	ScoreUi.Initialize(ScoreVisPanel)

	' Show score scale in view sessions
	SettingsShowScoreScaleLabel.Top = ScoreVisPanel.Top + ScoreVisPanel.Height + (3*AppConsts.DEFAULT_CONTROL_SPACING)
	Dim ScaleLabelMidY As Int = SettingsShowScoreScaleLabel.Top + (0.5 * SettingsShowScoreScaleLabel.Height)
	SettingsShowScoreScaleB4XSwitch.mBase.Top = ScaleLabelMidY - (SettingsShowScoreScaleB4XSwitch.mBase.Height / 2.0)
	UiHelper.HorizCenterTwoInParent(SettingsShowScoreScaleLabel, SettingsShowScoreScaleB4XSwitch.mBase)
	
End Sub


' Set the page controls to the values from the app settings
Private Sub SettingsToPage
	PageHasChanged = False
	
	' Session export include video
	SettingsExportIncludeVideoB4XSwitch.Value = AppVars.SettingsGetSessionExportIncludeVideo
	
	' Enhanced Samples
	SettingsEnhancedSamplesB4XSwitch.Value = AppVars.SettingsGetUseEnhancedSamples

	' Enhanced Samples with moving avg
	SettingsEnhancedMovingAvgB4XSwitch.Value = AppVars.SettingsGetUseMovingAvgForEnhancedSamples
	' only enable the moving avg switch when enhanced samples are enabled
	SettingsEnhancedMovingAvgB4XSwitch.Enabled = False ' SettingsEnhancedSamplesB4XSwitch.Value

	' Session Export as zip file
	'SettingsExportAsZipB4XSwitch.Value = AppVars.SettingsGetSessionExportAsZip
	
	' Allow skip pairing
	SettingsAllowSkipPairingB4XSwitch.Value = AppVars.SettingsGetAllowSkipPairing
	
	' Log level
	Dim ItemIndex As Int
	Dim CurLogLevelName As String = ImpLog.GetNameForLogLevel(AppVars.SettingsGetLogLevel)
	For ItemIndex = 0 To SettingsLogLevelB4XComboBox.Size -1
		If (SettingsLogLevelB4XComboBox.GetItem(ItemIndex) == CurLogLevelName) Then
			SettingsLogLevelB4XComboBox.SelectedIndex = ItemIndex
		End If
	Next

	' Logging enabled
	SettingsLogEnabledB4XSwitch.Value = AppVars.SettingsGetLogEnabled

	' Logging to file
	SettingsLogToFileB4XSwitch.Value = AppVars.SettingsGetLogToFile
	
	ScoreVisHelper.SetVisualVariant(AppVars.SettingsGetScoreVisualVariant)
	ScoreUi.SetScore(90, False)
	
	SettingsShowScoreScaleB4XSwitch.Value = AppVars.SettingsGetViewSessionShowScoreScale
	
	' Sensor config
	Dim SensorConfigVer As Int = AppVars.SettingsGetSensorConfigVer
	SettingsSensorConfigB4XPlusMinus.SelectedValue = AppConsts.SENSOR_CONFIG_VER_SHORT_DESC(SensorConfigVer)
	SetSensorConfigLongDescription(SensorConfigVer)
	
	' prompt after pairing if current athlete doesn't have a saved a calibration
	SettingsPromptIfNoAthCalibB4XSwitch.Value = AppVars.SettingsGetPromptIfNoAthleteCalib

	' default calibration Min Multipliers
	Dim MinMult As Double = AppVars.SettingsGetCalibMinMultiplier
	SettingsCalibMinMultEditText.Text = MinMult
	'SettingsCalibMinMultEditText.Enabled = SettingsUseDefaultCalibB4XSwitch.Value
	
	' default calibration Max Multiplier
	Dim MaxMult As Double = AppVars.SettingsGetCalibMaxMultiplier
	SettingsCalibMaxMultEditText.Text = MaxMult
	'SettingsCalibMaxMultEditText.Enabled = SettingsUseDefaultCalibB4XSwitch.Value

	' Do we send calibration data to the core devices immediately after pairing
	SettingsCalibAfterPairB4XSwitch.Value = AppVars.SettingsGetCalibrateAfterPair

End Sub


' Take values from page controls and save them in the settings
Private Sub PageToSettings
	PageHasChanged = False
	
	' Session export include video
	AppVars.SettingsSetSessionExportIncludeVideo(SettingsExportIncludeVideoB4XSwitch.Value)
	
	' use enhanced samples
	AppVars.SettingsSetUseEnhancedSamples(SettingsEnhancedSamplesB4XSwitch.Value)
	
	' use moving avg for enhanced samples
	AppVars.SettingsSetUseMovingAvgForEnhancedSamples(SettingsEnhancedMovingAvgB4XSwitch.Value)
	
	' Session Export as zip file
	'AppVars.SettingsSetSessionExportAsZip(SettingsExportAsZipB4XSwitch.Value)
	
	' Log level
	ImpLog.SetLogLevelByName(SettingsLogLevelB4XComboBox.SelectedItem)
	AppVars.SettingsSetLogLevel(ImpLog.GetCurrentLogLevel)

	' Allow skip pairing step
	AppVars.SettingsSetAllowSkipPairing(SettingsAllowSkipPairingB4XSwitch.Value)
	
	' config
	'Dim ChangedSensorConfig As Boolean = False
	Dim NewSensorConfigVer As Int = GetSensorConfigVerFromPage
	If (NewSensorConfigVer <> -1) Then
		If (AppVars.SettingsGetSensorConfigVer <> NewSensorConfigVer) Then
			AppVars.SettingsSetSensorConfigVer(NewSensorConfigVer)
			SessionHelper.SetSensorConfigForCurrentVersion
			'ChangedSensorConfig = True
		End If
	End If

	' Logging enabled
	AppVars.SettingsSetLogEnabled(SettingsLogEnabledB4XSwitch.Value)

	' Logging to file
	AppVars.SettingsSetLogToFile(SettingsLogToFileB4XSwitch.Value)
	
	ImpLog.LogInfo("SettingsPage, settings saved as follows")
	AppVars.SettingsLog

	' the variant to set is getting saved (Save button pressed) so 
	' now the variant to set is what is in appvars
	ScoreVariantToSet = AppVars.SettingsGetScoreVisualVariant

	AppVars.SettingsSetViewSessionShowScoreScale(SettingsShowScoreScaleB4XSwitch.Value)

	' prompt if not athlete calibration
	AppVars.SettingsSetPromptIfNoAthleteCalib(SettingsPromptIfNoAthCalibB4XSwitch.Value)

	Dim MinMult As Double = SettingsCalibMinMultEditText.Text
	AppVars.SettingsSetCalibMinMultiplier(MinMult)

	Dim MaxMult As Double = SettingsCalibMaxMultEditText.Text
	AppVars.SettingsSetCalibMaxMultiplier(MaxMult)

	' send calibration data to core immediately after pairing
	AppVars.SettingsSetCalibratAfterPair(SettingsCalibAfterPairB4XSwitch.Value)

End Sub


' Returns the currently selected sensor config version from the page or -1 if error
Private Sub GetSensorConfigVerFromPage As Int
	Dim NewConfigVerShortDesc As String = SettingsSensorConfigB4XPlusMinus.SelectedValue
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


' Call like this: 
'    Wait For (ShowWarning(WarnMsg, Title)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ShowWarning(WarnMsg As String, Title As String) As ResumableSub

	Dim WarnMsgBox As Object = XUI.Msgbox2Async(WarnMsg, Title, "OK", "", "", Null)
	Wait For (WarnMsgBox) Msgbox_Result(Result As Int)
'	If (Not(Result == XUI.DialogResponse_POSITIVE)) Then
'		Return False
'	End If
	Return True
End Sub

' Updates the logging settings to enable or disable controls based on if logging is enabled or disabled.
Private Sub UpdatePageLogSettings
	If (SettingsLogEnabledB4XSwitch.Value) Then
		SettingsLogToFileB4XSwitch.Enabled = True
		SettingsLogLevelB4XComboBox.mBase.Enabled = True
		SettingsLogLevelB4XComboBox.cmbBox.Enabled = True
	Else
		SettingsLogToFileB4XSwitch.Enabled = False
		SettingsLogLevelB4XComboBox.mBase.Enabled = False
		SettingsLogLevelB4XComboBox.cmbBox.Enabled = False
	End If
End Sub


' Updates the text field on the page to show the current status of the app's license key
Private Sub UpdateKeyStatus
	SettingsLicenseStatusLabel.Text = ""
	
	Dim CurLicKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ((CurLicKey == Null) Or (Not(CurLicKey.Validate))) Then
		SettingsLicenseStatusLabel.Text = "No valid license key present"
	Else
		SettingsLicenseStatusLabel.Text = CurLicKey.TimeToExpirationForHumans
	End If

End Sub

Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	
	Dim MenuItemList As List 
	MenuItemList.Initialize
	MenuItemList.Add(MenuHelper.MENU_BAR_HOME)
	MenuItemList.Add(SETTINGS_MENU_IMPORT_SETTINGS)
	If (AppVars.SettingsGetDevMode) Then
		MenuItemList.Add(SETTINGS_MENU_EXPORT_SETTINGS)
	End If
	MenuItemList.Add(SETTINGS_MENU_SET_TO_DEFAULTS)
	MenuItemList.Add(MenuHelper.MENU_ABOUT)
	MenuHelper.ChangeItemsFromList(Root, MenuItemList)
	
	' Start by saving the current visual variant
	ScoreVariantToSet = AppVars.SettingsGetScoreVisualVariant
	ScoreUi.SetScore(50, False)
	SettingsToPage
	UpdatePageLogSettings
	
	UpdateKeyStatus
	
End Sub

Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))

	If (PageHasChanged) Then
		ImpLog.LogInfo("SettingsPage, Disappearing while the page values have not been saved")
	End If
	
	AppVars.SettingsSetScoreVisualVariant(ScoreVariantToSet)
	ScoreVisHelper.SetVisualVariant(ScoreVariantToSet)
	
'	If (PageHasChanged) Then
'		PromptAndSaveIfNeeded
'	End If
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		If (Tag == SETTINGS_MENU_IMPORT_SETTINGS) Then
			ImpLog.LogInfo("Importing settings")
			DoImportSettings
		Else If (Tag == SETTINGS_MENU_EXPORT_SETTINGS) Then
			ImpLog.LogInfo("Exporting settings")
			DoExportSettings
		Else If (Tag == SETTINGS_MENU_SET_TO_DEFAULTS) Then
			' This is a restore default settings menu item for a user.
			' the license key and Eula acceptance will not be changed..
			' there is a developer version of restore default that is 
			' on the about page menu and it will reset everything to default
			' including license key and eula
			Dim HoldKey As ImpKey = AppVars.SettingsGetLicenseKey
			Dim HoldEulaAccepted As Boolean = AppVars.SettingsGetEulaAccepted
			AppVars.SettingsToDefaults
			AppVars.SettingsSetLicenseKey(HoldKey)
			AppVars.SettingsSetEulaAccpeted(HoldEulaAccepted)
			SettingsToPage
		Else
			ImpLog.LogError("SettingsPage, Menu item " & Tag & " not handled")
		End If
	End If
End Sub


Private Sub DoExportSettings
	Dim SettingsSaver As Saver
	SettingsSaver.Initialize
	
	Wait For (SettingsSaver.SaveAs(File.OpenInput(AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName), AppVars.GetFileMime, "ImpactBaseballSettings.txt")) Complete (Success As Boolean)
	If (Not(Success)) Then
		ImpToast.ShowError(Root, "Could not export settings")
		ImpLog.LogError("SettingsPage, SaveAs failed for: " & File.Combine(AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName))
		Return
	End If
End Sub

Private Sub DoImportSettings
	' this will bring up the content chooser and when a file is selected the
	' ImportContentChooser_Result sub will be called
	ImportSettingsContentChooser.Show("*/*", "Select Settings File")
	Return
End Sub

' Called after user selects or cancels the file selection from ImportContentChooser
' Dir will be "ContentDir" and FileName will be the uri
Sub ImportSettingsContentChooser_Result (Success As Boolean, Dir As String, FileName As String)

	If Success = True Then
		ImpToast.Show(Root, "Importing Settings")

		' First backup old settings file
		Dim TempDirPath As String = FileHelper.GetTempDirPath
		Dim BackupSettingsFileName As String = "BackupSettingsFile.txt"
		' just in case the temp backup settings file exists from previous import, we'll delete it
		If (File.Exists(TempDirPath, BackupSettingsFileName)) Then
			File.Delete(TempDirPath, BackupSettingsFileName)
		End If
		If (File.Exists(TempDirPath, BackupSettingsFileName)) Then
			ImpLog.LogError("SettingsPage- Could not delete old backup settings file")
			ImpToast.ShowError(Root, "Import Failed")
			Return
		End If
		AppVars.SettingsSave
		File.Copy(AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName, TempDirPath, BackupSettingsFileName)
		If (Not(File.Exists(TempDirPath, BackupSettingsFileName))) Then
			ImpLog.LogError("SettingsPage- Could not backup settings file")
			ImpToast.ShowError(Root, "Import Failed")
			Return
		End If
		
		' Now we have backed up the old settings file.
		' Copy the file chosen by user to replace it.

		Dim Uri As String = FileName
	
  	    ' copy the session to import zip file to local directory so that we can unzip it.
		' ContentDir is the Dir and Uri is the file name
		File.Copy("ContentDir", Uri, AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName)
		If (AppVars.RefreshAppVarsFromFile(False) == False) Then
			' some error reading from the new file, revert to backup file.
			ImpToast.ShowError(Root, "Import Failed")
			ImpLog.LogError("SettingsPage- Import failed.  Missing or invalid file. Reverting to backup settings")
			File.Copy(TempDirPath, BackupSettingsFileName, AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName)
			If (AppVars.RefreshAppVarsFromFile(False) == False) Then
				ImpLog.LogError("SettingsPage- Import failed.  Could not revert to backup settings.  Reverting to default settings.")
				File.Delete(AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName)
				AppVars.RefreshAppVarsFromFile(True)
			End If
		Else
			ImpToast.ShowSuccess(Root, "Import Complete")
		End If
		
		' delete the backup settings file
		File.Delete(TempDirPath, BackupSettingsFileName)
		SettingsToPage
		
	Else
		ImpToast.Show(Root, "No file selected")
	End If
	
End Sub


' Call like this: 
'    Wait For (ShowMessage(MessageForUser, Title)) Complete (Result As Boolean)
' Always returns True
Private Sub ShowMessage(MessageForUser As String, Title As String) As ResumableSub
	Dim UserMsgBox As Object = XUI.Msgbox2Async(MessageForUser, Title, "OK", "", "", Null)
	Wait For (UserMsgBox) Msgbox_Result(Result As Int)
'	If (Not(Result == XUI.DialogResponse_POSITIVE)) Then
'		Return False
'	End If
	Return True
End Sub

Private Sub SettingsSaveButton_Click
	Dim OrigSensorConfigVer As Int = AppVars.SettingsGetSensorConfigVer
	PageToSettings
	If (AppVars.SettingsGetSensorConfigVer <> OrigSensorConfigVer) Then
		' sensor config changed, show warning
		Wait For (ShowMessage("Sensor configuration was changed.  Only garments matching the new configuration can be used and only sessions recorded with the new configuration will be shown.", "Sensor Config Changed")) Complete (Result As Boolean)
	End If
	B4XPages.ClosePage(Me)
End Sub


Private Sub SettingsExportIncludeVideoB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
End Sub

Private Sub SettingsExportAsZipB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
End Sub

Private Sub SettingsLogLevelB4XComboBox_SelectedIndexChanged (Index As Int)
	PageHasChanged = True
End Sub

Private Sub SettingsAllowSkipPairingB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
End Sub

Private Sub SettingsExportLogsLabel_Click

	' make sure we've flushed the log file
	ImpLog.FlushLogFile
	
	If (Not(File.Exists(ImpLog.GetLogDirPath, ImpLog.GetLogFileName))) Then
		Wait For (ShowWarning("No log file exists.  To create a log file, Turn '" & SettingsLogEnabledLabel.Text  &"' on, and turn the '" & _
		                      SettingsLogToFileLabel.Text & "' on", "Warning")) Complete (Result As Boolean)
		Return
	End If
	
	Dim LogSaver As Saver
	LogSaver.Initialize
	
	Wait For (LogSaver.SaveAs(File.OpenInput(ImpLog.GetLogDirPath, ImpLog.GetLogFileName), ImpLog.GetLogFileMime, ImpLog.GetLogFileName)) Complete (Success As Boolean)
	If (Not(Success)) Then
		ImpToast.ShowError(Root, "Could not export log file")
		ImpLog.LogError("SettingsPage, SaveAs failed for: " & File.Combine(ImpLog.GetLogDirPath, ImpLog.GetLogFileName))
		Return
	End If
End Sub

Private Sub SettingsLogToFileB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
End Sub

Private Sub SettingsLogEnabledB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
	UpdatePageLogSettings
	If (Value) Then
		Wait For (ShowWarning("Enabling Logging can affect performance.  You should probably only enable logging to capture log files requested by Core Impact", "Warning")) Complete (Result As Boolean)
	End If
	
	
End Sub


Private Sub SettingsEnhancedSamplesB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
	
	' only enable the moving avg switch when enhanced samples are enabled
	'SettingsEnhancedMovingAvgB4XSwitch.Enabled = Value
End Sub

Private Sub SettingsEnhancedMovingAvgB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
End Sub


Private Sub SettingsEnterLicenseKeyLabel_Click
	ImpLog.LogInfo("License Settings button hit")
	
	B4XPages.ShowPage(PageConsts.LICENSE_PAGE_ID)
	Return
	
End Sub



Private Sub ScoreVisPanel_Click
	Dim CurScoreVisVariant As Int = AppVars.SettingsGetScoreVisualVariant
	CurScoreVisVariant = CurScoreVisVariant + 1
	If (CurScoreVisVariant > AppConsts.SCOREVIS_VARIANT_LAST) Then
		CurScoreVisVariant = AppConsts.SCOREVIS_VARIANT_FIRST
	End If
	AppVars.SettingsSetScoreVisualVariant(CurScoreVisVariant)
	ScoreVisHelper.SetVisualVariant(CurScoreVisVariant)
	ScoreUi.SetScore(90, False)

End Sub


Private Sub SettingsSensorConfigB4XPlusMinus_ValueChanged (Value As Object)
	Dim NewSensorConfigVer As Int = GetSensorConfigVerFromPage
	SetSensorConfigLongDescription(NewSensorConfigVer)
	PageHasChanged = True
End Sub

Private Sub SettingsCalibMinMultEditText_TextChanged (Old As String, New As String)
	If (New.Length == 0) Then
		Return
	End If
	
	Try
		Dim NewToUse As String = New
		If (NewToUse.EndsWith(".")) Then
			NewToUse = NewToUse.SubString2(0, NewToUse.Length-1)
		End If
		Dim TempDouble As Double = New
		ImpLog.LogVerbose("MinMult updated to: " & TempDouble)
	Catch
		Log(LastException)
		SettingsCalibMinMultEditText.Text = Old
		SettingsCalibMinMultEditText.SetSelection(Old.Length, 0)
	End Try
	
End Sub

Private Sub SettingsCalibMaxMultEditText_TextChanged (Old As String, New As String)
	If (New.Length == 0) Then
		Return
	End If
	
	Try
		Dim NewToUse As String = New
		If (NewToUse.EndsWith(".")) Then
			NewToUse = NewToUse.SubString2(0, NewToUse.Length-1)
		End If
		Dim TempDouble As Double = New
		ImpLog.LogVerbose("MaxMult updated to: " & TempDouble)

	Catch
		Log(LastException)
		SettingsCalibMaxMultEditText.Text = Old
		SettingsCalibMaxMultEditText.SetSelection(Old.Length, 0)
	End Try

End Sub

Private Sub SettingsUseDefaultCalibB4XSwitch_ValueChanged (Value As Boolean)
	If (Value) Then
		Wait For (ShowWarning("Enabling default calibration will overwrite the current calibration in any core device that is connected while this setting is enabled.", "Warning")) Complete (Result As Boolean)
	End If

	'SettingsCalibMinMultEditText.Enabled = Value
	'SettingsCalibMaxMultEditText.Enabled = Value
End Sub