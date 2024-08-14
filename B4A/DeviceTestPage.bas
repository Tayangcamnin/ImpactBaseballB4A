B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private DevTestPageRecordButton As Button 'ignore
	Private MenuHelper As PageMenuHelper
	
	Private DevTestPageInstructionsLabel As Label 'ignore
	Private DevTestBackAvatarPanel As Panel 'ignore
	Private DevTestFrontAvatarPanel As Panel 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.DEVICE_TEST_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.DEVICE_TEST_PAGE_TITLE)
	
	' Setup the start test buttons
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	DevTestPageRecordButton.Background = ButDraw
	DevTestPageRecordButton.Height = AppConsts.DEFAULT_BUTTON_HEIGHT

	DevTestFrontAvatarPanel.Top = DevTestPageInstructionsLabel.Top + DevTestPageInstructionsLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	DevTestFrontAvatarPanel.Width = 100%x / 2 - AppConsts.DEFAULT_CONTROL_SPACING
	DevTestFrontAvatarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING

	DevTestBackAvatarPanel.Top = DevTestFrontAvatarPanel.Top
	DevTestBackAvatarPanel.Width = 100%x / 2 - AppConsts.DEFAULT_CONTROL_SPACING
	DevTestBackAvatarPanel.Left = DevTestFrontAvatarPanel.Left + DevTestFrontAvatarPanel.Width

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub DevTestPageRecordButton_Click
	B4XPages.ShowPage(PageConsts.RECORD_SESSION_PAGE_ID)
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

