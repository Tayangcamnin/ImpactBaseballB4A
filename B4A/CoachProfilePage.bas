B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore

	Private MenuHelper As PageMenuHelper

	Private NAME_REG_EX As String = "^[\w\s]*$"
	Private Const FIRST_NAME_MAX_LEN As Int = 30
	Private Const LAST_NAME_MAX_LEN As Int = 30
	Private Const NICKNAME_MAX_LEN As Int = 30
	Private Const PHONE_NUMBER_MAX_LEN As Int = 18   ' long enough for +01 (505) 555-9999
	Private Const EMAIL_MAX_LEN As Int = 50  ' Official email total length is 254 but that seems unnecessarily long
	                                         ' Officially the part before the @ has a max of 64
											 ' Officially the part after the @ has max of 255
	
	Private CoachProfileBigPanel As Panel 'ignore
	
	Private CoachProfileSaveButton As Button 'ignore
	Private CoachProfileRefreshLabel As Label 'ignore
	Private CoachProfileSaveLabel As Label 'ignore
	
	Private CoachProfileFirstNameFloatText As B4XFloatTextField 'ignore
	Private CoachProfileLastNameFloatText As B4XFloatTextField 'ignore
	Private CoachProfileNicknameFloatText As B4XFloatTextField 'ignore
	Private CoachProfileEmailAddrFloatText As B4XFloatTextField 'ignore
	Private CoachProfilePhoneNumberFloatText As B4XFloatTextField 'ignore
	Private CoachProfileOrgIdFloatText As B4XFloatTextField 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	
	Root.LoadLayout(PageConsts.COACH_PROFILE_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	
	B4XPages.SetTitle(Me, PageConsts.COACH_PROFILE_PAGE_TITLE)
	
	'Set main panel to screen width
	CoachProfileBigPanel.Width = 100%X
	Dim MaxWidth As Int = CoachProfileBigPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING*2)

	' setup the save button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	CoachProfileSaveButton.Background = ButDraw
	CoachProfileSaveButton.Width = MaxWidth * 0.75
	CoachProfileSaveButton.Left = (CoachProfileBigPanel.Width / 2.0) - (CoachProfileSaveButton.Width/2.0)

	' Set all edit boxes to big panel width less 2*default spacing  (left and right)
	UiHelper.LimitAllChildViewWidths(CoachProfileBigPanel, MaxWidth)
	
	Dim TempCoach As Coach
	TempCoach.Initialize
	Utilities.CoachCurrentCopyTo(TempCoach)
	CoachToPage(TempCoach)
	
	' Disable the Org ID field its just for display
	CoachProfileOrgIdFloatText.TextField.Enabled = False
	CoachProfileOrgIdFloatText.lblClear.Visible = False
	
	CoachProfileFirstNameFloatText.SmallLabelTextSize = 10
	
	' set the hint colors for all the float edit fields
	'CoachProfileFirstNameFloatText.NonFocusedHintColor = AppConsts.CORE_IMPACT_GREEN_RGB
	'CoachProfileLastNameFloatText.HintColor = AppConsts.CORE_IMPACT_GREEN_RGB
	'CoachProfileNicknameFloatText.HintColor = AppConsts.CORE_IMPACT_GREEN_RGB
	'CoachProfileEmailAddrFloatText.HintColor = AppConsts.CORE_IMPACT_GREEN_RGB
	'CoachProfilePhoneNumberFloatText.HintColor = AppConsts.CORE_IMPACT_GREEN_RGB
	'CoachProfileOrgIdFloatText.HintColor = AppConsts.CORE_IMPACT_GREEN_RGB
	
	SetupRefreshLabel
	SetupSaveLabel
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.


Public Sub SetupRefreshLabel()
	Dim csb As CSBuilder
	csb.Initialize
	
	' refresh
	csb = csb.RelativeSize(2.0).Append("").PopAll
	CoachProfileRefreshLabel.Text = csb
End Sub


Public Sub SetupSaveLabel()
	Dim csb As CSBuilder
	csb.Initialize
	
	' refresh
	csb = csb.RelativeSize(2.0).Append("").PopAll
	CoachProfileSaveLabel.Text = csb
End Sub

' copy source coach instance to the fields on this page
Private Sub CoachToPage(SrcCoach As Coach)
	CoachProfileFirstNameFloatText.Text = SrcCoach.GetFirstName()
	CoachProfileLastNameFloatText.Text = SrcCoach.GetLastName()
	CoachProfileNicknameFloatText.Text = SrcCoach.GetNickName()
	CoachProfileEmailAddrFloatText.Text = SrcCoach.GetEmailAddress()
	CoachProfilePhoneNumberFloatText.Text = SrcCoach.GetPhoneNumber()
	CoachProfileOrgIdFloatText.Text = SrcCoach.GetOrgId()
End Sub

' Copy contents of the page to the destination coach object
Private Sub PageToCoach(DestCoach As Coach)
	DestCoach.SetFirstName(CoachProfileFirstNameFloatText.Text.Trim)
	DestCoach.SetLastName(CoachProfileLastNameFloatText.Text.Trim)
	DestCoach.SetNickName(CoachProfileNicknameFloatText.Text.Trim)
	DestCoach.SetEmailAddress(CoachProfileEmailAddrFloatText.Text.Trim)
	DestCoach.SetPhoneNumber(CoachProfilePhoneNumberFloatText.Text.Trim)
	DestCoach.SetOrgId(CoachProfileOrgIdFloatText.Text.Trim)
End Sub

' Save button clicked, save to persistent storage
Private Sub CoachProfileSaveButton_Click
	DoSave
End Sub


Private Sub DoSave As Boolean
	If (Not(CheckRequiredFieldsForSave)) Then
		Return False
	End If
	
	Dim TempCoach As Coach
	TempCoach.Initialize
	PageToCoach(TempCoach)
	Utilities.CoachCurrentAssignFrom(TempCoach)
	Utilities.CoachCurrentStoreToDb
	ImpToast.ShowSuccess(Root, "Coach Saved")
	B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)
	Return True
End Sub

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	Dim TempCoach As Coach
	TempCoach.Initialize
	Utilities.CoachCurrentCopyTo(TempCoach)
	CoachToPage(TempCoach)
	
	' auto capitalizes text boxes if auto-capitalization in settings is on
	Dim CapFields() As B4XFloatTextField = Array As B4XFloatTextField( _
	CoachProfileFirstNameFloatText, _
	CoachProfileLastNameFloatText, _
	CoachProfileNicknameFloatText)
	UiHelper.SetKeyboardAutoCapitalize(CapFields, AppVars.SettingsGetAutoCapitalEnabled)
End Sub	

Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub


Private Sub CoachProfileRefreshLabel_Click
	Dim TempCoach As Coach
	TempCoach.Initialize
	Utilities.CoachCurrentCopyTo(TempCoach)
	CoachToPage(TempCoach)
End Sub

Private Sub CoachProfileSaveLabel_Click
	DoSave
End Sub

' Verify all the required fields are entered so that the 
' athlete can be saved.  This does not verify the contents of the 
' fields just that they are not empty if required.
' Returns true if required fields are entered, or false if one
' is missing.  If a required field is missing a toast message will 
' pop up to let the user know what is missing.
Private Sub CheckRequiredFieldsForSave As Boolean
	If (CoachProfileFirstNameFloatText.Text.Length < 1) Then
		ImpToast.ShowError(Root, "First Name is required.")
		Return False
	End If
	If (CoachProfileLastNameFloatText.Text.Length < 1) Then
		ImpToast.ShowError(Root, "Last Name is required.")
		Return False
	End If

	' validate phone number
	Dim PhoneText As String = CoachProfilePhoneNumberFloatText.Text.Trim
	If (Not(ImpStr.StrNullOrEmpty(PhoneText))) Then
		Dim PhoneRegEx As String = "^(\+\d{1,2}\s?)?\(?\d{3}\)?[\s.-]?\d{3}[\s.-]?\d{4}$"
		Dim PhoneMatcher As Matcher
		PhoneMatcher = Regex.Matcher(PhoneRegEx, PhoneText)
		If (Not(PhoneMatcher.Find)) Then
			ImpToast.ShowError(Root, "Invalid phone number format")
			Return False
		End If
	End If

	' validate email address
	Dim EmailText As String = CoachProfileEmailAddrFloatText.Text
	If (Not(ImpStr.StrNullOrEmpty(EmailText))) Then
		Dim EmailMatcher As Matcher
		EmailMatcher = Regex.Matcher("^(?i)[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])$", EmailText)
		If (Not(EmailMatcher.Find)) Then
			ImpToast.ShowError(Root, "Invalid Email Address")
			Return False
		End If
	End If
	Return True
End Sub

Private Sub CoachProfileFirstNameFloatText_TextChanged (Old As String, New As String)
	UiHelper.ValidateFloatTextField(CoachProfileFirstNameFloatText, Old, New, 0, _
	                                FIRST_NAME_MAX_LEN, NAME_REG_EX)
End Sub

Private Sub CoachProfileLastNameFloatText_TextChanged (Old As String, New As String)
	UiHelper.ValidateFloatTextField(CoachProfileLastNameFloatText, Old, New, 0, _
	                                LAST_NAME_MAX_LEN, NAME_REG_EX)
End Sub

Private Sub CoachProfileNicknameFloatText_TextChanged (Old As String, New As String)
	UiHelper.ValidateFloatTextField(CoachProfileNicknameFloatText, Old, New, 0, _
	                                NICKNAME_MAX_LEN, NAME_REG_EX)
End Sub

Private Sub CoachProfileEmailAddrFloatText_TextChanged (Old As String, New As String)
	If (New.Length > EMAIL_MAX_LEN) Then
		CoachProfileEmailAddrFloatText.Text = Old
		CoachProfileEmailAddrFloatText.TextField.SetSelection(Old.Length, 0)
	End If
End Sub

Private Sub CoachProfilePhoneNumberFloatText_TextChanged (Old As String, New As String)
	UiHelper.ValidateFloatTextField(CoachProfilePhoneNumberFloatText, Old, New, 0, _
	                                PHONE_NUMBER_MAX_LEN, "^[\d \-\(\)\.\+]*$")
End Sub

Private Sub CoachProfileOrgIdFloatText_TextChanged (Old As String, New As String)
	
End Sub