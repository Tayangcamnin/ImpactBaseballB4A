B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private RecordSessionRecordButton As Button 'ignore
	Private RecordSessionAvitarPanel As Panel 'ignore
	Private RecordSessionStatusPanel As Panel 'ignore
	Private RecordSessionCameraPanel As Panel 'ignore
	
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
	Root.LoadLayout(PageConsts.RECORD_SESSION_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.RECORD_SESSION_PAGE_TITLE)

	' Setup the start recording button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(Colors.RGB(255, 0, 0), 100)
	RecordSessionRecordButton.Background = ButDraw
	RecordSessionRecordButton.Height = Main.DEFAULT_BUTTON_HEIGHT
	
	'Horizontally center the start recording button
	RecordSessionRecordButton.Left = (Root.Width / 2.0) - (RecordSessionRecordButton.Width/2.0)
	
	Dim MainPanelWidth As Int = Root.Width -(RecordSessionCameraPanel.Left*2)
	RecordSessionCameraPanel.Width = MainPanelWidth
	RecordSessionStatusPanel.Width = MainPanelWidth
	RecordSessionAvitarPanel.Width = MainPanelWidth
	
	' Camera panel
	RecordSessionCameraPanel.Height = (Root.Height / 2.0) - (RecordSessionStatusPanel.Height/2.0) - (Main.DEFAULT_CONTROL_SPACING*3) - (RecordSessionRecordButton.Height/2.0)
	
	' Status panel position
	RecordSessionStatusPanel.Top = RecordSessionCameraPanel.Top + RecordSessionCameraPanel.Height + 10dip
	
	'Avitar panel position
	RecordSessionAvitarPanel.Height = RecordSessionCameraPanel.Height
	RecordSessionAvitarPanel.Top = RecordSessionStatusPanel.Top + RecordSessionStatusPanel.Height + 10dip
	
	' Status panel background and round corners
	Dim StatPanelDraw As ColorDrawable
	StatPanelDraw.Initialize(Main.CORE_IMPACT_GREEN_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	RecordSessionStatusPanel.Background = StatPanelDraw
	
	' Camera panel background and round corners
	Dim CamPanelDraw As ColorDrawable
	CamPanelDraw.Initialize(Colors.LightGray, Main.DEFAULT_BUTTON_RADIUS)
	RecordSessionCameraPanel.Background = CamPanelDraw

	' Avitar panel background and round corners
	Dim AviPanelDraw As ColorDrawable
	AviPanelDraw.Initialize(Colors.White, Main.DEFAULT_BUTTON_RADIUS)
	RecordSessionAvitarPanel.Background = AviPanelDraw
	
	' Record button position
	RecordSessionRecordButton.Top = RecordSessionAvitarPanel.Top + RecordSessionAvitarPanel.Height + Main.DEFAULT_CONTROL_SPACING
	RecordSessionRecordButton.Width = RecordSessionRecordButton.Height

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)


End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

Private Sub RecordSessionRecordButton_Click
'	Dim Sess As Session
'	Sess.Initialize
'	Dim TopSampleList As List
'	TopSampleList.Initialize
'	Dim SensorSamp As SensorSampleData
'	SensorSamp.Initialize
'	If (Not(SensorSamp.SensorValList.IsInitialized)) Then
'		SensorSamp.SensorValList.initialize
'	End If
'	SensorSamp.SensorValList.Add(69)
'	TopSampleList.Add(SensorSamp)
'	
'	Sess.SetAllExceptSamples(AppConsts.SESSION_INVALID_ID, "Test Session 1", 1, 2, "NPS", "video.mpg", 1)
'	Sess.SetTopSensorSampleList(TopSampleList)	
	
	Dim Sess As Session = Utilities.SessionCreateRandom(AppConsts.ATHLETE_INVALID_ID, 3)
	Utilities.SessionAddSessionForCurAthlete(Sess)
	ToastMessageShow("Session Saved for Athlete: " & Sess.GetSessionAthleteId  & " Session ID: " & Sess.GetSessionId, False)

End Sub