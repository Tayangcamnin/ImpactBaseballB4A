B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=9.85
@EndOfDesignText@
#Region  Service Attributes 
	#StartAtBoot: False
	#ExcludeFromLibrary: True
#End Region

Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

End Sub

	

Sub Service_Create
	'This is the program entry point.
	'This is a good place to load resources that are not specific to a single activity.

	DateTime.DateFormat = "EEE MMMM dd, yyyy"
	DateTime.TimeFormat = "hh:mm a"
	
	'DateTime.DateFormat = "yyyy-MM-dd"
	'DateTime.TimeFormat = "HH-mm-ss-SSS-Z"

	ImpKeyConUtil.InitImpKeyConUtil

	' Initialize app logging
	ImpLog.InitImpLog
	
	AppVars.InitAppVars
	ImpLog.LogMsg("Logging initialized", ImpLog.LOG_LEVEL_HIGHEST, ImpLog.LOG_CAT_GENERAL)
	ImpLog.LogMsg("", ImpLog.LOG_LEVEL_HIGHEST, ImpLog.LOG_CAT_GENERAL)

	ImpLog.SetLogLevel(AppVars.SettingsGetLogLevel)

	AppVars.SettingsLog

	'ImpLog.SetLogLevel(ImpLog.LOG_LEVEL_ERROR)
	'ImpLog.SetLogLevel(ImpLog.LOG_LEVEL_INFO)
	'ImpLog.DisableBleCategories
	'ImpLog.EnableCategory(ImpLog.LOG_CAT_BLE_B4XMAIN)
	'ImpLog.EnableCategory(ImpLog.LOG_CAT_BLE_PAIRING)
	'ImpLog.EnableCategory(ImpLog.LOG_CAT_BLE_TESTING)
	'ImpLog.EnableCategory(ImpLog.LOG_CAT_BLE_RECORD)

	'Initialize the string module
	ImpStr.InitImpStr
	
	FileHelper.InitFileHelper
	
	' Initialize data manager.
	DataFactory.InitDataFactory
	
	' initialize utilities
	Utilities.InitUtilities
	
	' Session helper
	SessionHelper.InitSessionHelper
	
	TrainingHelper.InitTrainingHelper
	
	UiHelper.InitUiHelper
	
	ScoreVisHelper.InitScoreVisHelper
	
	FrontAvatarHelper.InitFrontAvatarHelper
	BackAvatarHelper.InitBackAvatarHelper
	
	ImpToast.InitImpToast
	
	CalibrationHelper.InitCalibrationHelper
	
End Sub



Sub Service_Start (StartingIntent As Intent)
	Service.StopAutomaticForeground 'Starter service can start in the foreground state in some edge cases.
End Sub

Sub Service_TaskRemoved
	'This event will be raised when the user removes the app from the recent apps list.
End Sub

'Return true to allow the OS default exceptions handler to handle the uncaught exception.
Sub Application_Error (Error As Exception, StackTrace As String) As Boolean
	Return True
End Sub

Sub Service_Destroy

End Sub
