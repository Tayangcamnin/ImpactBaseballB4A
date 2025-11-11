B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private DevSetSaveButton As Button 'ignore
	Private DevSetScrollView As B4XView 'ignore
	Private DevSetBigPanel As Panel 'ignore
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1

	'load the layout to Root
	Root.LoadLayout(PageConsts.DEV_MODE_SETTINGS_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.DEV_MODE_SETTINGS_PAGE_TITLE)
	
	' setup the scroll view
	Dim TempScrollView As ScrollView = DevSetScrollView
	DevSetBigPanel.RemoveView
	TempScrollView.Panel.AddView(DevSetBigPanel, 0, 0, DevSetScrollView.Width-(AppConsts.DEFAULT_CONTROL_SPACING), DevSetBigPanel.Height)
	DevSetScrollView.Height = 100%y
	DevSetScrollView.ScrollViewContentHeight = DevSetBigPanel.Height

	
	' setup save button
	Dim SaveButDraw As ColorDrawable
	SaveButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	DevSetSaveButton.Background = SaveButDraw
	'UiHelper.HorizCenterAndSetWidthInParent(DevSetSaveButton, 100%x * .70)

	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub DevSetSaveButton_Click
	B4XPages.ClosePage(Me)
End Sub