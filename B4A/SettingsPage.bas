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
	Private Const SETTINGS_DELETE_LICENSE_KEY As String = "Delete License Key"
	Private Const SETTINGS_MENU_SET_TO_DEFAULTS As String = "Default Settings"
	
	Public ImportSettingsContentChooser As ContentChooser

	Private SettingsCoreImpactPanel As Panel 'ignore
	Private SettingsEnterLicenseKeyLabel As Label 'ignore
	
	Private LastAttemptLicKeyStr As String = ""

	Private SettingsLicenseStatusLabel As Label 'ignore
	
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
	SettingsEnhancedMovingAvgB4XSwitch.Enabled = SettingsEnhancedSamplesB4XSwitch.Value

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

	' Logging enabled
	AppVars.SettingsSetLogEnabled(SettingsLogEnabledB4XSwitch.Value)

	' Logging to file
	AppVars.SettingsSetLogToFile(SettingsLogToFileB4XSwitch.Value)
	
	ImpLog.LogInfo("SettingsPage, settings saved as follows")
	AppVars.SettingsLog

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

'' Call like this: 
''    Wait For (ConfirmWithUser) Complete (Result As Boolean)
'' If Result is True then user wants to save
'' If Result is False then does not want to save
'Private Sub ConfirmWithUser As ResumableSub
'
'	Dim ConfirmMsgBox As Object = XUI.Msgbox2Async("Would you like to save changes to settings?", "Save Settings?", "Yes", "", "No", Null)
'	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
'	If (Not(Result == XUI.DialogResponse_POSITIVE)) Then
'		Return False
'	End If
'	Return True
'
'End Sub
'
'' Return True if saved or false if not saved
'Private Sub PromptAndSaveIfNeeded As ResumableSub
'	Wait For (ConfirmWithUser) Complete (Result As Boolean)
'	If (Result) Then
'		PageToSettings
'		Return True
'	End If
'	Return False
'End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub UpdateKeyStatus
	SettingsLicenseStatusLabel.Text = ""
	
	Dim CurLicKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ((CurLicKey == Null) Or (Not(CurLicKey.Validate))) Then
		SettingsLicenseStatusLabel.Text = "No valid license key present"
	Else
		SettingsLicenseStatusLabel.Text = CurLicKey.TimeToExpirationForHumans
'		Dim DaysLeft As Long = CurLicKey.DaysToExpiration
'		
'		If (CurLicKey.HasExpired) Then
'			SettingsLicenseStatusLabel.Text = "License key has expired."
'		Else
'			If (DaysLeft < 400) Then
'				SettingsLicenseStatusLabel.Text = "License will expire in " & DaysLeft & " day"
'				If (DaysLeft > 1) Then
'					SettingsLicenseStatusLabel.Text = SettingsLicenseStatusLabel.Text & "s"
'				End If
'			Else
'				SettingsLicenseStatusLabel.Text = "Valid License Key"
'			End If
'		End If
'		SettingsLicenseStatusLabel.Text = "Ticks to expiration: " & CurLicKey.TicksToExpiration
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
		MenuItemList.Add(SETTINGS_DELETE_LICENSE_KEY)
	End If
	MenuItemList.Add(SETTINGS_MENU_SET_TO_DEFAULTS)
	MenuItemList.Add(MenuHelper.MENU_ABOUT)
	MenuHelper.ChangeItemsFromList(Root, MenuItemList)
	
	SettingsToPage
	UpdatePageLogSettings
	
	UpdateKeyStatus
End Sub

Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))

	If (PageHasChanged) Then
		ImpLog.LogInfo("SettingsPage, Disappearing while the page values have not been saved")
	End If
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
			AppVars.SettingsToDefaults
			SettingsToPage
		Else If (Tag == SETTINGS_DELETE_LICENSE_KEY) Then
			AppVars.SettingsDeleteLicenseKey
			UpdateKeyStatus			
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
		ToastMessageShow("Could not export settings", False)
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
		ToastMessageShow("Importing Settings", False)

		' First backup old settings file
		Dim TempDirPath As String = FileHelper.GetTempDirPath
		Dim BackupSettingsFileName As String = "BackupSettingsFile.txt"
		' just in case the temp backup settings file exists from previous import, we'll delete it
		If (File.Exists(TempDirPath, BackupSettingsFileName)) Then
			File.Delete(TempDirPath, BackupSettingsFileName)
		End If
		If (File.Exists(TempDirPath, BackupSettingsFileName)) Then
			ImpLog.LogError("SettingsPage- Could not delete old backup settings file")
			ToastMessageShow("Import Failed", False)
			Return
		End If
		AppVars.SettingsSave
		File.Copy(AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName, TempDirPath, BackupSettingsFileName)
		If (Not(File.Exists(TempDirPath, BackupSettingsFileName))) Then
			ImpLog.LogError("SettingsPage- Could not backup settings file")
			ToastMessageShow("Import Failed", False)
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
			ToastMessageShow("Import Failed", False)
			ImpLog.LogError("SettingsPage- Import failed.  Missing or invalid file. Reverting to backup settings")
			File.Copy(TempDirPath, BackupSettingsFileName, AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName)
			If (AppVars.RefreshAppVarsFromFile(False) == False) Then
				ImpLog.LogError("SettingsPage- Import failed.  Could not revert to backup settings.  Reverting to default settings.")
				File.Delete(AppVars.SettingsGetDirPath, AppVars.SettingsGetFileName)
				AppVars.RefreshAppVarsFromFile(True)
			End If
		Else
			ToastMessageShow("Import Complete", False)
		End If
		
		' delete the backup settings file
		File.Delete(TempDirPath, BackupSettingsFileName)
		SettingsToPage
		
	Else
		ToastMessageShow("No file selected", False)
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
		ToastMessageShow("Could not export log file", False)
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
	SettingsEnhancedMovingAvgB4XSwitch.Enabled = Value
End Sub

Private Sub SettingsEnhancedMovingAvgB4XSwitch_ValueChanged (Value As Boolean)
	PageHasChanged = True
End Sub


Private Sub SettingsEnterLicenseKeyLabel_Click
	ImpLog.LogInfo("Enter License Key button hit")
	
	Dim ImpactIdStr As String = ImpKeyConUtil.GetLocalImpactId
	
	Dim EnterLicenseDialog As B4XDialog
	EnterLicenseDialog.Initialize(Root)
		
	Dim InputTemplate As B4XInputTemplate
	InputTemplate.Initialize
		
	' make the input dialog wider to accomodate a longer session name
	InputTemplate.mBase.Width = 70%x  ' make the dialog 70% of screen width
	InputTemplate.lblTitle.Width = 0.94 * InputTemplate.mBase.Width ' make title 94% of dialog width
	InputTemplate.lblTitle.Left = 0.03 * InputTemplate.mBase.Width  ' make title left edge at 3% of dialog width
		
	' Allow min of 1 char, max of 40 characters where each char is one of Alphanumeric (upper or lower), underscore,
	' space, colon, dash, or period
	'InputTemplate.RegexPattern = "^[abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890\-\+\=\/]{24,27}$"
	'InputTemplate.RegexPattern = "^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789\-]{34}$"
	'InputTemplate.RegexPattern = "^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}\-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}\-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}\-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}\-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}$"
	InputTemplate.RegexPattern = ImpKeyBase32Util.GetLicKeyRegEx(True)
		
	' Find the edittext child view and expand it to be 94% of dialog width and
	' put its left edge at 3% of the width of the dialog to be aligned with title left edge
	For Each ChildView As B4XView In InputTemplate.mBase.GetAllViewsRecursive
		If (ChildView Is EditText) Then
			ChildView.Width = 0.94 * InputTemplate.mBase.Width
			ChildView.Left = 0.03 * InputTemplate.mBase.Width
		End If
	Next

	InputTemplate.lblTitle.Text = "Lic Key (Impact ID: " & ImpactIdStr & ")"
	InputTemplate.Text = LastAttemptLicKeyStr
		
	Wait For (EnterLicenseDialog.ShowTemplate(InputTemplate, "OK", "", "Cancel")) Complete (Result As Int)
	EnterLicenseDialog.Close(Result)
	If (Result == XUI.DialogResponse_Positive) Then
		Dim EnteredLicKeyStr As String = InputTemplate.Text
		LastAttemptLicKeyStr = EnteredLicKeyStr
		ImpLog.LogInfo("License Key Entered was: " & EnteredLicKeyStr)
		'Dim CleanedLicKeyStr As String = CleanLicenseKeyString(EnteredLicKeyStr)
		Dim LicKey As ImpKey
		LicKey.Initialize(EnteredLicKeyStr, ImpactIdStr, AppConsts.APP_MAJOR_VERSION_NUM)
		If (Not(LicKey.Validate)) Then
			ImpLog.LogError("license key not valid: " & EnteredLicKeyStr & "   ->   " & EnteredLicKeyStr)
			ToastMessageShow("Invalid License Key, please try again", True)
		Else
			AppVars.SettingsSetLicenseKey(LicKey)
			ToastMessageShow("License Key updated!", False)
		End If
	Else
		ImpLog.LogInfo("User canceled License Key entry")
	End If
	
	UpdateKeyStatus
	
End Sub


Private Sub CleanLicenseKeyString(EnteredLicKeyStr As String) As String
	Dim CleanedLicKeyStr As String = EnteredLicKeyStr.Replace("-", "")
	Return CleanedLicKeyStr
End Sub
