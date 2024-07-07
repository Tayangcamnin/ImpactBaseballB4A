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
	Private AthleteEditB4XImageView As B4XImageView 'ignore
	Private AthleteEditSaveButton As Button 'ignore
	
	Private MenuHelper As PageMenuHelper
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.ATHLETE_EDIT_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	AthleteEditBigPanel.Color = Main.DEFAULT_PAGE_BG_RGB
	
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
	AthleteEditStandardProfilePanel.Width = AthleteEditBigPanel.Width - (2.0*Main.DEFAULT_CONTROL_SPACING) - 5dip
	AthleteEditHandednessPanel.Width = AthleteEditStandardProfilePanel.Width
	EditAthletePositionPanel.Width = AthleteEditStandardProfilePanel.Width
	
	' Center the image view and set its bitmap
	AthleteEditB4XImageView.mBase.Left = (AthleteEditBigPanel.Width/2) - (AthleteEditB4XImageView.mBase.Width/2.0)
	AthleteEditB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, "profiledefaultpic.png", AthleteEditB4XImageView.mBase.Width, AthleteEditB4XImageView.mBase.Height, True)
	
	' setup save button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(Main.DEFAULT_BUTTON_BG_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	AthleteEditSaveButton.Background = ButDraw

	' setup save button
	Dim PanDraw As ColorDrawable
	PanDraw.Initialize(Colors.White, Main.DEFAULT_BUTTON_RADIUS)
	AthleteEditStandardProfilePanel.Background = PanDraw
	
	Dim Pan2Draw As ColorDrawable
	Pan2Draw.Initialize(Colors.White, Main.DEFAULT_BUTTON_RADIUS)
	AthleteEditHandednessPanel.Background = Pan2Draw

	Dim Pan3Draw As ColorDrawable
	Pan3Draw.Initialize(Colors.White, Main.DEFAULT_BUTTON_RADIUS)
	EditAthletePositionPanel.Background = Pan3Draw
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub


