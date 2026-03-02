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
	
	Private SettingsSetSessionLengthB4XPlusMinus As B4XPlusMinus 'ignore
	Private SettingsConfigSessionLengthLabel As Label 'ignore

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
	
	Private SettingsPromptIfNoAthCalibLabel As Label
	Private SettingsPromptIfNoAthCalibB4XSwitch As B4XSwitch	'ignore
	
	Private SettingsBiometricPanel As Panel 'ignore
	Private SettingsBiometricAuthenticationLabel As Label 'ignore
	Private SettingsBiometricAuthenticationB4XSwitch As B4XSwitch	'ignore

	Private SettingsLandscapeRecordLabel As Label 'ignore
	Private SettingsLandscapeRecordB4XSwitch1 As B4XSwitch 'ignore
	
	Private SettingsMiscPanel As Panel 'ignore
	Private SettingsAutoCapitalLabel As Label 'ignore
	Private SettingsMiscLabel As Label 'ignore
	Private SettingsAutoCaptialB4XSwitch As B4XSwitch 'ignore
End Sub


'You can add more parameters here.
Public Sub Initialize As Object
	ImportSettingsContentChooser.Initialize("ImportSettingsContentChooser")
	Return Me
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
	'SettingsScrollView.Height = 100%y - SettingsSaveButton.Height - (2*AppConsts.DEFAULT_CONTROL_SPACING)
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

	'setup SettingsBiometricPanel
	SettingsBiometricPanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsBiometricPanel)
	
	'setup SettingsDevicePanel
	SettingsDevicePanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsDevicePanel)
	
	'setup SettingsMiscPanel
	SettingsMiscPanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsMiscPanel)
	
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
	UiHelper.HorizCenterTwoInParent(SettingsLandscapeRecordLabel, SettingsLandscapeRecordB4XSwitch1.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsBiometricAuthenticationLabel, SettingsBiometricAuthenticationB4XSwitch.mBase)
	UiHelper.HorizCenterTwoInParent(SettingsAutoCapitalLabel, SettingsAutoCaptialB4XSwitch.mBase)


	' Calibration stuff
	SettingsPromptIfNoAthCalibLabel.Top = SettingsAllowSkipPairingLabel.Top + SettingsAllowSkipPairingLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	SettingsPromptIfNoAthCalibB4XSwitch.mBase.Top = SettingsPromptIfNoAthCalibLabel.Top
	UiHelper.HorizCenterTwoInParent(SettingsPromptIfNoAthCalibLabel, SettingsPromptIfNoAthCalibB4XSwitch.mBase)
	
	' Populate Recording Length PlusMinus
	SettingsSetSessionLengthB4XPlusMinus.SetStringItems(AppConsts.SESSION_MAX_SECS_LIST)

	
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
	
	SettingsConfigSessionLengthLabel.Top = SettingsLandscapeRecordLabel.Top + SettingsLandscapeRecordLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	SettingsSetSessionLengthB4XPlusMinus.mBase.Top = SettingsConfigSessionLengthLabel.Top + SettingsConfigSessionLengthLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	
	ScoreUi.Initialize(ScoreVisPanel)

	' Show score scale in view sessions
	SettingsShowScoreScaleLabel.Top = ScoreVisPanel.Top + ScoreVisPanel.Height + (3*AppConsts.DEFAULT_CONTROL_SPACING)
	Dim ScaleLabelMidY As Int = SettingsShowScoreScaleLabel.Top + (0.5 * SettingsShowScoreScaleLabel.Height)
	SettingsShowScoreScaleB4XSwitch.mBase.Top = ScaleLabelMidY - (SettingsShowScoreScaleB4XSwitch.mBase.Height / 2.0)
	UiHelper.HorizCenterTwoInParent(SettingsShowScoreScaleLabel, SettingsShowScoreScaleB4XSwitch.mBase)
	
	Dim DeviceSupportedBiometric As String = AuthenticationActivity.Biometric.CanAuthenticate
	If DeviceSupportedBiometric = "SUCCESS" Then
		SettingsBiometricPanel.Visible = True
	Else
		SettingsBiometricPanel.Visible = False
	End If
	
	' Remove these two lines when landscape record support is ready.
'	SettingsLandscapeRecordB4XSwitch1.mBase.Visible = False
'	SettingsLandscapeRecordLabel.Visible = False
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
	
	' Session Length
	Dim SessionLengthVal As Int = AppVars.SettingsGetMaxSessionSeconds
	Dim SessionLengthInitialIndex As Int = 0
	For i = 0 To AppConsts.SESSION_MAX_SECS_VALUES.Length - 1
		If AppConsts.SESSION_MAX_SECS_VALUES(i) = SessionLengthVal Then
			SessionLengthInitialIndex = i
			Exit
		End If
	Next
	SettingsSetSessionLengthB4XPlusMinus.SelectedValue = AppConsts.SESSION_MAX_SECS_LIST(SessionLengthInitialIndex)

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
	
	' prompt after pairing if current athlete doesn't have a saved a calibration
	SettingsPromptIfNoAthCalibB4XSwitch.Value = AppVars.SettingsGetPromptIfNoAthleteCalib
	
	' biometric prompt enable or not
	SettingsBiometricAuthenticationB4XSwitch.Value = AppVars.SettingsGetBiometricEnabled

	' determines if we record sessions in landscape mode.
	SettingsLandscapeRecordB4XSwitch1.Value = AppVars.SettingsGetLandscapeRecordSession
	
	' auto capital enable or not
	SettingsAutoCaptialB4XSwitch.Value = AppVars.SettingsGetAutoCapitalEnabled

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
	
	' Session Length
	Dim SessionSelectedStr As String = SettingsSetSessionLengthB4XPlusMinus.SelectedValue
	Dim FoundIndex As Int = 0
	For i = 0 To AppConsts.SESSION_MAX_SECS_LIST.Length - 1
		If AppConsts.SESSION_MAX_SECS_LIST(i) = SessionSelectedStr Then
			FoundIndex = i
			Exit
		End If
	Next
	Dim SecsToSave As Int = AppConsts.SESSION_MAX_SECS_VALUES(FoundIndex)
	AppVars.SettingsSetMaxSessionSeconds(SecsToSave)
	
	' Session Export as zip file
	'AppVars.SettingsSetSessionExportAsZip(SettingsExportAsZipB4XSwitch.Value)
	
	'
	
	' Log level
	ImpLog.SetLogLevelByName(SettingsLogLevelB4XComboBox.SelectedItem)
	AppVars.SettingsSetLogLevel(ImpLog.GetCurrentLogLevel)

	' Allow skip pairing step
	AppVars.SettingsSetAllowSkipPairing(SettingsAllowSkipPairingB4XSwitch.Value)
	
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
	
	' store the biometric setting
	AppVars.SettingsSetBiometricEnabled(SettingsBiometricAuthenticationB4XSwitch.Value)
	
	' landscape record sessions
	AppVars.SettingsSetLandscapeRecordSession(SettingsLandscapeRecordB4XSwitch1.Value)
	
	' auto capitalization settings
	AppVars.SettingsSetAutoCapitalEnabled(SettingsAutoCaptialB4XSwitch.Value)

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
		MenuItemList.Add(MenuHelper.MENU_BAR_DEV_MODE_SETTINGS)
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


Private Sub SettingsSaveButton_Click
	PageToSettings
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


Private Sub SettingsUseDefaultCalibB4XSwitch_ValueChanged (Value As Boolean)
	If (Value) Then
		Wait For (ShowWarning("Enabling default calibration will overwrite the current calibration in any core device that is connected while this setting is enabled.", "Warning")) Complete (Result As Boolean)
	End If
End Sub

Private Sub SettingsBiometricAuthenticationB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
End Sub


Private Sub SettingsLandscapeRecordB4XSwitch1_ValueChanged (Value As Boolean)
	
End Sub