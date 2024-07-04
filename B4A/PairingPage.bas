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
	
	' NPS TODO: Is there a better place for this page?
	Private DevTestPage As DeviceTestPage
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(Main.PAIRING_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, Main.PAIRING_PAGE_TITLE)
	
	' Setup the start test buttons
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(Main.DEFAULT_BUTTON_BG_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	PairingStartTestButton.Background = ButDraw
	PairingStartTestButton.Height = Main.DEFAULT_BUTTON_HEIGHT
	
	
	' Prepare the device test page
	DevTestPage.Initialize
	B4XPages.AddPage(Main.DEVICE_TEST_PAGE_ID, DevTestPage)

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub PairingStartTestButton_Click
	B4XPages.ShowPage(Main.DEVICE_TEST_PAGE_ID)
End Sub