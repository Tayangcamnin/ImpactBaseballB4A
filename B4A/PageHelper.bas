B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals

	Private PairPage As PairingPage
	Private SessSelPage As SessionSelectionPage
	Private CoachProfPage As CoachProfilePage
	Private AthSelPage As AthleteSelectionPage
	Private AthEditPage As AthleteEditPage
	Private ViewSessPage As ViewSessionPage
	Private MetsPage As MetricsPage
	Private TrndPage As TrendsPage
	Private TrainPage As TrainingPage
	Private DevTestPage As DeviceTestPage
	Private RecSessPage As RecordSessionPage
	Private AbtPage As AboutPage
	Private SetPage As SettingsPage
	Private LogPage As LoginPage
	Private LicPage As LicensePage
	Private CalibPage As CalibratePage
	Private CalibEditPage As CalibrationEditPage
	Private DevModeSetPage As DevModeSettingsPage
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize

End Sub


' Call once so that B4XPages gets a copy of each page that can be
' opened, closed, and pushed and popped on/from the page stack.
Public Sub PreparePages
	
	'Pairing Page
	PairPage.Initialize
	B4XPages.AddPage(PageConsts.PAIRING_PAGE_ID, PairPage)
	
	' make sure session selection page is ready. If user taps View Sessions button,  this is where we go.
	SessSelPage.Initialize
	B4XPages.AddPage(PageConsts.SESSION_SELECTION_PAGE_ID, SessSelPage)

	' make sure coach profile page is ready. If user taps Edit Coach Profile menu item,  this is where we go.
	CoachProfPage.Initialize
	B4XPages.AddPage(PageConsts.COACH_PROFILE_PAGE_ID, CoachProfPage)
	
	' setup athlete selection page
	AthSelPage.Initialize
	B4XPages.AddPage(PageConsts.ATHLETE_SELECTION_PAGE_ID, AthSelPage)

	' setup athlete edit page
	AthEditPage.Initialize
	B4XPages.AddPage(PageConsts.ATHLETE_EDIT_PAGE_ID, AthEditPage)

	' Prepare the view session page
	ViewSessPage.Initialize
	B4XPages.AddPage(PageConsts.VIEW_SESSION_PAGE_ID, ViewSessPage)

	' Prepare the metrics page
	MetsPage.Initialize
	B4XPages.AddPage(PageConsts.METRICS_PAGE_ID, MetsPage)
	
	' Prepare Trends Page
	TrndPage.Initialize
	B4XPages.AddPage(PageConsts.TRENDS_PAGE_ID, TrndPage)
	
	' Prepare Training Page
	TrainPage.Initialize
	B4XPages.AddPage(PageConsts.TRAINING_PAGE_ID, TrainPage)
	
	' Prepare the device test page
	DevTestPage.Initialize
	B4XPages.AddPage(PageConsts.DEVICE_TEST_PAGE_ID, DevTestPage)
	
	' Prepare the record session page
	RecSessPage.Initialize
	B4XPages.AddPage(PageConsts.RECORD_SESSION_PAGE_ID, RecSessPage)
	
	' Prepare the record session page
	AbtPage.Initialize
	B4XPages.AddPage(PageConsts.ABOUT_PAGE_ID, AbtPage)

	' Prepare the record session page
	SetPage.Initialize
	B4XPages.AddPage(PageConsts.SETTINGS_PAGE_ID, SetPage)

	' Prepare the login page
	LogPage.Initialize
	B4XPages.AddPage(PageConsts.LOGIN_PAGE_ID, LogPage)
	
	' prepare the license page
	LicPage.Initialize
	B4XPages.AddPage(PageConsts.LICENSE_PAGE_ID, LicPage)

	' prepare the Calibrate page
	CalibPage.Initialize
	B4XPages.AddPage(PageConsts.CALIBRATE_PAGE_ID, CalibPage)

	' prepare the Calibrate page
	CalibEditPage.Initialize
	B4XPages.AddPage(PageConsts.CALIBRATION_EDIT_PAGE_ID, CalibEditPage)
	
	DevModeSetPage.Initialize
	B4XPages.AddPage(PageConsts.DEV_MODE_SETTINGS_PAGE_ID, DevModeSetPage)
	
End Sub