B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private AthleteEditScrollView As B4XView 'ignore
	Private AthleteEditBigPanel As Panel 'ignore
	Private AthleteEditStandardProfilePanel As Panel 'ignore
	Private AthleteEditHandednessPanel As Panel 'ignore
	Private EditAthletePositionPanel As Panel 'ignore
	Private AthleteEditB4XImagePanel As Panel 'ignore
	Private AthleteEditB4XImageView As B4XImageView 'ignore
	Private AthleteEditSaveButton As Button 'ignore
	Private AthleteEditB4XCameraImageView As B4XImageView 'ignore

	Private AthleteEditB4XRemoveImagePanel As Panel 'ignore
	Private AthleteEditB4XRemoveImageView As B4XImageView 'ignore
	
	Private UseDefaultImage As Boolean = False
	
	Private MenuHelper As PageMenuHelper
	Private AthleteToEdit As Athlete
	
	' Different modes in which the page can operate
	Public PAGE_MODE_NEW As Int = 1
	Public PAGE_MODE_EDIT As Int = 2
	Private PAGE_MODE_FIRST As Int = PAGE_MODE_NEW
	Private PAGE_MODE_LAST As Int = PAGE_MODE_EDIT
	Private PAGE_MODE_NOT_SET As Int = PAGE_MODE_FIRST - 1
	
	Private CurPageMode As Int = PAGE_MODE_NOT_SET
	
	Private Const FIRST_NAME_MAX_LEN As Int = 30
	Private Const LAST_NAME_MAX_LEN As Int = 30
	Private Const NICKNAME_MAX_LEN As Int = 30
	
	' Names can be alpha numeric and have spaces
	Private NAME_REG_EX As String = "^[\w\s]*$"
	
	
	Private	SHOW_CALIB_DONE As Int = 1
	Private	SHOW_CALIB_EDIT As Int = 2
	
	
	Private AthleteEditLefthandedB4XRadioButton As B4XRadioButton 'ignore
	Private AthleteEditRighthandedB4XRadioButton As B4XRadioButton 'ignore
	Private EditAthletePitchingB4XRadioButton As B4XRadioButton 'ignore
	Private EditAthleteHittingB4XRadioButton As B4XRadioButton 'ignore
	Private AthleteEditDeleteLabel As Label 'ignore
	Private AthleteEditRefreshLabel As Label 'ignore
	Private AthleteEditSaveLabel As Label 'ignore

	Private AthleteEditNumSessionsLabel As Label 'ignore
	
	Private AthleteEditOrgIdFloatText As B4XFloatTextField 'ignore
	Private AthleteEditIdFloatText As B4XFloatTextField 'ignore
	Private AthleteEditFirstNameFloatText As B4XFloatTextField 'ignore
	Private AthleteEditLastNameFloatText As B4XFloatTextField 'ignore
	Private AthleteEditNicknameFloatText As B4XFloatTextField 'ignore
	
	Private ATHLETE_EDIT_MENU_IMPORT_SESSION As String = "Import Session"
	Private ATHLETE_EDIT_MENU_REINDEX_SESSIONS As String = "Reindex Sessions"
	Public ImportSessionContentChooser As ContentChooser

	Private AthleteEditViewCalibLabel As Label
	Private AthleteEditClearCalibLabel As Label
	
	Private AthCalibMap As Map
	
	Private ProfilePicMediaChooser As MediaChooser
	Private ProfilePicTempResult As MediaChooserResult = Null
	Private CameraRuntimePermission As RuntimePermissions
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	ImportSessionContentChooser.Initialize("ImportSessionContentChooser")
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
		
	'load the layout to Root
	Root.LoadLayout(PageConsts.ATHLETE_EDIT_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	AthleteEditBigPanel.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	
	B4XPages.SetTitle(Me, PageConsts.ATHLETE_EDIT_PAGE_TITLE)
	
	' cast from B4XPanel to ScrollView which we know it is
	Dim TempScrollView As ScrollView = AthleteEditScrollView
	
	Dim TempHeight As Int = AthleteEditBigPanel.Height  
	AthleteEditBigPanel.RemoveView
	TempScrollView.Panel.AddView(AthleteEditBigPanel, 0, 0, AthleteEditScrollView.Width, AthleteEditBigPanel.Height)
	AthleteEditScrollView.Height = 100%y
	AthleteEditScrollView.ScrollViewContentHeight = TempHeight
	
	' Set inner panel widths. 
	' NPS TODO: The extra 5dip is a fudge because the scroll bar on the right takes a few pixels
	AthleteEditStandardProfilePanel.Width = AthleteEditBigPanel.Width - (2.0*AppConsts.DEFAULT_CONTROL_SPACING) - 5dip
	AthleteEditHandednessPanel.Width = AthleteEditStandardProfilePanel.Width
	EditAthletePositionPanel.Width = AthleteEditStandardProfilePanel.Width
	
	UiHelper.LimitAllChildViewWidths(AthleteEditStandardProfilePanel, (AthleteEditStandardProfilePanel.Width - (2.0*AppConsts.DEFAULT_CONTROL_SPACING)))
	
	' Center the image view and set its bitmap
	SetupAthleteImage
	SetupRemoveImageButton
	
	' setup save button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	AthleteEditSaveButton.Background = ButDraw

	' setup save button
	Dim PanDraw As ColorDrawable
	PanDraw.Initialize(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS)
	AthleteEditStandardProfilePanel.Background = PanDraw
	
	Dim Pan2Draw As ColorDrawable
	Pan2Draw.Initialize(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS)
	AthleteEditHandednessPanel.Background = Pan2Draw

	Dim Pan3Draw As ColorDrawable
	Pan3Draw.Initialize(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS)
	EditAthletePositionPanel.Background = Pan3Draw
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	' Disable the Org ID and Athlete ID field its just for display
	AthleteEditOrgIdFloatText.TextField.Enabled = False
	AthleteEditOrgIdFloatText.lblClear.Visible = False
	AthleteEditIdFloatText.TextField.Enabled = False
	AthleteEditIdFloatText.lblClear.Visible = False
	
	UiHelper.SetupRadioButton(AthleteEditLefthandedB4XRadioButton)
	UiHelper.SetupRadioButton(AthleteEditRighthandedB4XRadioButton)
	UiHelper.SetupRadioButton(EditAthletePitchingB4XRadioButton)
	UiHelper.SetupRadioButton(EditAthleteHittingB4XRadioButton)
	
	SetupDeleteLabel
	SetupRefreshLabel
	SetupSaveLabel
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

'---------------------------------------------
' Centers the athlete image panel horizontally
' within its parent container.
'---------------------------------------------
Private Sub SetupAthleteImagePanel
	UiHelper.HorizCenterInParent(AthleteEditB4XImagePanel)
	SetupProfilePicBorder
End Sub

'------------------------------------------------------------
' Positions and initializes the camera overlay icon used
' to change the athlete profile picture.
'
' Behavior:
' - Horizontally offsets the camera icon to the right of
'   the centered profile image.
' - Loads and resizes the default camera button bitmap.
'
' Notes:
' - This overlay is for PROFILE PICTURE editing only.
' - Do NOT use for Avatar (full-body front/back) images.
'------------------------------------------------------------
Private Sub SetupAthleteCameraImage
	UiHelper.HorizCenterInParentWithOffsetAbsolute(AthleteEditB4XCameraImageView.mBase, AthleteEditB4XCameraImageView.mBase.Width/2 + AthleteEditB4XImageView.mBase.Width/4)

	AthleteEditB4XCameraImageView.Bitmap = xui.LoadBitmapResize( _
		File.DirAssets, _
		AppConsts.ASSETS_DEFAULT_PROFILE_CAMERA_BUTTON_FILENAME, _
		AthleteEditB4XCameraImageView.mBase.Width, _
		AthleteEditB4XCameraImageView.mBase.Height, _
		True)
End Sub

Private Sub SetupAthleteHittingImage
	UiHelper.HorizCenterInParent(AthleteEditB4XImageView.mBase)
	AthleteEditB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME, AthleteEditB4XImageView.mBase.Width, AthleteEditB4XImageView.mBase.Height, True)
End Sub

Private Sub SetupAthletePitchingImage
	UiHelper.HorizCenterInParent(AthleteEditB4XImageView.mBase)
	AthleteEditB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME, AthleteEditB4XImageView.mBase.Width, AthleteEditB4XImageView.mBase.Height, True)	
End Sub

Private Sub SetupAthleteGeneralImage
	UiHelper.HorizCenterInParent(AthleteEditB4XImageView.mBase)
	AthleteEditB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_GENERAL_FILENAME, AthleteEditB4XImageView.mBase.Width, AthleteEditB4XImageView.mBase.Height, True)
End Sub

'----------------------------------------------------------
' Centers the custom athlete profile image horizontally
' and loads the avatar image from internal storage.
'----------------------------------------------------------
Private Sub SetupAthleteCustomProfileImage
	UiHelper.HorizCenterInParent(AthleteEditB4XImageView.mBase)
	AthleteEditB4XImageView.Bitmap = Utilities.AthleteCurrentProfilePicBitmap(ProfilePicTempResult)
End Sub

'-----------------------------------------------
' Subroutine : SetupProfilePicBorder
' Purpose    : Configure the profile picture container as a circular image with a border.
' Params     : None
' Returns    : None
' Notes      : - Forces the image panel to be a perfect square (Height = Width)
'              - Applies transparent background + black border + rounded radius
'              - Centers both the panel and image view inside their parent container
'-----------------------------------------------
Private Sub SetupProfilePicBorder
	' Set border radius
	AthleteEditB4XImagePanel.Height = AthleteEditB4XImagePanel.Width
	Dim Radius As Float = AthleteEditB4XImagePanel.Width / 2
	Dim ImagePanelView As B4XView = AthleteEditB4XImagePanel
	ImagePanelView.SetColorAndBorder(xui.Color_Transparent, 3dip, xui.Color_Black, Radius)
End Sub

'-----------------------------------------------------------------
' Handles click on the athlete image panel and shows photo options
' to take a new photo or select one from the gallery.
'-----------------------------------------------------------------
Sub AthleteEditB4XImagePanel_Click
	' Shows a dialog to take a photo or select from gallery
	ShowPhotoOptions
End Sub

'-----------------------------------------------------------------
' Initializes and positions the remove-image button overlay,
' including transparent background and centered layout.
'-----------------------------------------------------------------
Private Sub SetupRemoveImageButton
	Dim transparent As ColorDrawable
	transparent.Initialize(Colors.Transparent, 0)
	AthleteEditB4XRemoveImagePanel.Background = transparent

	UiHelper.HorizCenterInParentWithOffsetAbsolute( _
		AthleteEditB4XRemoveImagePanel, _
		AthleteEditB4XImageView.mBase.Width / 2)

	UiHelper.HorizCenterInParent(AthleteEditB4XRemoveImageView.mBase)

	AthleteEditB4XRemoveImageView.Bitmap = _
		xui.LoadBitmapResize( _
			File.DirAssets, _
			AppConsts.ASSETS_DEFAULT_PROFILE_REMOVE_BUTTON_FILENAME, _
			AthleteEditB4XRemoveImageView.mBase.Width, _
			AthleteEditB4XRemoveImageView.mBase.Height, _
			True)
End Sub

'-----------------------------------------------------------------
' Initializes the athlete image area, including the image panel,
' camera overlay, and current image source selection.
'-----------------------------------------------------------------
Private Sub SetupAthleteImage
	' Set image panel
	SetupAthleteImagePanel
	
	' Set camera image view
	SetupAthleteCameraImage
	
	UpdateAthleteImageSource
End Sub

'-----------------------------------------------------------------
' Updates the athlete image based on the current state:
' - Custom profile picture (if available and not using default)
' - Motion-specific image (hitting or pitching)
' - General default athlete image
' Also controls visibility of the remove-image button.
'-----------------------------------------------------------------
Private Sub UpdateAthleteImageSource
	AthleteEditB4XRemoveImagePanel.Visible = False
	
	If Utilities.AthleteCurrentProfilePicBitmap(ProfilePicTempResult).IsInitialized _
		And UseDefaultImage == False Then

		AthleteEditB4XRemoveImagePanel.Visible = True
		SetupAthleteCustomProfileImage

	Else If (AthleteToEdit.IsMotionHitting) Then
		SetupAthleteHittingImage

	Else If (AthleteToEdit.IsMotionPitching) Then
		SetupAthletePitchingImage

	Else
		SetupAthleteGeneralImage
	End If
End Sub

Public Sub SetupRefreshLabel()
	Dim csb As CSBuilder
	csb.Initialize
	
	' refresh
	csb = csb.RelativeSize(2.0).Append("").PopAll
	
	AthleteEditRefreshLabel.Text = csb
	
End Sub


Public Sub SetupSaveLabel()
	
	Dim csb As CSBuilder
	csb.Initialize
	
	' refresh
	csb = csb.RelativeSize(2.0).Append("").PopAll
	
	AthleteEditSaveLabel.Text = csb
	
End Sub


Public Sub SetupDeleteLabel()
	Dim csb As CSBuilder
	csb.Initialize
	
	' Trash can
	csb = csb.RelativeSize(2.0).Append("").PopAll
		
	AthleteEditDeleteLabel.Text = csb
End Sub


' Sets the page mode for the page.  This should always 
' Returns true if works or false if an invalid page mode was passed
Public Sub SetPageMode(NewPageMode As Int) As Boolean
	If ((NewPageMode < PAGE_MODE_FIRST) Or (NewPageMode > PAGE_MODE_LAST)) Then
		ImpLog.LogError("AthleteEditPage, SetPageMode received invalid page mode: " & NewPageMode)
		Return False
	End If
	CurPageMode = NewPageMode
	
	If (CurPageMode == PAGE_MODE_EDIT) Then
		' editing an existing athlete
		UseDefaultImage = False
		
	Else If (CurPageMode == PAGE_MODE_NEW) Then
		' Creating a new athlete
		UseDefaultImage = True
	End If
	
	Return True
End Sub


Public Sub SetAthleteToEdit(AthToEdit As Athlete)
	If (Not(AthleteToEdit.IsInitialized)) Then
		AthleteToEdit.Initialize
	End If
	AthleteToEdit.AssignFrom(AthToEdit)
	
	ProfilePicTempResult = Null
End Sub

' copy source object instance to the fields on this page
Private Sub AthleteToPage(Src As Athlete)
	AthleteEditOrgIdFloatText.Text = Src.GetOrgId.Trim
	AthleteEditIdFloatText.Text = Src.GetAthleteId.Trim
	AthleteEditFirstNameFloatText.Text = Src.GetFirstName.Trim
	AthleteEditLastNameFloatText.Text = Src.GetLastName.Trim
	AthleteEditNicknameFloatText.Text = Src.GetNickName.Trim
	
	AthleteEditLefthandedB4XRadioButton.Checked = Src.IsLeftHanded
	AthleteEditRighthandedB4XRadioButton.Checked = Src.IsRightHanded
	EditAthletePitchingB4XRadioButton.Checked = Src.IsMotionPitching
	EditAthleteHittingB4XRadioButton.Checked = Src.IsMotionHitting

	Dim DataMgr As DataManager = DataFactory.GetDataManager
	AthCalibMap = DataMgr.AthleteGetAppCalibMapForId(Src.GetAthleteId, False)
	If ((AthCalibMap == Null) Or (Not(AthCalibMap.IsInitialized))) Then
		' No Calibration map for athlete
		UiHelper.LabelButtonEnable(AthleteEditClearCalibLabel, False)
		UiHelper.LabelButtonEnable(AthleteEditViewCalibLabel, False)
	Else
		' is a calibration map
		UiHelper.LabelButtonEnable(AthleteEditClearCalibLabel, True)
		UiHelper.LabelButtonEnable(AthleteEditViewCalibLabel, True)
	End If
	
	SetupAthleteImage
	
End Sub

' Copy contents of the page to the destination object
Private Sub PageToAthlete(Dest As Athlete)
	Dest.SetFirstName(AthleteEditFirstNameFloatText.Text.Trim)
	Dest.SetLastName(AthleteEditLastNameFloatText.Text.Trim)
	Dest.SetNickName(AthleteEditNicknameFloatText.Text.Trim)
	
	If (AthleteEditLefthandedB4XRadioButton.Checked) Then
		Dest.SetLeftHanded()
	Else 
		Dest.SetRightHanded()
	End If

	If (EditAthletePitchingB4XRadioButton.Checked) Then
		Dest.SetMotionPitching()
	Else
		Dest.SetMotionHitting()
	End If

End Sub


Private Sub ClearAllFields()
	AthleteEditOrgIdFloatText.Text = ""
	AthleteEditIdFloatText.Text = ""
	AthleteEditFirstNameFloatText.Text = "First"
	AthleteEditLastNameFloatText.Text = "Last"
	AthleteEditNicknameFloatText.Text = "Nick"
	
	AthleteEditLefthandedB4XRadioButton.Checked = False
	AthleteEditRighthandedB4XRadioButton.Checked = False
	EditAthletePitchingB4XRadioButton.Checked = False
	EditAthleteHittingB4XRadioButton.Checked = False
	
	SetupAthleteGeneralImage
End Sub


' Called after user selects or cancels the file selection from ImportContentChooser
' Dir will be "ContentDir" and FileName will be the uri
Sub ImportSessionContentChooser_Result (Success As Boolean, Dir As String, FileName As String)

	If Success = True Then
		ImpToast.Show(Root, "Preparing Session Import")

		Dim Uri As String = FileName
		Dim TempFileName As String = "TempImportSess.Zip"
		Dim TempDir As String = FileHelper.GetTempDirPath
		
		' a place to temporarily hold the video file after the session has been created but
		' has not yet been placed into the database.
		Dim HoldVidFileDirPath As String = FileHelper.GetTempDirPath

		
		' just in case the temp file exists from previous import, we'll delete it
		If (File.Exists(TempDir, TempFileName)) Then
			File.Delete(TempDir, TempFileName)
		End If
		
		' copy the session to import zip file to local directory so that we can unzip it.
		' ContentDir is the Dir and Uri is the file name
		File.Copy("ContentDir", Uri, TempDir, TempFileName)
		
		' Make sure copy to temp dir worked
		If (Not(File.Exists(TempDir, TempFileName))) Then
			ImpLog.LogError("AthleteEditPage- Import Session - Import failed, could not copy to temp dir.")
			ImpToast.ShowError(Root, "Import failed, could not copy to temp dir.")
			Return
		End If
	
		ImpLog.LogInfo("AthleteEditPage- Chooser Result - Dir: " & Dir & "  Filename: " & FileName)
		ImpLog.LogInfo("AthleteEditPage- Temp Dir: " & TempDir & "  Temp Filename: " & TempFileName)
		
		If ((Not(ImpStr.StrNullOrEmpty(TempDir))) And (Not(ImpStr.StrNullOrEmpty(TempFileName)))) Then
			
			' create a session with no session id or athlete id from the zip file
			Dim ImpSess As Session = SessionHelper.SessionImportFromZip(TempDir, TempFileName, HoldVidFileDirPath)

			If (ImpSess == Null) Then
				ImpLog.LogError("AthleteEditPage- Import Session from zip returned null")
				ImpToast.ShowError(Root, "Import Session failed.")
			Else
				' Add the session to the current athlete (Also the athlete we are editing)
				If (Utilities.SessionAddSessionForCurAthlete(ImpSess)) Then

					' now move the temporarily held video file to the correct spot in the data store for this athlete.
					If (Utilities.SessionSaveVideoFileToDb(ImpSess, HoldVidFileDirPath, ImpSess.GetVideoFileName, True)) Then
						ImpToast.ShowSuccess(Root, "Import Complete")
					Else 
						ImpLog.LogError("AthleteEditPage- Could not save video file to DB during import")
						ImpToast.ShoWError(Root, "Import Session failed.")
					End If
				Else
					ImpLog.LogError("AthleteEditPage- Could not add session during import")
					ImpToast.ShowError(Root, "Import Session video failed.")
				End If
			End If
			
			' clean up the temp file
			File.Delete(TempDir, TempFileName)
			

		Else
			ImpLog.LogInfo("AthleteEditPage- Import Session Failed - Invalid or no import file selected")
			ImpToast.ShowError(Root, "Invalid or no import session file selected")
		End If
	Else
		ImpToast.Show(Root, "No file selected")
	End If
		
End Sub


Private Sub DoImportSession
	
	' this will bring up the content chooser and when a file is selected the
	' ImportContentChooser_Result sub will be called
	ImportSessionContentChooser.Show("application/*", "Select Session Zip file")
	Return

End Sub

Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		
		If (Tag == ATHLETE_EDIT_MENU_IMPORT_SESSION) Then 
			DoImportSession
		Else if (Tag == ATHLETE_EDIT_MENU_REINDEX_SESSIONS) Then
			ImpToast.Show(Root, "Reindexing sessions")
			Utilities.AthleteReindexSessionsById(AthleteToEdit.GetAthleteId)
			ImpToast.ShowSuccess(Root, "Done reindexing sessions")
		End If
	End If
End Sub

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	
	AthleteToPage(AthleteToEdit)
	If (CurPageMode == PAGE_MODE_EDIT) Then
		B4XPages.SetTitle(Me, "Editing Athlete")
	Else If (CurPageMode == PAGE_MODE_NEW) Then
		B4XPages.SetTitle(Me, "Creating New Athlete")
	End If
	
	If (CurPageMode == PAGE_MODE_NEW) Then
		' New athlete mode
		AthleteEditNumSessionsLabel.Text = "Number of Sessions: 0"
		Dim NewMenuOptions() As String = Array As String(MenuHelper.MENU_BAR_HOME, MenuHelper.MENU_ABOUT)
		MenuHelper.ChangeItems(Root, NewMenuOptions)

	Else
		' Editting athlete mode
		AthleteEditNumSessionsLabel.Text = "Number of Sessions: " & Utilities.SessionBriefListGetSizeAll

		If (AppVars.SettingsGetDevMode And CurPageMode == PAGE_MODE_EDIT) Then
			Dim NewMenuOptions() As String = Array As String(MenuHelper.MENU_BAR_HOME, MenuHelper.MENU_ABOUT, ATHLETE_EDIT_MENU_REINDEX_SESSIONS, ATHLETE_EDIT_MENU_IMPORT_SESSION)
			MenuHelper.ChangeItems(Root, NewMenuOptions)
		Else
			Dim NewMenuOptions() As String = Array As String(MenuHelper.MENU_BAR_HOME, MenuHelper.MENU_ABOUT)
			MenuHelper.ChangeItems(Root, NewMenuOptions)
		End If
	End If
	
	' auto capitalizes text boxes if auto-capitalization in settings is on
	Dim CapFields() As B4XFloatTextField = Array As B4XFloatTextField( _
	AthleteEditFirstNameFloatText, _
	AthleteEditLastNameFloatText, _
	AthleteEditNicknameFloatText)
	UiHelper.SetKeyboardAutoCapitalize(CapFields, AppVars.SettingsGetAutoCapitalEnabled)
End Sub


Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
	PageToAthlete(AthleteToEdit)
End Sub



Private Sub AthleteEditSaveButton_Click
	DoSave
End Sub

' Verify all the required fields are entered so that the 
' athlete can be saved.  This does not verify the contents of the 
' fields just that they are not empty if required.
' Returns true if required fields are entered, or false if one
' is missing.  If a required field is missing a toast message will 
' pop up to let the user know what is missing.
Private Sub CheckRequiredFieldsForSave As Boolean
	Dim ErrorList As String = ""
	
	If AthleteEditFirstNameFloatText.Text.Trim.Length < 1 Then ErrorList = ErrorList & "First Name, "
	If AthleteEditLastNameFloatText.Text.Trim.Length < 1 Then ErrorList = ErrorList & "Last Name, "
	
	If ErrorList <> "" Then
		ErrorList = ErrorList.SubString2(0, ErrorList.Length - 2)
		ImpToast.ShowError(Root, "Following fields are blank: " & ErrorList)
		Return False
	End If
	
	If ((Not(AthleteEditLefthandedB4XRadioButton.Checked)) And (Not(AthleteEditRighthandedB4XRadioButton.Checked))) Then
		ImpToast.ShowError(Root, "Must select right or left handed")
		Return False
	End If
	If ((Not(EditAthleteHittingB4XRadioButton.Checked)) And (Not(EditAthletePitchingB4XRadioButton.Checked))) Then
		ImpToast.ShowError(Root, "Must select Hitting or Pitching motion")
		Return False
	End If

	Return True
End Sub

Private Sub DoSave As Boolean
	
	If (Not(CheckRequiredFieldsForSave)) Then
		Return False
	End If
	
	PageToAthlete(AthleteToEdit)
	Utilities.AthleteCurrentAssignFrom(AthleteToEdit)
	
	If (Utilities.AthleteCurrentStoreToDb() == False) Then
		ImpLog.LogError("SaveCurrentAthleteToDb failed")
		xui.MsgboxAsync("Error while saving.", "Error")
	Else
		'Save Avatar by athlete id
		If UseDefaultImage Then
			Utilities.AthleteCurrentDeleteProfilePic
		Else If ProfilePicTempResult <> Null Then
			Utilities.AthleteCurrentSaveProfilePicToDb(ProfilePicTempResult)
		End If
		
		ImpToast.ShowSuccess(Root, "Athlete Saved")
	End If

	B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)

	ClearAllFields
	Return True
End Sub



' Call like this: 
'    Wait For (ConfirmWithUser(Title, ConfirmMsg)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ConfirmWithUser(ConfirmMsg As String, Title As String) As ResumableSub

	Dim ConfirmMsgBox As Object = xui.Msgbox2Async(ConfirmMsg, Title, "Yes", "", "No", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	If (Not(Result == xui.DialogResponse_POSITIVE)) Then
		Return False
	End If
	Return True

End Sub

' The delete icon was clicked.  If we are editing an athlete then we should 
' verify with user and then delete from persistent storage as well as memory 
' and then go back to dashboard.  If we are creating a new athlete then we can 
' just set the page to the athlete to edit and return 
Private Sub AthleteEditDeleteLabel_Click

	If (CurPageMode == PAGE_MODE_NEW) Then
		AthleteToPage(AthleteToEdit)
		Return
	End If
	
	Dim ConfirmMsg As String = "Are you sure you want to permanently delete this athlete"
	Dim Title As String = "Confirm Deletion"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)

	If (Not(Result)) Then
		'ImpToast.Show(Root, "Athlete deletion canceled")
		ImpLog.LogInfo("AthleteEditPage, Athlete deletion canceled")
		Return
	End If

	Utilities.AthleteCurrentDeleteFromDb
	ImpToast.ShowSuccess(Root, "Athlete deleted")
	B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)
	
End Sub

'-----------------------------------------------------------------
' Handles click on the remove-image panel by reverting the athlete
' image to the default and updating the displayed image source.
'-----------------------------------------------------------------
Private Sub AthleteEditB4XRemoveImagePanel_Click
	UseDefaultImage = True
	UpdateAthleteImageSource
End Sub

'-----------------------------------------------------------------
' Displays a dialog allowing the user to choose a photo source
' (Camera or Gallery), then handles the selected action.
'-----------------------------------------------------------------
Private Sub ShowPhotoOptions
	ProfilePicMediaChooser.Initialize(Me, "mc")
	File.MakeDir(File.DirInternal, "shared")

	Dim PhotoOptionMsgBox As Object = xui.Msgbox2Async("Choose the image source.", _
		"Options", "Camera", "Cancel", "Gallary", Null)
	
	Wait For (PhotoOptionMsgBox) Msgbox_Result (Result As Int)
	If Result = xui.DialogResponse_Positive Then
		RequestCameraPermission
	Else If Result = xui.DialogResponse_Negative Then
		OpenGallary
	Else If Result = xui.DialogResponse_Cancel Then
		Log("User clicked Cancel!")
	End If
End Sub

'-----------------------------------------------------------------
' Requests camera permission if not already granted.
' Opens the camera immediately when permission is available.
'-----------------------------------------------------------------
Private Sub RequestCameraPermission
	If CameraRuntimePermission.Check(CameraRuntimePermission.PERMISSION_CAMERA) = False Then
		CameraRuntimePermission.CheckAndRequest(CameraRuntimePermission.PERMISSION_CAMERA)

		Wait For Activity_PermissionResult (Permission As String, Result As Boolean)
		If Result = True Then
			' Permission granted – camera will be opened in PermissionResult
		End If
	Else
		OpenCamera
	End If
End Sub

'-----------------------------------------------------------------
' Receives permission results and handles camera permission outcome.
' Opens the camera when permission is granted, otherwise shows a
' denial message to the user.
'-----------------------------------------------------------------
Sub B4XPage_PermissionResult(Permission As String, Result As Boolean)
	If Permission = CameraRuntimePermission.PERMISSION_CAMERA Then
		If Result Then
			OpenCamera
		Else
			ToastMessageShow("Camera permission denied.", True)
		End If
	End If
End Sub

'-----------------------------------------------------------------
' Opens the device camera to capture a profile image.
' Updates the athlete image when capture is successful.
'-----------------------------------------------------------------
Private Sub OpenCamera
	' Verified method for taking photos
	Wait For (ProfilePicMediaChooser.CaptureImage) Complete (Result As MediaChooserResult)

	If Result.Success Then
		UseDefaultImage = False
		ProfilePicTempResult = Result
		UpdateAthleteImageSource
	End If
End Sub

'-----------------------------------------------------------------
' Opens the image gallery to allow the user to select a profile image.
' Updates the athlete image when selection is successful.
'-----------------------------------------------------------------
Private Sub OpenGallary
	' Verified method for selecting from gallery
	Wait For (ProfilePicMediaChooser.ChooseImage(Root)) Complete (Result As MediaChooserResult)

	If Result.Success Then
		UseDefaultImage = False
		ProfilePicTempResult = Result
		UpdateAthleteImageSource
	End If
End Sub

Private Sub AthleteEditRefreshLabel_Click
	AthleteToPage(AthleteToEdit)
	UseDefaultImage = False
	ProfilePicTempResult = Null
	UpdateAthleteImageSource
	ImpToast.ShowSuccess(Root, "Page refreshed")
End Sub

Private Sub AthleteEditSaveLabel_Click
	DoSave
End Sub

Private Sub AthleteEditFirstNameFloatText_TextChanged (Old As String, New As String)
	UiHelper.ValidateFloatTextField(AthleteEditFirstNameFloatText, Old, New, 0, _
	                                FIRST_NAME_MAX_LEN, NAME_REG_EX)
End Sub

Private Sub AthleteEditLastNameFloatText_TextChanged (Old As String, New As String)
	UiHelper.ValidateFloatTextField(AthleteEditLastNameFloatText, Old, New, 0, _
	                                LAST_NAME_MAX_LEN, NAME_REG_EX)
End Sub

Private Sub AthleteEditNicknameFloatText_TextChanged (Old As String, New As String)
	UiHelper.ValidateFloatTextField(AthleteEditNicknameFloatText, Old, New, 0, _
	                                NICKNAME_MAX_LEN, NAME_REG_EX)
End Sub

Private Sub EditAthletePitchingB4XRadioButton_Checked
	If Not(Utilities.AthleteCurrentProfilePicBitmap(ProfilePicTempResult).IsInitialized) Or UseDefaultImage Then
		SetupAthletePitchingImage
	End If
End Sub

Private Sub EditAthleteHittingB4XRadioButton_Checked
	If Not(Utilities.AthleteCurrentProfilePicBitmap(ProfilePicTempResult).IsInitialized) Or UseDefaultImage Then
		SetupAthleteHittingImage
	End If
End Sub

Private Sub AthleteEditViewCalibLabel_Click

	If (AppVars.SettingsGetDevMode) Then
		ViewCalibWithEdit
	Else
		ViewCalibNoEdit
	End If
	
End Sub

Private Sub AthleteEditClearCalibLabel_Click
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	If (DataMgr.AthleteDeleteAppCalibMapForId(AthleteToEdit.GetAthleteId)) Then
		UiHelper.LabelButtonEnable(AthleteEditClearCalibLabel, False)
		UiHelper.LabelButtonEnable(AthleteEditViewCalibLabel, False)
		AthCalibMap = Null
	End If

End Sub


' Call like this: 
'    Wait For (ShowAppCalibMapNoEdit(Title, AppCalibMap)) Complete (Result As Boolean)
' Result is Always True there is nothing to cancel
Public Sub ShowAppCalibMapNoEdit(TitleStr As String, AppCalibMapToUse As Map) As ResumableSub
	Dim MsgStr As String = CalibrationHelper.CreateCalibDisplayMessage(AppCalibMapToUse, False, True)
	Dim CalibMsgBox As Object = xui.Msgbox2Async(MsgStr, TitleStr, "OK", "", "", Null)
	Wait For (CalibMsgBox) Msgbox_Result(Result As Int)
	Return True
End Sub


' Call like this: 
'    Wait For (ShowAppCalibMapAndAskEdit(Title, AppCalibMap)) Complete (Result As Int)
' Result will be SHOW_CALIB_DONE if the user is done viewing calibration
' Result will be SHOW_CALIB_EDIT if user wants to edit the calibration..
Public Sub ShowAppCalibMapAndAskEdit(TitleStr As String, AppCalibMap As Map) As ResumableSub
	Dim MsgStr As String = CalibrationHelper.CreateCalibDisplayMessage(AppCalibMap, False, True)
	MsgStr = MsgStr & CRLF & CRLF & "Tap Edit to modify the calibration."
	Dim CalibMsgBox As Object = xui.Msgbox2Async(MsgStr, TitleStr, "Done", "", "Edit", Null)
	Wait For (CalibMsgBox) Msgbox_Result(Result As Int)

	If (Result == xui.DialogResponse_Negative) Then
		Return SHOW_CALIB_EDIT
	End If

	Return SHOW_CALIB_DONE
End Sub


' Show the calibration map in a message box with option to edit the map.
' if edit is selected then the calibration edit page will be shown
Private Sub ViewCalibWithEdit
	' Give option to edit calibration in dev mode
	Wait For (ShowAppCalibMapAndAskEdit("Athelete Calibration Map", AthCalibMap)) Complete (Result As Int)
	If (Result == SHOW_CALIB_EDIT) Then
		Dim CalibEdit As CalibrationEditPage = B4XPages.GetPage(PageConsts.CALIBRATION_EDIT_PAGE_ID)
		CalibEdit.SetAppCalibMapToEdit(AthCalibMap, False, AthleteToEdit.GetAthleteId)
		B4XPages.ShowPage(PageConsts.CALIBRATION_EDIT_PAGE_ID)
	End If
End Sub


' Show the calibration map in a message box. No option to edit the map will be available.
Private Sub ViewCalibNoEdit
	' Not in dev mode so don't want to give user option to edit the map
	Wait For (ShowAppCalibMapNoEdit("Athelete Calibration Map", AthCalibMap)) Complete (Result As Boolean)
	
End Sub

