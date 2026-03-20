B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	
	Public Const PAIRING_PAGE_ID As String = "PairingPage"         ' use for AddPage, ShowPage etc.
	Public Const PAIRING_LAYOUT_NAME As String = "PairingLayout"   ' use for LoadLayout
	Public Const PAIRING_PAGE_TITLE As String = "Device Pairing"   ' use for SetTitle
	
	'Device Test Page Globals
	Public DEVICE_TEST_PAGE_ID As String = "DeviceTestPage"         ' use for AddPage, ShowPage etc
	Public DEVICE_TEST_LAYOUT_NAME As String = "DeviceTestLayout"   ' use for LoadLayout
	Public DEVICE_TEST_PAGE_TITLE As String = "Device Testing"      ' use for SetTitle

	'Record Session Page Globals
	Public RECORD_SESSION_PAGE_ID As String = "RecordSessionPage"        ' use for AddPage, ShowPage etc
	Public RECORD_SESSION_LAYOUT_NAME As String = "RecordSessionLayout"  ' use for LoadLayout
	Public RECORD_SESSION_LANDSCAPE_LAYOUT_NAME As String = "RecordSessionLandscapeLayout"  ' layout for landscape record session
	Public RECORD_SESSION_PAGE_TITLE As String = "Record Session"        ' use for SetTitle

	'Session Selection Page Globals
	Public SESSION_SELECTION_PAGE_ID As String = "SessionSelectionPage"         ' use for AddPage, ShowPage etc
	Public SESSION_SELECTION_LAYOUT_NAME As String = "SessionSelectionLayout"   ' use for LoadLayout
	Public SESSION_SELECTION_PAGE_TITLE As String = "Select Session"      		' use for SetTitle

	'View Session Page Globals
	Public VIEW_SESSION_PAGE_ID As String = "ViewSessionPage"         ' use for AddPage, ShowPage etc
	Public VIEW_SESSION_LAYOUT_NAME As String = "ViewSessionLayout"   ' use for LoadLayout
	Public VIEW_SESSION_PAGE_TITLE As String = "View Session"      		' use for SetTitle

	'Metrics Page Globals
	Public METRICS_PAGE_ID As String = "MetricsPage"         ' use for AddPage, ShowPage etc
	Public METRICS_LAYOUT_NAME As String = "MetricsLayout"   ' use for LoadLayout
	Public METRICS_PAGE_TITLE As String = "Metrics"      		' use for SetTitle
	Public STACKED_METRICS_CHART_LAYOUT_NAME As String = "StackedMetricChartLayout" ' use for new chart page

	'Trends Page Globals
	Public TRENDS_PAGE_ID As String = "TrendsPage"         ' use for AddPage, ShowPage etc
	Public TRENDS_LAYOUT_NAME As String = "TrendsLayout"   ' use for LoadLayout
	Public TRENDS_PAGE_TITLE As String = "Trends"      	   ' use for SetTitle
	
	'Training Page Globals
	Public TRAINING_PAGE_ID As String = "TrainingPage"         ' use for AddPage, ShowPage etc
	Public TRAINING_LAYOUT_NAME As String = "TrainingLayout"   ' use for LoadLayout
	Public TRAINING_PAGE_TITLE As String = "Training"      	   ' use for SetTitle

	'Coach Profile Page Globals
	Public COACH_PROFILE_PAGE_ID As String = "CoachProfilePage"         ' use for AddPage, ShowPage etc
	Public COACH_PROFILE_LAYOUT_NAME As String = "CoachProfileLayout"   ' use for LoadLayout
	Public COACH_PROFILE_PAGE_TITLE As String = "Coach's Profile"       ' use for SetTitle

	'Athlete Selection Page Globals
	Public ATHLETE_SELECTION_PAGE_ID As String = "AthleteSelectionPage"         ' use for AddPage, ShowPage etc
	Public ATHLETE_SELECTION_LAYOUT_NAME As String = "AthleteSelectionLayout"   ' use for LoadLayout
	Public ATHLETE_SELECTION_PAGE_TITLE As String = "Select Athlete"      		' use for SetTitle

	'Athlete Selection Page Globals
	Public ATHLETE_EDIT_PAGE_ID As String = "AthleteEditPage"         ' use for AddPage, ShowPage etc
	Public ATHLETE_EDIT_LAYOUT_NAME As String = "AthleteEditLayout"   ' use for LoadLayout
	Public ATHLETE_EDIT_PAGE_TITLE As String = "Edit Athlete"      		' use for SetTitle

	'Dashboard Page Globals
	Public DASHBOARD_PAGE_ID As String = "mainpage"			 ' use for ShowPage etc.
	Public DASHBOARD_PAGE_LAYOUT_NAME As String = "MainPage" ' use for LoadLayout, but MainPage is special case so don't change it.
	Public DASHBOARD_PAGE_TITLE As String = "Dashboard"      ' use for SetTitle

	'About Page Globals
	Public ABOUT_PAGE_ID As String = "AboutPage"			 ' use for ShowPage etc.
	Public ABOUT_PAGE_LAYOUT_NAME As String = "AboutLayout" ' use for LoadLayout, but MainPage is special case so don't change it.
	Public ABOUT_PAGE_TITLE As String = "About"      ' use for SetTitle
	
	'Settings Page Globals
	Public SETTINGS_PAGE_ID As String = "SettingsPage"         ' use for AddPage, ShowPage etc
	Public SETTINGS_LAYOUT_NAME As String = "SettingsLayout"   ' use for LoadLayout
	Public SETTINGS_PAGE_TITLE As String = "Settings"      	   ' use for SetTitle

	'Settings Page Globals
	Public LOGIN_PAGE_ID As String = "LoginPage"         ' use for AddPage, ShowPage etc
	Public LOGIN_LAYOUT_NAME As String = "LoginLayout"   ' use for LoadLayout
	Public LOGIN_PAGE_TITLE As String = "Login"      	   ' use for SetTitle

	'Settings Page Globals
	Public LICENSE_PAGE_ID As String = "LicensePage"         ' use for AddPage, ShowPage etc
	Public LICENSE_LAYOUT_NAME As String = "LicenseLayout"   ' use for LoadLayout
	Public LICENSE_PAGE_TITLE As String = "License"      	 ' use for SetTitle

	' Calibration Page Globals
	Public CALIBRATE_PAGE_ID As String = "CalibratePage"	   ' use for AddPage, ShowPage etc
	Public CALIBRATE_LAYOUT_NAME As String = "CalibrateLayout" ' Use for LoadLayout
	Public CALIBRATE_PAGE_TITLE As String = "Calibration"      ' use for SetTitle

	' Calibration Edit Page Goblas
	Public CALIBRATION_EDIT_PAGE_ID As String = "CalibrationEditPage" 			' use for AddPage, ShowPage etc
	Public CALIBRATION_EDIT_LAYOUT_NAME As String = "CalibrationEditLayout" 	' Use for LoadLayout
	Public CALIBRATION_EDIT_PAGE_TITLE As String = "Edit Calibration"      	' use for SetTitle

	'Developer Mode Settings Page Globals
	Public DEV_MODE_SETTINGS_PAGE_ID As String = "DevModeSettingsPage"         ' use for AddPage, ShowPage etc
	Public DEV_MODE_SETTINGS_LAYOUT_NAME As String = "DevModeSettingsLayout"   ' use for LoadLayout
	Public DEV_MODE_SETTINGS_PAGE_TITLE As String = "Developer Settings"       ' use for SetTitle
End Sub

