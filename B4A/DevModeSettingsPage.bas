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
	
	' Edit calibration multiplier button setup
	UiHelper.LabelButtonEnable(DevSetEditCalibMultLabel, True)
	
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
			ImpLog.LogError("DevModeSettingsPage - Menu item " & Tag & " not handled")
	End If
End Sub


Private Sub DevSetSaveLabel_Click
	'CalibrationHelper.SaveDefaultAppCalibMap(DefaultAppCalibMap)
	'CalibrationHelper.SaveMultAppCalibMap(MultAppCalibMap)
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
Public Sub CalibEditSave(RefObj As Object)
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
		ImpLog.LogError("DevModeSettingPage - Unexpected reference object in CalibEditSave")

	End If
End Sub