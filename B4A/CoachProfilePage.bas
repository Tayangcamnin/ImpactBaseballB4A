B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private CoachProfileBigPanel As Panel 'ignore
	Private CoachProfileFirstNameEditText As EditText 'ignore
	Private CoachProfileLastNameEditText As EditText 'ignore
	Private CoachProfileNickname As EditText 'ignore
	Private CoachProfileEmailAddrEditText As EditText 'ignore
	Private CoachProfilePhoneEditText As EditText 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	
	Root.LoadLayout(Main.COACH_PROFILE_LAYOUT_NAME)
	
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, Main.COACH_PROFILE_PAGE_TITLE)
	
	'Set main panel to screen width
	CoachProfileBigPanel.Width = 100%X

	' Set all edit boxes to big panel width less 2*default spacing  (left and right)
	Dim NumViews As Int = CoachProfileBigPanel.NumberOfViews
	'xui.MsgboxAsync("NumViews is " & NumViews, "")
	Dim MaxWidth As Int = CoachProfileBigPanel.Width - (Main.DEFAULT_CONTROL_SPACING*2)
	For Index = 0 To (NumViews -1)
		Dim OneView As View = CoachProfileBigPanel.GetView(Index)
		If (OneView.Width > MaxWidth) Then
			OneView.Width = MaxWidth
		End If
	Next
	'CoachProfileFirstNameEditText.Width = CoachProfileBigPanel.Width - (Main.DEFAULT_CONTROL_SPACING*2)

	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.