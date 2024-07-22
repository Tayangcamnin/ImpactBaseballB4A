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
	Private CoachProfileFirstNameEditText As EditText 'ignore
	Private CoachProfileLastNameEditText As EditText 'ignore
	Private CoachProfileNickname As EditText 'ignore
	Private CoachProfileEmailAddrEditText As EditText 'ignore
	Private CoachProfilePhoneEditText As EditText 'ignore
	Private CoachProfileSaveButton As Button 'ignore
	Private CoachProfileOrgIdEditText As EditText 'ignore
	Private CoachProfileRefreshLabel As Label 'ignore
	Private CoachProfileSaveLabel As Label 'ignore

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
	Dim NumViews As Int = CoachProfileBigPanel.NumberOfViews
	For Index = 0 To (NumViews -1)
		Dim OneView As View = CoachProfileBigPanel.GetView(Index)
		If (OneView.Width > MaxWidth) Then
			OneView.Width = MaxWidth
		End If
	Next
	
	Dim TempCoach As Coach
	TempCoach.Initialize
	Utilities.CoachCurrentCopyTo(TempCoach)
	CoachToPage(TempCoach)
	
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
	CoachProfileFirstNameEditText.Text = SrcCoach.GetFirstName()
	CoachProfileLastNameEditText.Text = SrcCoach.GetLastName()
	CoachProfileNickname.Text = SrcCoach.GetNickName()	
	CoachProfileEmailAddrEditText.Text = SrcCoach.GetEmailAddress()
	CoachProfilePhoneEditText.Text = SrcCoach.GetPhoneNumber()
	CoachProfileOrgIdEditText.Text = SrcCoach.GetOrgId()
End Sub

' Copy contents of the page to the destination coach object
Private Sub PageToCoach(DestCoach As Coach)
	DestCoach.SetFirstName(CoachProfileFirstNameEditText.Text)
	DestCoach.SetLastName(CoachProfileLastNameEditText.Text)
	DestCoach.SetNickName(CoachProfileNickname.Text)
	DestCoach.SetEmailAddress(CoachProfileEmailAddrEditText.Text)
	DestCoach.SetPhoneNumber(CoachProfilePhoneEditText.Text)
	DestCoach.SetOrgId(CoachProfileOrgIdEditText.Text)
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