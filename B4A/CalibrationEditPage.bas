B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	' Tags that are set for the custom list view editboxes with min/max values
	' these values are set in the designer for the editboxes and used to find 
	' each box and its text
	Private MIN_EDIT_TAG As String = "MinEdit"
	Private MAX_EDIT_TAG As String = "MaxEdit"
	
	Private MenuHelper As PageMenuHelper
	
	' This is an application calibration map as defined in the 
	' CalibrationHelper module
	Private AppCalibMapToEdit As Map
	Private AppCalibMapForRevert As Map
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
	CallBackObj = Null
	CallBackRef = Null
	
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

End Sub


' called when the page appears.  The AppCalibMapToEdit should already be 
' set prior to the page appearing via SetAppCalibMapToEdit or
' SetAppCalibMapToEditWithCallback
Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	
	If ((AppCalibMapToEdit == Null) Or (Not(AppCalibMapToEdit.IsInitialized))) Then
		ImpLog.LogError("CalibrationEditPage appeared before the app calibration map to edit was set")
		Return
	End If

	CalibMapToPage(AppCalibMapToEdit)
	
End Sub


' fill the page UI with the calibration data from an app calibration map
Private Sub CalibMapToPage(CalibMap As Map)
	CalibEditClv.Clear
	For Each OneMuscleNameId As String In CalibMap.Keys
		Dim OneCalibSensorData As CalibSensorData = CalibMap.Get(OneMuscleNameId)
		Dim OnePanel As Panel = CreateClvItemPanel(OneMuscleNameId, OneCalibSensorData)
		CalibEditClv.Add(OnePanel, OneMuscleNameId)
	Next
End Sub


' Creates a single panel for the custom list view
' MuscleNameId is a string that is a muscle name ID per the SessionHelper module
' CalibData is a CalibSensorData intance whose values will be used to populate the
'           min and max edit boxes in the panel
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
'             the CalibrationHelper module.  If any muscles are missing
'             from this map then min and max 0 values will be used.
'             if not copying the map then these 0 values will be added 
'             directly to this map.  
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
	
	If (Not(AppCalibMapForRevert.IsInitialized)) Then
		AppCalibMapForRevert.Initialize
	End If
	AppCalibMapForRevert.Clear
	
	' now create a complete App Calibration Map
	' that includes all muscles, even muscles not in the passed map.
	' those muscles that weren't in the passed map will get 0.0 values for min/max
	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each OneMuscleNameId As String In MuscleNameIdList
		If (AppCalibMap.ContainsKey(OneMuscleNameId)) Then
			' we have this muscle in the passed map
			If (CopyCalib) Then
				' we are copying the passed map to our own copy so need to 
				' add it.  if not copying then don't add, its already in there
				Dim OneVal As CalibSensorData = AppCalibMap.Get(OneMuscleNameId)
				AppCalibMapToEdit.Put(OneMuscleNameId, OneVal)
			End If
		Else
			' this muscle was not in the passed map, we need to create an entry for it
			Dim EmptyVal As CalibSensorData = CalibrationHelper.CreateCalibSensorData(0.0, 0.0)
			AppCalibMapToEdit.Put(OneMuscleNameId, EmptyVal)
		End If
		
		' At this point AppCalibMapToEdit should have a value for the muscle ID
		
		' Make a copy of the value for this muscle ID and save it in the revert map
		Dim JustAdded As CalibSensorData = AppCalibMapToEdit.Get(OneMuscleNameId)
		Dim ForRevert As CalibSensorData = CalibrationHelper.CreateCalibSensorData(JustAdded.MinVal, JustAdded.MaxVal)
		AppCalibMapForRevert.Put(OneMuscleNameId, ForRevert)
	Next
End Sub


' Set the app calibration map to be edited and also save an object with a callback
' subroutine to call when the save button is clicked.
' AppCalibMap is an application calibration map as defined in 
'             the CalibrationHelper module that will be edited by this page 
' CopyCalib specifies if the AppCalibMap should be copied or used
'           directly
' ObjToCallback is an object that must contain a subroutine defined as follows
'               Public Sub CalibEdit_Save(RefObj As Object)
' RefObj is any object.  It will be passed to the callback CalibEdit_Save Callback
'        when the save button is clicked and can be used however the caller likes
Public Sub SetAppCalibMapToEditWithCallback(AppCalibMap As Map, CopyCalib As Boolean, _
	                                        ObjToCallback As Object, RefObj As Object) 
	SetAppCalibMapToEdit(AppCalibMap, CopyCalib, AppConsts.ATHLETE_INVALID_ID)
	CallBackRef = RefObj
	CallBackObj = ObjToCallback
End Sub

' Returns a copy of the application calibration map
' that was edited.
Public Sub GetAppCalibMapEdited As Map
	Return AppCalibMapToEdit
End Sub


' updates the AppCalibMapToEdit with the values from the page
Private Sub PageToCalibMap
	Dim ListIndex As Int
	
	For ListIndex = 0 To CalibEditClv.Size-1
		Dim OnePanel As Panel = CalibEditClv.GetPanel(ListIndex)
		Dim OneMuscleNameId As String = CalibEditClv.GetValue(ListIndex).As(String)
		Dim NewCalibSensorData As CalibSensorData
		NewCalibSensorData.Initialize
		For Each OneChildView As View In OnePanel.GetAllViewsRecursive
			If (OneChildView.Tag == MIN_EDIT_TAG) Then
				' This view is the min edit box for the item
				Dim MinEditBox As EditText = OneChildView
				NewCalibSensorData.MinVal = MinEditBox.Text
			Else If (OneChildView.Tag == MAX_EDIT_TAG) Then
				' This view is the min edit box for the item
				Dim MaxEditBox As EditText = OneChildView
				NewCalibSensorData.MaxVal = MaxEditBox.Text
			End If
		Next
		AppCalibMapToEdit.Put(OneMuscleNameId, NewCalibSensorData)
	Next
End Sub



Private Sub GetMinEditTextFromClvItemPanel(ClvItemPanel As Panel) As EditText
	Return GetTaggedEditTextFromClvItemPanel(ClvItemPanel, MIN_EDIT_TAG)
End Sub

Private Sub GetMaxEditTextFromClvItemPanel(ClvItemPanel As Panel) As EditText
	Return GetTaggedEditTextFromClvItemPanel(ClvItemPanel, MAX_EDIT_TAG)
End Sub

Private Sub GetTaggedEditTextFromClvItemPanel(ClvItemPanel As Panel, TagToFind As String) As EditText
	Dim MinEditBox As EditText = Null
	For Each OneChildView As View In ClvItemPanel.GetAllViewsRecursive
		If (OneChildView.Tag == TagToFind) Then
			' This view is the min edit box for the item
			MinEditBox = OneChildView
			Exit
		End If			
	Next
	Return MinEditBox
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
	
	DoCallBackIfNeeded
	
	If (SaveRetVal) Then
		' The save worked above so now we can
		' close page and go back from whence we came
		B4XPages.ClosePage(Me)
		ImpToast.ShowSuccess(Null, "Saved.")
	End If
End Sub


' If CallBackObj is not null will call a function named CalibEdit_Save on it.
Private Sub DoCallBackIfNeeded
	If (CallBackObj == Null) Then
		Return
	End If

	Dim WaitStart As Long = DateTime.Now
	Dim TimeOut As Boolean = False
	Dim TIME_OUT_MS As Long = 750
	Do While (IsPaused(CallBackObj))
		If ((DateTime.Now - WaitStart) > TIME_OUT_MS) Then
			TimeOut = True
			Exit
		End If
	Loop

	If (TimeOut) Then
		ImpLog.LogError("CalibrationEditPage Timed out waiting for callback obj to unpause")
		CallSubDelayed2(CallBackObj, "CalibEdit_Save", CallBackRef)
	Else
		CallSub2(CallBackObj, "CalibEdit_Save", CallBackRef)
	End If
End Sub


Private Sub SetAllMax(NewMax As Float)
	For ListIndex = 0 To CalibEditClv.Size-1
		Dim OnePanel As Panel = CalibEditClv.GetPanel(ListIndex)
		Dim OneMaxEditBox As EditText = GetMaxEditTextFromClvItemPanel(OnePanel)
		OneMaxEditBox.Text = NewMax
	Next
End Sub


Private Sub SetAllMin(NewMin As Float)
	For ListIndex = 0 To CalibEditClv.Size-1
		Dim OnePanel As Panel = CalibEditClv.GetPanel(ListIndex)
		Dim OneMinEditBox As EditText = GetMinEditTextFromClvItemPanel(OnePanel)
		OneMinEditBox.Text = NewMin
	Next
End Sub


Private Sub UpdateMinMaxFromMap(AppCalibMapForUpdate As Map)

	For ListIndex = 0 To CalibEditClv.Size-1
		Dim OnePanel As Panel = CalibEditClv.GetPanel(ListIndex)
		Dim OneMuscleNameId As String = CalibEditClv.GetValue(ListIndex).As(String)
		Dim OneCalibSensorData As CalibSensorData = AppCalibMapForUpdate.Get(OneMuscleNameId)
		If (OneCalibSensorData <> Null) Then
			' the map passed does have this muscle id in it.
			
			' Set the min edit box for this list item to value from map
			Dim OneMinEditBox As EditText = GetMinEditTextFromClvItemPanel(OnePanel)
			OneMinEditBox.Text = OneCalibSensorData.MinVal
			
			' Set the max edit box for this list item to value from map
			Dim OneMaxEditBox As EditText = GetMaxEditTextFromClvItemPanel(OnePanel)
			OneMaxEditBox.Text = OneCalibSensorData.MaxVal
			
		End If
	Next
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpLog.LogError("CalibrationEditPage - unexpected menu item: " & Tag)
	End If
End Sub


' Handle Revert button/label click
Private Sub CalibEditRevertLabel_Click
	UpdateMinMaxFromMap(AppCalibMapForRevert)
End Sub


Private Sub CalibEditSetMinEditText_TextChanged (Old As String, New As String)
	
End Sub


Private Sub CalibEditSetMaxEditText_TextChanged (Old As String, New As String)
	
End Sub


' handle set max button/label click
Private Sub CalibEditSetMaxLabel_Click
	Dim MaxToSet As Double = CalibEditSetMaxEditText.Text
	SetAllMax(MaxToSet)
End Sub


' Handle set min button/label click
Private Sub CalibEditSetMinLabel_Click
	Dim MinToSet As Double = CalibEditSetMinEditText.Text
	SetAllMin(MinToSet)
End Sub