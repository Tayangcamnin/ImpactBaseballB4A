B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private PairingStartTestButton As Button 'ignore
	Private MenuHelper As PageMenuHelper
	
	
	Private PairingLayoutMainPanel As Panel 'ignore
	Private PairingInstructionsLabel As Label 'ignore
	Private PairingDeviceCustomListView As CustomListView 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.PAIRING_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.PAIRING_PAGE_TITLE)
	
	PairingLayoutMainPanel.Width = 100%x
	PairingLayoutMainPanel.Height = 100%y
	
	UiHelper.LimitAllChildViewWidths(PairingLayoutMainPanel, PairingLayoutMainPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING*2))
	UiHelper.HorizCenterAndSetWidthInParent(PairingInstructionsLabel, -1)
	UiHelper.HorizCenterAndSetWidthInParent(PairingDeviceCustomListView.AsView, PairingLayoutMainPanel.Width * 0.75)
	UiHelper.HorizCenterInParent(PairingStartTestButton)
	
	PairingStartTestButton.Top = PairingLayoutMainPanel.Height - _
	                             PairingStartTestButton.Height - AppConsts.DEFAULT_CONTROL_SPACING
								 
		
	' Setup the start test buttons
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	PairingStartTestButton.Background = ButDraw
	PairingStartTestButton.Height = AppConsts.DEFAULT_BUTTON_HEIGHT
	
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub PairingStartTestButton_Click
	B4XPages.ShowPage(PageConsts.DEVICE_TEST_PAGE_ID)
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub