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
	
	Private SettingsScrollView As B4XView 'ignore
	Private SettingsBigPanel As Panel 'ignore
	Private SettingsSaveButton As Button 'ignore
	Private SettingsExportLabel As Label 'ignore
	Private SettingsExportPanel As Panel 'ignore
	Private SettingsExportIncludeVideoLabel As Label 'ignore
	Private SettingsExportIncludeVideoB4XSwitch As B4XSwitch 'ignore
	Private SettingsExportAsZipLabel As Label 'ignore
	Private SettingsExportAsZipB4XSwitch As B4XSwitch 'ignore
	Private SettingsLogPanel As Panel 'ignore
	Private SettingsLogLabel As Label 'ignore
	Private SettingsLogLevelLabel As Label 'ignore
	Private SettingsLogLevelB4XComboBox As B4XComboBox 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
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
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	SettingsSaveButton.Background = ButDraw
	UiHelper.HorizCenterAndSetWidthInParent(SettingsSaveButton, 100%x * .70)
	'SettingsSaveButton.Top = SettingsBigPanel.Height - AppConsts.DEFAULT_CONTROL_SPACING - SettingsSaveButton.Height

	'setup SettingsExportPanel
	SettingsExportPanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsExportPanel)

	'setup SettingsLogPanel
	SettingsLogPanel.Width = SettingsBigPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterInParent(SettingsLogPanel)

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
	UiHelper.HorizCenterTwoInParent(SettingsLogLevelLabel, SettingsLogLevelB4XComboBox.mBase)

	
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub B4XPage_Appear
	ImpLog.LogVerbose("SettingsPage, Appear")
	Dim LogLevelsList As List
	LogLevelsList.Initialize
	
	For Each OneLevelName As String In ImpLog.LOG_LEVEL_NAMES
		LogLevelsList.Add(OneLevelName)
	Next
	
	SettingsLogLevelB4XComboBox.SetItems(LogLevelsList)
End Sub

Sub B4XPage_Disappear
	ImpLog.LogVerbose("SettingsPage, Disappear")
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpLog.LogError("SettingsPage, Menu item " & Tag & " not handled")
	End If
End Sub


Private Sub SettingsSaveButton_Click
	
End Sub


Private Sub SettingsExportIncludeVideoB4XSwitch_ValueChanged (Value As Boolean)
	ToastMessageShow("New val is: " & Value, False)
End Sub

Private Sub SettingsExportAsZipB4XSwitch_ValueChanged (Value As Boolean)
	
End Sub

Private Sub SettingsLogLevelB4XComboBox_SelectedIndexChanged (Index As Int)
	
End Sub