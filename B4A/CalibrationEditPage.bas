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
	
	' This is an application calibration map as defined in the 
	' CalibrationHelper module
	Private AppCalibMapToEdit As Map
	Private AthIdForSave As String = AppConsts.ATHLETE_INVALID_ID
	Private CallBackObj As Object = Null
	Private CallBackRef As Object = Null
	
	Private CalibEditSaveLabel As Label 	'ignore
	Private CalibEditClv As CustomListView	'ignore
	
	Private CalibEditClvItemPanel As Panel
	Private CalibEditClvItemTitleLabel As Label

	Private CalibEditClvItemMinEditText As EditText
	Private CalibEditClvItemMaxEditText As EditText

	Private CalibEditRevertLabel As Label 'ignore
	Private CalibEditSetMinEditText As EditText 'ignore
	Private CalibEditSetMaxEditText As EditText 'ignore
	Private CalibEditSetMaxLabel As Label 'ignore
	Private CalibEditSetMinLabel As Label 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.CALIBRATION_EDIT_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.CALIBRATION_EDIT_PAGE_TITLE)

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	CallBackObj = Null
	CallBackRef = Null

End Sub


Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	
	CalibEditClv.Clear
	For Each OneMuscleNameId As String In AppCalibMapToEdit.Keys
		Dim OneCalibSensorData As CalibSensorData = AppCalibMapToEdit.Get(OneMuscleNameId)
		Dim OnePanel As Panel = CreateClvItemPanel(OneMuscleNameId, OneCalibSensorData)
		CalibEditClv.Add(OnePanel, OneMuscleNameId)
	Next
	
End Sub

Private Sub CreateClvItemPanel(MuscleNameId As String, CalibData As CalibSensorData) As Panel
	Dim NewItemPanel As B4XView = xui.CreatePanel("")
	Dim ItemWidth As Int = CalibEditClv.GetBase.Width
	Dim ItemHeight As Int = 80dip
	NewItemPanel.SetLayoutAnimated(20, 0, 0, ItemWidth, ItemHeight)
	NewItemPanel.LoadLayout("CalibrationEditClvItemLayout")
	CalibEditClvItemTitleLabel.Text = SessionHelper.MapMuscleNameIdToMuscleDisplayName(MuscleNameId)
	
	CalibEditClvItemMinEditText.Text = CalibData.MinVal
	CalibEditClvItemMaxEditText.Text = CalibData.MaxVal
	
	Return NewItemPanel
	
End Sub

' Call prior to showing this page to setup the app calibration map 
' that will be edited.  This subroutine will make an internal 
' copy of the map or just operate directly on the map passed in
' AppCalibMap is an application calibration map as defined in 
'             the CalibrationHelper module.  
' CopyCalib specifies if the AppCalibMap should be copied or used
'           directly
' SaveToAthId specifies the athlete ID for an athlete that should have the 
'             edited map saved to.  Pass a valid athlete ID or AppConsts.ATHLETE_INVALID_ID
'             if don't want to save to an athlete
Public Sub SetAppCalibMapToEdit(AppCalibMap As Map, CopyCalib As Boolean, SaveToAthId As String)
	CallBackObj = Null
	AthIdForSave = SaveToAthId
	If (AthIdForSave.Length < 1) Then
		AthIdForSave = AppConsts.ATHLETE_INVALID_ID
	End If
	
	If (Not(CopyCalib)) Then
		AppCalibMapToEdit = AppCalibMap
	End If
	
	'If get here then we need to create a copy of the passed map
	If (Not(AppCalibMapToEdit.IsInitialized)) Then
		AppCalibMapToEdit.Initialize
	End If
	
	' now create a complete App Calibration Map
	' that includes all muscles, even muscles not in the passed map.
	' those muscles that weren't in the passed map will get 0.0 values for min/max
	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each OneMuscleNameId As String In MuscleNameIdList
		If (AppCalibMap.ContainsKey(OneMuscleNameId)) Then
			If (CopyCalib) Then
				' we are copying the passed map to our own copy so need to 
				' add it.  if not copying then don't add, its already in there
				Dim OneVal As CalibSensorData = AppCalibMap.Get(OneMuscleNameId)
				AppCalibMapToEdit.Put(OneMuscleNameId, OneVal)
			End If
		Else
			Dim EmptyVal As CalibSensorData = CalibrationHelper.CreateCalibSensorData(0.0, 0.0)
			AppCalibMapToEdit.Put(OneMuscleNameId, EmptyVal)
		End If
	Next
End Sub


Public Sub SetAppCalibMapToEditWithCallback(AppCalibMap As Map, CopyCalib As Boolean, _
	                                        ObjToCallBack As Object, RefObj As Object) 
	SetAppCalibMapToEdit(AppCalibMap, CopyCalib, AppConsts.ATHLETE_INVALID_ID)
	CallBackRef = RefObj
	CallBackObj = ObjToCallBack
End Sub

' Returns a copy of the application calibration map
' that was edited.
Public Sub GetAppCalibMapEdited As Map
	Return AppCalibMapToEdit
End Sub


' updates the calib map to edit with the values from the page
Private Sub PageToCalibMap
	Dim ListIndex As Int
	
	For ListIndex = 0 To CalibEditClv.Size-1
		Dim OnePanel As Panel = CalibEditClv.GetPanel(ListIndex)
		Dim OneMuscleNameId As String = CalibEditClv.GetValue(ListIndex).As(String)
		Dim NewCalibSensorData As CalibSensorData
		NewCalibSensorData.Initialize
		For Each OneChildView As View In OnePanel.GetAllViewsRecursive
			If (OneChildView.Tag == "MinEdit") Then
				' This view is the min edit box for the item
				Dim MinEditBox As EditText = OneChildView
				NewCalibSensorData.MinVal = MinEditBox.Text
			Else If (OneChildView.Tag == "MaxEdit") Then
				' This view is the min edit box for the item
				Dim MaxEditBox As EditText = OneChildView
				NewCalibSensorData.MaxVal = MaxEditBox.Text
			End If
		Next
		AppCalibMapToEdit.Put(OneMuscleNameId, NewCalibSensorData)
	Next
End Sub

' Save label button clicked.
Private Sub CalibEditSaveLabel_Click
	
	' Get the values from the page to the AppCalibMapToEdit.  This
	' effectively "saves" the entered calibration data into the Map
	PageToCalibMap
	
	' If we have an athlete ID to save to then we will also save the 
	' AppCalibMapToEdit to the athlete calibration here.
	Dim SaveRetVal As Boolean = True
	If (AthIdForSave <> AppConsts.ATHLETE_INVALID_ID) Then
		SaveRetVal = DataFactory.GetDataManager.AthleteSaveAppCalibMapForId(AthIdForSave, AppCalibMapToEdit)
		If (Not(SaveRetVal)) Then
			ImpLog.LogError("CalibrationEditPage - Could not save to athlete calibration Map.  AthId: " & AthIdForSave)
			ImpToast.ShowError(Me, "Could not save calibration")
		End If
	End If
	If (CallBackObj <> Null) Then
		DoCallBack
	End If
	If (SaveRetVal) Then
		' The save worked above so now we can
		' close page and go back from whence we came
		B4XPages.ClosePage(Me)
		ImpToast.ShowSuccess(Null, "Saved.")
	End If
End Sub


Private Sub DoCallBack
	CallSubDelayed2(CallBackObj, "CalibEditSave", CallBackRef)
End Sub

Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpLog.LogError("CalibrationEditPage - unexpected menu item: " & Tag)
	End If
End Sub



Private Sub CalibEditRevertLabel_Click
	
End Sub


Private Sub CalibEditSetMinEditText_TextChanged (Old As String, New As String)
	
End Sub

Private Sub CalibEditSetMaxEditText_TextChanged (Old As String, New As String)
	
End Sub

Private Sub CalibEditSetMaxLabel_Click
	
End Sub

Private Sub CalibEditSetMinLabel_Click
	
End Sub