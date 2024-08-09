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
	DestCoach.SetFirstName(CoachProfileFirstNameFloatText.Text)
	DestCoach.SetLastName(CoachProfileLastNameFloatText.Text)
	DestCoach.SetNickName(CoachProfileNicknameFloatText.Text)
	DestCoach.SetEmailAddress(CoachProfileEmailAddrFloatText.Text)
	DestCoach.SetPhoneNumber(CoachProfilePhoneNumberFloatText.Text)
	DestCoach.SetOrgId(CoachProfileOrgIdFloatText.Text)
End Sub

' Save button clicked, save to persistent storage
Private Sub CoachProfileSaveButton_Click
	DoSave
End Sub


Private Sub DoSave
	Dim TempCoach As Coach
	TempCoach.Initialize
	PageToCoach(TempCoach)
	'PageToCoach(Utilities.GetCurrentCoach)
	Utilities.CoachCurrentAssignFrom(TempCoach)
	Utilities.CoachStoreCurrentToDb
	'xui.MsgboxAsync("Coach Saved.", "Message")
	ToastMessageShow("Coach Saved", False)
	B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)
End Sub

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

Private Sub B4XPage_Appear
	ImpLog.LogInfo("CoachProfilePage B4XPage_Appear")
	Dim TempCoach As Coach
	TempCoach.Initialize
	Utilities.CoachCurrentCopyTo(TempCoach)
	CoachToPage(TempCoach)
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