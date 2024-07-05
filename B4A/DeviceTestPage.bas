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
	
	' NPS TODO: Is there a better place for this page?
	Private RecSessPage As RecordSessionPage
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(Main.DEVICE_TEST_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, Main.DEVICE_TEST_PAGE_TITLE)
	
	' Setup the start test buttons
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(Main.DEFAULT_BUTTON_BG_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	DevTestPageRecordButton.Background = ButDraw
	DevTestPageRecordButton.Height = Main.DEFAULT_BUTTON_HEIGHT
	
	
	' Prepare the record session page
	RecSessPage.Initialize
	B4XPages.AddPage(Main.RECORD_SESSION_PAGE_ID, RecSessPage)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub DevTestPageRecordButton_Click
	B4XPages.ShowPage(Main.RECORD_SESSION_PAGE_ID)
End Sub