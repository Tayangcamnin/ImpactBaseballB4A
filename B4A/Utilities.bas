B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.

' This module primarily exists to maintain the following for the lifetime of the app
'  - A current Coach 
'  - A current Athlete
'  - A Current list of SessionBriefData instances that belong to the current Athlete
' This module is also the module through which the rest of the app should 
' access persistant storage for Coaches, Athletes, Sessions and SessionBriefData 
' rather than calling data manager subroutines directly.  Although there may be a few 
' times that DataManager is called directly those should be minimized.
' 
' Public Subroutines in this module are named with prefixes to indicate which of the current
' data items, Coach, Athlete, SessionBriefData, or Session they are most closely related to.
' The prefixes are as follows:
'   - CoachCurrent: The subroutine is primarily for maintaining the current coach  
'   - AthleteCurrent: The subroutine is primarily for maintaining the current athlete
'   - AthleteList: The subroutine is primarily for maintaining the current list of athletes
'   - SessionBriefList: The subroutine is primarily for maintaining the current list of
'                       SessionBriefData instances for the current athlete.
'   - Session: The subroutine is primarily for maintaining Sessions in the database
'   - SessionList: The subroutine has been superceded by SessionBriefList subroutines.
'                  These subroutines will likely be removed or made private in the near future.
'   - Db: the subroutine is for general database maintenance


Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

	' Current coach should never be null after Initialize has been called
	' if there is no persistent coach then it should filled with empty values 
	' so that it can always be used by the UI without fear..
	Private CurCoach As Coach
	
	Private CurAthlete As Athlete

	' List of SortableAthPair custom data types
	Private CurSortAthleteList As List
	
	' list of SortableSessPair custom data types
	Private CurSortSessList As List
	
	' This is a Map with keys that are SessionIds and values that are strings that can be converted to and from 
	' SessionHeaderData instances
	'Private CurSessBriefList As List
	
	' list of SortableSessPair custom data types
	Private CurSortSessBriefList As List
	
	Private DATABASE_SNAPSHOT_NAME As String = "DataMgrSnapShot"
	Type SessIdTicksPair (SessId As String, SessStartTicks As Long)
	
	' In order to easily sort the session list we wrap each session in one of 
	' these custom types and sort this list of these things via the SortField.
	' The SortField can hold anything in the future if sorting by some other field
	' is desirable, but we'll use the date/time ticks initially
	Type SortableSessPair(SortField As String, WrappedSession As Session)
	
	' In order to easily sort the Athlete list we wrap each athlete in one of
	' these custom types and sort this list of these things via the SortField.
	' The SortField can hold anything in the future if sorting by some other field
	' is desirable, but we'll use the athlete's display text initially
	Type SortableAthPair(SortField As String, WrappedAthlete As Athlete)
	
	' In order to easily sort the session brief list we wrap each session brief in one of
	' these custom types and sort this list of these things via the SortField.
	' The SortField can hold anything in the future if sorting by some other field
	' is desirable, but we'll use the date/time ticks initially
	Type SortableSessBriefPair(SortField As String, WrappedSessionBrief As SessionBriefData)
	
	Type SortableDoubleAthIdPair(SortField As Double, AthId As String)
End Sub

' call one time before calling other functions in here
Public Sub InitUtilities
	CurCoach.Initialize
	If (CoachCurrentLoadFromDb == False) Then
		LogWarnUtil("Could not load current coach")
	End If
	
	'CurSessList.Initialize
	CurSortSessList.Initialize
	
	'CurSessBriefList.Initialize
	CurSortSessBriefList.Initialize
	
	CurAthlete.Initialize
	CurSortAthleteList.Initialize
	AthleteListLoadFromDb
	
	If (CurSortAthleteList.Size > 0) Then
		If (AppVars.SettingsGetCurrentAthleteId == AppConsts.ATHLETE_INVALID_ID) Then
			AthleteCurrentAssignFrom(CurSortAthleteList.Get(0).As(SortableAthPair).WrappedAthlete)
		Else
			Dim TempAth As Athlete = AthleteListFindById(AppVars.SettingsGetCurrentAthleteId)
			If (TempAth == Null) Then
				AthleteCurrentAssignFrom(CurSortAthleteList.Get(0).As(SortableAthPair).WrappedAthlete)
			Else
				AthleteCurrentAssignFrom(TempAth)
			End If
		End If
		' Note the SessionBriefList is loaded for the current athlete when it is 
		' set via AthleteCurrentAssignFrom called above or else the list is left empty if 
		' there is no current athlete
		
	End If
	
	' picked a seed that is a relatively large number but somewhat arbitrary
	RndSeed(1257787)
	
	LogInfoUtil("Utilities module initialized")
End Sub

' Can call to reinitialize this module when the database has been changed out
' after calling InitUtilities
Public Sub ReInitUtilities
	InitUtilities
End Sub


''' Coach Methods

' Copy the current coach to the passed destination coach.  This Does not read from 
' persistent storage it just gets the current in memory object which Should never be 
' null after initialize has been called
Public Sub CoachCurrentCopyTo(Dest As Coach) As Boolean
	If ((Dest == Null) Or (Not(Dest.IsInitialized)) Or (CurCoach == Null)) Then
		Return False
	End If
	Dest.AssignFrom(CurCoach)
	Return True
End Sub

' Copy the passed Source instance to the current coach
' return false if either source or current coach are Null
' return true if copied successfully
Public Sub CoachCurrentAssignFrom(Src As Coach) As Boolean
	If ((Src == Null) Or (Not(Src.IsInitialized)) Or (CurCoach == Null)) Then
		Return False
	Else
		CurCoach.AssignFrom(Src)
	End If
	Return True
End Sub


' Check if there is a current coach in the DB
' Return True if there is one or false if is not one persistent in DB
Public Sub CoachCurrentCheckExistsInDb As Boolean
	Return DataFactory.GetDataManager().CoachExistsForId(AppConsts.COACH_SINGLE_ID)
End Sub


' Check if there is a current athlete in the DB
' Return True if there is one or false if is not one persistent in DB
Public Sub AthleteCurrentCheckExistsInDb As Boolean
	Return DataFactory.GetDataManager().AthleteExistsForId(CurAthlete.GetAthleteId)
End Sub

' Find the index of an athlete in the current athlete list that 
' has an specific Id
' Returns the index of the athlete with matching ID if works
' Returns -1 if no such index was found of if any other error occured
Private Sub AthleteListFindIndexForId(Id As String) As Int
	Dim Index As Int = 0
	For Index = 0 To CurSortAthleteList.Size - 1
		If (CurSortAthleteList.Get(Index).As(SortableAthPair).WrappedAthlete.GetAthleteId == Id) Then
			Return Index
		End If
	Next
	Return -1
End Sub

' Finds and deletes an athlete in the database that has an ID which matches 
' the ID of the current athlete.  The current athlete will be cleared and the 
' athlete in the current athlete list will be removed too.
' Returns true if works or false if doesn't
Public Sub AthleteCurrentDeleteFromDb As Boolean
	Dim RetVal As Boolean
	RetVal = DataFactory.GetDataManager().AthleteDeleteForId(CurAthlete.GetAthleteId)
	If (RetVal) Then
		Dim Index As Int
		Index = AthleteListFindIndexForId(CurAthlete.GetAthleteId)
		If (Index >= 0) Then
			CurSortAthleteList.RemoveAt(Index)
		End If
		If (CurSortAthleteList.Size > 0) Then
			AthleteCurrentAssignFrom(CurSortAthleteList.Get(0).As(SortableAthPair).WrappedAthlete)
		Else
			CurAthlete.Clear
			AppVars.SettingsSetCurrentAthleteId(CurAthlete.GetAthleteId)
		End If
	End If
	
	Return RetVal
End Sub

' Reads the current athlete's application calibration map if there is one
' ReturnEmptyInsteadOfNull specifies if the subroutine should return an empty
'    Map instead of Null if there was an error such as no map found or invalid format.
' Returns an application calibration map as definied in CalibrationHelper
'   if one exists.  Returns null if none exists
Public Sub AthleteCurrentGetAppCalibMapFromDb(ReturnEmptyInsteadOfNull As Boolean) As Map
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	Dim RetCalibMap As Map = DataMgr.AthleteGetAppCalibMapForId(CurAthlete.GetAthleteId, ReturnEmptyInsteadOfNull)
	Return RetCalibMap
End Sub


' Writes an application calibration map file to the data base for the 
' current athlete.
' AppCalibMap is an Application Calibration map, as defined in CalibrationHelper, that 
'             will be saved to the DB
' Returns True if works or false if does not work.
Public Sub AthleteCurrentSaveAppCalibMapToDb(AppCalibMap As Map) As Boolean
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	Dim RetVal As Boolean = DataMgr.AthleteSaveAppCalibMapForId(CurAthlete.GetAthleteId, AppCalibMap)
	Return RetVal
End Sub


' deletes the application calibration map file from the database for the 
' current athlete.
' Returns True if works or false if does not work.
Public Sub AthleteCurrentDeleteAppCalibMapFromDb As Boolean
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	Dim RetVal As Boolean = DataMgr.AthleteDeleteAppCalibMapForId(CurAthlete.GetAthleteId)
	Return RetVal
End Sub


' get the current coach from persistent storage.  If there is not a persistent
' coach in the database then this method will clear out the CurCoach
Private Sub CoachCurrentLoadFromDb() As Boolean
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	Dim TempCoach As Coach
	TempCoach.Initialize
	TempCoach = DataMgr.CoachGetForId(AppConsts.COACH_SINGLE_ID)
	If (TempCoach == Null) Then
		LogInfoUtil("LoadCurrentCoachFromDb, No Current Coach found")
		Dim EmptyCoach As Coach
		EmptyCoach.Initialize
		CurCoach.AssignFrom(EmptyCoach)
		Return False
	Else
		CurCoach.AssignFrom(TempCoach)
	End If
	Return True
End Sub


' Store the current coach into persistent storage. 
' If there is already a persistent coach with the CoachId in
' CurCoach then it is updated.  if there is not currently a 
' persisted Coach with that ID then it will be created.
' Return True If saved the current coach Or False If there
' was an error saving the coach to persistent storage. 
Public Sub CoachCurrentStoreToDb() As Boolean
	Dim RetVal As Boolean = False
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	If (CurCoach.GetCoachId == AppConsts.COACH_INVALID_ID) Then
		' new coach not in DB yet
		CurCoach.SetCoachId(AppConsts.COACH_SINGLE_ID)
		RetVal = DataMgr.CoachCreate(CurCoach, True, True)
	Else
		' Presumably an existing coach in DB
		RetVal = DataMgr.CoachUpdate(CurCoach)
	End If
	
	Return RetVal
End Sub


''' Athlete methods 

' Get and return the number of session the current athlete has
' If any error occurs return -1
Public Sub AthleteCurrentGetSessionCount As Int
	Return DataFactory.GetDataManager.SessionGetCountForAthlete(CurAthlete)
End Sub

Public Sub AthleteReindexSessionsById(AthId As String)
	DataFactory.GetDataManager.AthleteVerifyIntegrity(AthId)
End Sub


' Get and return the number for the largest session id for the current athlete
' return 0 if there is an error or if there are no sessions for the current athlete
Public Sub AthleteCurrentGetLargestSessionNumber As Int
	Dim LargestSessId As String = DataFactory.GetDataManager.AthleteGetLargestSessionId(CurAthlete.GetAthleteId)
	If (LargestSessId == AppConsts.SESSION_INVALID_ID) Then 
		Return 0
	End If
	Return DataFactory.GetDataManager.SessionGetSessionIdNumber(LargestSessId)
End Sub


' Get and return the number of the next session to create for the current athlete
' If an error occurs then the invalid session ID's number will be returned. (zero)
Public Sub AthleteCurrentGetNextSessionNumber As Int
	Dim SessId As String = DataFactory.GetDataManager.SessionGetNextIdForAthlete(CurAthlete.GetAthleteId)
	If (SessId == Null) Then 
		Return DataFactory.GetDataManager.SessionGetSessionIdNumber(AppConsts.SESSION_INVALID_ID)
	End If
	Return DataFactory.GetDataManager.SessionGetSessionIdNumber(SessId)
End Sub


' Find an athlete in the list by ID and return pointer to the Athlete
' Return null if none in list matches ID
Private Sub AthleteListFindById(SearchId As String) As Athlete
	For Each OnePair As SortableAthPair In CurSortAthleteList
		If (OnePair.WrappedAthlete.GetAthleteId == SearchId) Then
			Return OnePair.WrappedAthlete
		End If
	Next
	Return Null
End Sub


' Reindexes all sessions for all athletes by rebuilding the session breifs.
' also updates the app settings to indicate that the session brief (index file) 
' is up to date  with the current session brief version.
Public Sub AthleteListReindexAll
	For Each OnePair As SortableAthPair In CurSortAthleteList
		DataFactory.GetDataManager.AthleteVerifyIntegrity(OnePair.WrappedAthlete.GetAthleteId)
	Next
	AppVars.SettingsSetSessionBriefVersion(SessionBriefHelper.SESS_BRIEF_VER_CURRENT)
End Sub


' Find an athlete in the list by ID and copy it to Dest athlete
' AthId is the Athlete Id to find
' Returns a clone of the found athlete if works
' Returns Null if doesn't work or didn't find the athlete with passed Id
Public Sub AthleteListFindByIdAndClone(AthId As String) As Athlete
	Dim AthInList As Athlete = AthleteListFindById(AthId)
	If (AthInList == Null) Then 
		Return Null
	End If
	
	Dim ClonedAthlete As Athlete
	ClonedAthlete.Initialize
	ClonedAthlete.AssignFrom(AthInList)
	Return ClonedAthlete
End Sub


' Copy the current athlete to the passed destination athlete.  This Does not read from 
' persistent storage it just gets the current in memory object which Should never be 
' null after initialize has been called
Public Sub AthleteCurrentCopyTo(Dest As Athlete) As Boolean
	If ((Dest == Null) Or (Not(Dest.IsInitialized)) Or (CurAthlete == Null)) Then
		Return False
	End If
	Dest.AssignFrom(CurAthlete)
	Return True
End Sub

' Determine if the current athlete is hitter
' return true if current athlete is hitter
' return False if current athlete not hitter or not set
Public Sub AthleteCurrentIsHitting As Boolean
	If (CurAthlete == Null) Then
		Return False
	End If
	
	Return CurAthlete.IsMotionHitting
End Sub


' Determine if the current athlete is pitcher
' return true if current athlete is pitcher
' return False if current athlete not pitcher or not set
Public Sub AthleteCurrentIsPitching As Boolean
	If (CurAthlete == Null) Then
		Return False
	End If
	
	Return CurAthlete.IsMotionPitching
End Sub

' Determine if there is a current athlete and it has been initialized
' Return true if curathlete not null and is initialized, or false if not.
Public Sub AthleteCurrentIsSet As Boolean
	Return (Not(CurAthlete == Null)) And CurAthlete.IsInitialized
End Sub

' Copy the passed Source athlete to the current athlete
' return false if either source or current athlete are Null
' return true if copied successfully
Public Sub AthleteCurrentAssignFrom(Src As Athlete) As Boolean
	If ((Src == Null) Or (Not(Src.IsInitialized)) Or (CurAthlete == Null)) Then
		Return False
	Else 
		CurAthlete.AssignFrom(Src)
		AppVars.SettingsSetCurrentAthleteId(CurAthlete.GetAthleteId)
		'SessionListLoadForCurrentAthleteFromDb(True)
		LogInfoUtil("Utilities- AthleteCurrentAssignFrom calling SessionBriefListLoadForCurrentAthleteFromDb")
		SessionBriefListLoadForCurrentAthleteFromDb(True)
	End If
	Return True
End Sub


' Set the current athlete so that it is the same as athlete at index passed
' return true if worked or false if didnot work
Public Sub AthleteCurrentAssignFromListIndex(Index As Int) As Boolean
	If (CurAthlete == Null) Then
		Return False
	End If
	
	If ((Index < 0) Or (Index > CurSortAthleteList.Size -1)) Then
		LogWarnUtil("AthleteCurrentAssignFromListIndex, index was out of range: " & Index.As(String))
		Return False
	End If
	AthleteCurrentAssignFrom(CurSortAthleteList.Get(Index).As(SortableAthPair).WrappedAthlete)
	Return True
End Sub


' Return the number of athletes in the list
Public Sub AthleteListGetSize() As Int
	Return CurSortAthleteList.Size
End Sub


' Get a list of athletes that is sorted by the internal sort criteria 
' The list will contain pointers to the actual athletes so they should not be directly
' modified.  
Public Sub AthleteListGetSortedAthletes As List
	Dim SortedAthList As List
	SortedAthList.Initialize
	
	For Each OnePair As SortableAthPair In CurSortAthleteList
		SortedAthList.Add(OnePair.WrappedAthlete)
	Next
	
	Return SortedAthList
End Sub

' Saves the current athlete to the persistent storage.
' If the current athlete hasn't been given an ID then it will 
' get an ID as a result of this method.  
' If an ID is created for the athlete it will also be added to 
' the athlete list.  If the athlete already had and ID then it
' won't be added to the list
' returns true if works or false if doesn't work
Public Sub AthleteCurrentStoreToDb() As Boolean
	
	' First update the in memory list
	If (CurAthlete.GetAthleteId() == AppConsts.ATHLETE_INVALID_ID) Then
		' No ID for this athlete yet so create one before saving
		DataFactory.GetDataManager().AthleteCreate(CurAthlete, True, True)
		Dim TempAth As Athlete
		TempAth.Initialize
		TempAth.AssignFrom(CurAthlete)
		AthleteListAddAthlete(TempAth, True)
		'SessionListLoadForCurrentAthleteFromDb(True)
		LogInfoUtil("Utilities- AthleteStoreCurrentToDb calling SessionBriefListLoadForCurrentAthleteFromDb")
		SessionBriefListLoadForCurrentAthleteFromDb(True)
	Else
		' this Athlete already in DB, so its an update
		' set the athlete in the list with same id with intenral values to match the current athlete.
		Dim TempAthPtr As Athlete = AthleteListFindById(CurAthlete.GetAthleteId)
		' The athlete list has been adjusted prior to calling this subroutine, now save to persistent storage
		TempAthPtr.AssignFrom(CurAthlete)
		DataFactory.GetDataManager().AthleteCreate(CurAthlete, True, False)
	End If

	Return True
	
End Sub


' Add an athlete to the internal sorted list of athletes. 
' does not update presistent storage at all
' This is the only way an athlete should be added to the internal
' CurSortAthleteList because we are wrapping it in a SortableAthPair here
' and in the future we may want to change what the sortfield is.
Private Sub AthleteListAddAthlete(Ath As Athlete, SortList As Boolean)
	Dim TempPair As SortableAthPair
	TempPair.Initialize
	TempPair.WrappedAthlete = Ath
	TempPair.SortField = Ath.GetLastName.Trim.ToLowerCase & Ath.GetFirstName.Trim.ToLowerCase
	CurSortAthleteList.Add(TempPair)
	If (SortList) Then
		AthleteListSortIt
	End If
End Sub


' sort the internal CurSortAthleteList.  This is the only way we should sort the list
' Sort or SortType should not be called directly on the list.
Private Sub AthleteListSortIt
	CurSortAthleteList.SortType("SortField", True)
End Sub

' Loads a list of athletes from the data store
' returns the number of athletes loaded from DB
Public Sub AthleteListLoadFromDb() As Int

	' First Clear all athletes from the list
	CurSortAthleteList.Clear()

	' Get All athletes from the persistent storage into our current athlete list
	Dim TempAthList As List
	TempAthList.Initialize
	DataFactory.GetDataManager().AthleteGetAll(TempAthList)
	
	For Each OneAth As Athlete In TempAthList
		AthleteListAddAthlete(OneAth, False)
	Next
	
	AthleteListSortIt
	
	' return the size of the list (the number of athletes that were retrieved)
	Return CurSortAthleteList.Size
	
End Sub


' Delete all athletes from list and from DB
' Return true if worked or false if could not delete all athletes
Public Sub AthleteListDeleteAllFromDb() As Boolean
	Dim DelAthRetVal As Boolean
	DelAthRetVal = DataFactory.GetDataManager().AthleteDeleteAll()
	If (Not(DelAthRetVal)) Then
		LogErrorUtil("AthleteListDeleteAllFromDb, Could not delete all athletes from database")
	End If

	' DB should be empty here unless there was an error above
	' In either case sync the CurAthleteList to the DB
	AthleteListLoadFromDb

	If (CurSortAthleteList.Size == 0) Then
		CurAthlete.Clear()
	Else 
		CurAthlete.AssignFrom(CurSortAthleteList.Get(0).As(SortableAthPair).WrappedAthlete)
	End If
	
	Return True
End Sub


' Removes database entities including all athletes, coaches, etc.
' No user prompt here.  The entire database just wiped so proceed
' with caution.  After calling this subroutine it will be like the 
' First time running the application as far as whats in the DB
' Returns True if works and DB is wiped completely or False if 
' could not complete the operation for any reason in which case
' the database is in an unknown state
Public Sub DbWipe As Boolean
	Dim RetVal As Boolean
	
	' first clean out the DB
	RetVal = DataFactory.GetDataManager().ClearDataStore()
	
	' DB should be empty here unless there was an error above
	' In either case sync the CurAthleteList to the DB
	AthleteListLoadFromDb
	
	If (CurSortAthleteList.Size == 0) Then
		' No Athletes in the DB as expected so clear the Current athlete
		CurAthlete.Clear()
	Else
		' For some reason there is at least one athlete in the list
		' this will only happen if there was an error clearing the data store
		' But if it happens we'll just use the first athlete in the list for 
		' the current athlete
		CurAthlete.AssignFrom(CurSortAthleteList.Get(0).As(SortableAthPair).WrappedAthlete)
	End If
	
	CoachCurrentLoadFromDb
	
	Return RetVal
End Sub


' Save a persistent copy of the existing database 
' The existing database will remain unchanged.
' Return true if worked or false if did not.
Public Sub DbSaveCopy As Boolean
	Dim RetVal As Boolean
	RetVal = DataFactory.GetDataManager().MakeDataStoreSnapshot(DATABASE_SNAPSHOT_NAME)
	If (RetVal) Then
		LogInfoUtil("DbSaveCopy successfully saved")
	Else
		LogErrorUtil("DbSaveCopy could not save copy of DB")
	End If
	
	Return RetVal
End Sub


' This wipes out the current DB and replaces it with a saved copy. 
' Returns false if there is no saved copy of the db or if an error occurs
' Return true if the current db was successfully replaced with the saved copy.
Public Sub DbRestoreFromCopy As Boolean
	Dim RetVal As Boolean
	RetVal = DataFactory.GetDataManager().RestoreDataStoreFromSnapshot(DATABASE_SNAPSHOT_NAME)
	If (RetVal) Then
		LogInfoUtil("DbRestoreFromCopy successfully saved")
	Else
		LogErrorUtil("DbRestoreFromCopy could not save copy of DB")
	End If

	' DB should be restored to something new unless there was an error above
	' In either case sync the CurAthleteList to the DB
	AthleteListLoadFromDb
	
	If (CurSortAthleteList.Size == 0) Then
		' No Athletes in the DB as expected so clear the Current athlete
		CurAthlete.Clear()
	Else
		' For some reason there is at least one athlete in the list
		' this will only happen if there was an error clearing the data store
		' But if it happens we'll just use the first athlete in the list for
		' the current athlete
		CurAthlete.AssignFrom(CurSortAthleteList.Get(0).As(SortableAthPair).WrappedAthlete)
	End If
	
	Dim TempCoach As Coach
	TempCoach.Initialize
	TempCoach = DataFactory.GetDataManager.CoachGetForId(AppConsts.COACH_SINGLE_ID)
	CurCoach.AssignFrom(TempCoach)
	
	Return RetVal
End Sub


' Create a new Coach based on the comma separated value string passed
' the format of the csv string is: 
' "CoachId, FirstName, LastName, NickName, EmailAddress, PhoneNumber, OrgId"
'     All values are strings (no commas in strings and no quotes needed) 
' return Null if error
' Return the newly created Object if worked.
Private Sub CoachCreateFromCsvStr(CsvStr As String) As Coach 'ignore
	Dim RetCoach As Coach
	RetCoach.Initialize
	Dim FieldArr() As String
	FieldArr = Regex.Split(",", CsvStr)
	
	' The expected number of comma separated fields in the string  is 7
	If (Not(FieldArr.Length == 7)) Then
		Return Null
	End If
	
	RetCoach.SetAll(FieldArr(0).Trim, FieldArr(1).Trim, FieldArr(2).Trim, FieldArr(3).Trim, FieldArr(4).Trim, FieldArr(5).Trim, FieldArr(6).Trim)

	Return RetCoach
End Sub


' Create a new Athlete based on the comma separated value string passed
' the format of the csv string is: 
' "AthleteId, FirstName, LastName, NickName, Handedness, Motion, OrgId"
'     All values are strings (no commas in strings and no quotes needed) except for 
'     Handedness and Motion which are Int.  See Athlete class for what ints
' return Null if error
' Return the newly created Object if worked.
Private Sub AthleteCreateFromCsvStr(CsvStr As String) As Athlete 'ignore
	Dim RetAth As Athlete
	RetAth.Initialize
	Dim FieldArr() As String
	FieldArr = Regex.Split(",", CsvStr)
	
	' The expected number of comma separated fields in the string  is 7
	If (Not(FieldArr.Length == 7)) Then
		Return Null
	End If
	
	' convert the int fields to ints for SetAll call
	Dim Handedness As Int = FieldArr(4).Trim.As(Int)
	Dim Motion As Int = FieldArr(5).Trim.As(Int)
	
	RetAth.SetAll(FieldArr(0).Trim, FieldArr(1).Trim, FieldArr(2).Trim, FieldArr(3).Trim, Handedness, Motion, FieldArr(6).Trim)

	Return RetAth
End Sub


' Load the current athletes and coach via a built in demo database.  This will
' wipe out the extisting DB and overwrite it with the demo database
' returns true if worked or false if didn't
' If returns false then DB is in an unknown state.
Public Sub DbLoadDemo() As Boolean
	
	If (Not(DbWipe)) Then
		LogErrorUtil("DbLoadDemo- Could not wipe DB")
		Return False
	End If
	
	Dim DbSrcDirPath As String = File.DirAssets
	Dim DbSrcFileName As String = AppConsts.ASSETS_DEMO_DB_FILENAME
	
	Dim DbTempDirPath As String = FileHelper.GetTempDirPath
	Dim DbTempFileName As String = AppConsts.ASSETS_DEMO_DB_FILENAME
	
	If (File.Exists(DbTempDirPath, DbTempFileName)) Then
		File.Delete(DbTempDirPath, DbTempFileName)
	End If
	If (File.Exists(DbTempDirPath, DbTempFileName)) Then
		LogErrorUtil("DbLoadDemo- Could delete old demo db file")
		Return False
	End If	
	
	File.Copy(DbSrcDirPath, DbSrcFileName, DbTempDirPath, DbTempFileName)
	If (Not(File.Exists(DbTempDirPath, DbTempFileName))) Then
		LogErrorUtil("DbLoadDemo- Could copy temp file from assets dir to temp dir")
		Return False
	End If
		
	Dim NumFiles As Int = DataFactory.GetDataManager.ImportDataStore(DbTempDirPath, DbTempFileName)
	If (NumFiles == -1) Then
		LogErrorUtil("DbLoadDemo- Import DB - Import failed. maybe invalid or corrupted file.")
		File.Delete(DbTempDirPath, DbTempFileName)
		DbWipe
		Return False
	Else
		ReInitUtilities
		LogInfoUtil("DbLoadDemo- Import DB - Import Complete.")
	End If

	File.Delete(DbTempDirPath, DbTempFileName)
	Return True

End Sub

' Create a new session for the current athlete.  If the new session is successfully added
' the SessionBriefList will also be updated to include a session brief for the new session
' NewSess is the session that will be added.   The SessionId be set to a new session Id for 
'         the athlete and the SessionAthleteId will be set to the athlete id of the current 
'         athlete. 
' Returns True if works or false if doesn't
Public Sub SessionAddSessionForCurAthlete(NewSess As Session) As Boolean
	NewSess.SetSessionAthleteId(CurAthlete.GetAthleteId)
	Dim RetVal As Boolean = DataFactory.GetDataManager().SessionCreate(NewSess, True, True)
	
	If (RetVal) Then
		LogInfoUtil("Utilities- SessionAddSessionForCurAthlete calling SessionBriefListLoadForCurrentAthleteFromDb")
		SessionBriefListLoadForCurrentAthleteFromDb(True)
	End If

	Return RetVal
End Sub



' Gets the full path to the directory that contains the video for a session.
' Sess is the session for which the video directory path is being queried.
' Returns the full path to the video direoctory or null if couldn't get it.
Public Sub SessionGetVideoDirFullPath(Sess As Session) As String
	Dim VidFullPath As String = DataFactory.GetDataManager.SessionGetDirFullPathForId(Sess.GetSessionId, Sess.GetSessionAthleteId)
	Return VidFullPath
End Sub


' Saves the video file for a session.  This needs to be a separate session because the video can't be 
' saved to the filesystem until the session is created.  The filename for the video will is determined by 
' calling Sess.GetVideoFileName so it must be set prior to calling.
' Sess is the Session, it must have Session ID, Athlete ID set. and the VideoFileName will be changed if 
' the video file is saved to the db
' Return True if worked or false if there was an error.
Public Sub SessionSaveVideoFileToDb(Sess As Session, SrcDirFullPath As String, SrcFileName As String, MoveFile As Boolean) As Boolean
	If (Sess == Null) Then
		LogErrorUtil("SessionSaveVideoFile was passed Null Session")
		Return False
	End If
	
	Return DataFactory.GetDataManager.SessionStoreVideoFile(Sess, SrcDirFullPath, SrcFileName, MoveFile)
End Sub



' Saves a video file for session and athlete IDs
' SessId is the session id for the video
' AthId is the athletes id for the athlete that owns the session
' SrcDirFullPath is the full path to the directory in which the video to be copied exists
' SrcFileName is the file name of the video file to copy 
' DestFileName is the name that should be used for the video file in its final resting directory for the session.
'Public Sub SessionSaveVideoFileForId(SessId As String, AthId As String, SrcDirFullPath As String, SrcFileName As String, DestFileName As String, MoveFile As Boolean) As Boolean
'	If ((SessId == AppConsts.SESSION_INVALID_ID) Or (AthId == AppConsts.ATHLETE_INVALID_ID)) Then
'		LogErrorUtil("SessionSaveVideoFileForId- encountered invalid Session or Athlete ID")
'		Return False
'	End If
'	
'	If (ImpStr.StrNullOrEmpty(SrcDirFullPath) Or ImpStr.StrNullOrEmpty(SrcFileName) Or ImpStr.StrNullOrEmpty(DestFileName)) Then
'		LogErrorUtil("SessionSaveVideoFileForId- encountered invalid directory or invalid file name")
'		Return False
'	End If
'	
'	Dim DestDirFullPath As String = DataFactory.GetDataManager.SessionGetDirFullPathForId(SessId, AthId)
'	If (DestDirFullPath == Null) Then
'		LogErrorUtil("SessionSaveVideoFileForId- Could not get video file path")
'		Return False
'	End If
'	File.Copy(SrcDirFullPath, SrcFileName, DestDirFullPath, DestFileName)
'	Return True
'End Sub



' Finds and returns a full session object in database for the passed session brief
' SessBrief is the session brief for which the new session that represents it will be 
' created.
' Returns the session from the DB or Null if no session found or an error occurs.
Public Sub SessionGetFromDbForSessionBrief(SessBrief As SessionBriefData) As Session
	Return DataFactory.GetDataManager.SessionGetForAthleteAndSessionId(SessBrief.SessionId, SessBrief.AthleteId)
End Sub


''''''''''' Session Brief subroutines below here


' Updates a session in the persistant data storage and also updates the current Session Brief List
Public Sub SessionBriefListUpdateSession(SessToUpdate As Session) As Boolean
	Dim FoundInList As Boolean = False
	For Each OneBriefPair As SortableSessBriefPair In CurSortSessBriefList
		Dim OneSessBrief As SessionBriefData = OneBriefPair.WrappedSessionBrief
		If ((OneSessBrief.SessionId == SessToUpdate.GetSessionId) And (OneSessBrief.AthleteId == SessToUpdate.GetSessionAthleteId)) Then
			FoundInList = True
			Exit
		End If
	Next
	If (Not(FoundInList)) Then
		' not in cur session list
		Return False
	End If
	
	Dim ExistingSess As Session
	ExistingSess = DataFactory.GetDataManager.SessionGetForAthleteAndSessionId(SessToUpdate.GetSessionId, SessToUpdate.GetSessionAthleteId)
	If (ExistingSess == Null) Then 
		Return False
	End If

	If (Not(DataFactory.GetDataManager.SessionCreate(SessToUpdate, True, False))) Then 
		Return False
	End If

	SessionBriefHelper.SessionBriefCopyFromSession(SessToUpdate, OneSessBrief)
	Return True
	
End Sub


' Delete a Session from the list of current sessions and also delete it from the persistent storage
Public Sub SessionBriefListDeleteByIds(AthId As String, SessId As String) As Boolean
	Dim FoundInList As Boolean = False
	Dim SessBriefIndex As Int = 0
	For SessBriefIndex = 0 To CurSortSessBriefList.Size-1
		Dim OneBriefPair As SortableSessBriefPair =  CurSortSessBriefList.Get(SessBriefIndex)
		Dim OneSessBrief As SessionBriefData = OneBriefPair.WrappedSessionBrief
		If ((OneSessBrief.SessionId == SessId) And (OneSessBrief.AthleteId == AthId)) Then
			FoundInList = True
			Exit
		End If
	Next
	If (Not(FoundInList)) Then
		' not in cur session list
		Return False
	End If
	
	If (Not(DataFactory.GetDataManager.SessionDeleteForId(SessId, AthId))) Then
		Return False
	End If

	CurSortSessBriefList.RemoveAt(SessBriefIndex)
	
	Return True
	
End Sub


' Delete a Session from the list of current sessions and also delete it from the persistent storage
Public Sub SessionBriefListDeleteSession(SessBriefToDelete As SessionBriefData) As Boolean
	If (SessBriefToDelete == Null) Then
		Return False
	End If
	Return SessionBriefListDeleteByIds(SessBriefToDelete.AthleteId, SessBriefToDelete.SessionId)
End Sub


' Create a list of SessIdTicksPair and returns it
' If SortAssending is True then sort the list by date assending
' If SortAssending is False then sort in descending order
Private Sub SessionBriefListGetSortedPairList(SortAscending As Boolean) As List
	Dim PairList As List
	PairList.Initialize
	
	For Each SortBriefPair As SortableSessBriefPair In CurSortSessBriefList
		Dim Pair As SessIdTicksPair
		Pair.Initialize
		Pair.SessId = SortBriefPair.WrappedSessionBrief.SessionId
		Pair.SessStartTicks = SortBriefPair.WrappedSessionBrief.SessionDateTimeTicks
		PairList.Add(Pair)
	Next
	
	PairList.SortType("SessStartTicks", SortAscending)
	Return PairList
End Sub


' Delete a session brief from the current list of session briefs and also from persistant storage
' AthId must be the athlete that owns the session in the current session list.
' Returns true if works or false if doesn't work (for example ath id in session 
' doesn't match the athid passed.
Private Sub SessionBriefListDeleteSessionById(SessId As String, AthId As String) As Boolean
	Dim FoundInList As Boolean = False
	Dim SessBriefIndex As Int = 0
	For SessBriefIndex = 0 To CurSortSessBriefList.Size-1
		Dim OnePair As SortableSessBriefPair = CurSortSessBriefList.Get(SessBriefIndex)
		Dim OneSessBrief As SessionBriefData = OnePair.WrappedSessionBrief
		If ((OneSessBrief.SessionId == SessId) And (OneSessBrief.AthleteId == AthId)) Then
			FoundInList = True
			Exit
		End If
	Next
	If (Not(FoundInList)) Then
		' not in cur session list
		Return False
	End If
	
	If (Not(DataFactory.GetDataManager.SessionDeleteForId(SessId, AthId))) Then
		Return False
	End If

	CurSortSessBriefList.RemoveAt(SessBriefIndex)
	Return True
End Sub



' finds the NumSessionsToDelete oldest sessions and deletes them from the sessionbrieflist and 
' also deletes them from persistent storage.  Note this method does not depend
' on the internal order that is maintained by the CurSortSessBriefList so that list can be
' sorted in different ways in the future and it won't affect this subroutine.
' Returns -1 if error prevented any sessions from being deleted
' or the number of sessions that were deleted
Public Sub SessionBriefListDeleteOldest(NumSessionsToDelete As Int) As Int
	LogInfoUtil("Utilities- SessionBriefListDeleteOldest deleting " & NumSessionsToDelete)
	Dim SortedBriefPairList As List = SessionBriefListGetSortedPairList(True)
	
	Dim AthId As String = CurAthlete.GetAthleteId
	If ((ImpStr.StrNullOrEmpty(AthId)) Or (AthId == AppConsts.ATHLETE_INVALID_ID)) Then
		Return -1
	End If
	
	Dim RealNumberSessionsToDelete As Int = Min(NumSessionsToDelete, CurSortSessBriefList.Size)
	Dim DeletedCount As Int = 0
	Dim ListIndex As Int
	For ListIndex = 0 To (RealNumberSessionsToDelete - 1)
		Dim Pair As SessIdTicksPair
		Pair = SortedBriefPairList.Get(ListIndex)
		If (SessionBriefListDeleteSessionById(Pair.SessId, AthId)) Then
			DeletedCount = DeletedCount + 1
		End If
	Next
	
	Return DeletedCount
End Sub

' get the size of all session briefs
Public Sub SessionBriefListGetSizeAll As Int
	Return CurSortSessBriefList.Size
End Sub


' get the size of the session brief list for just those with the current sensor config
Public Sub SessionBriefListGetSize As Int
	'Dim CurSensorCfgVer As in = AppVars.SettingsGetSensorConfigVer
	Dim TempList As List = SessionBriefListGetSortedSessionBriefs(0, GetEndOfToday)
	Return TempList.Size
End Sub

' clone and return a new SessionBriefData for the most recent session
' If it works return the newly created SessionBriefData
' If There are no session briefs in the list or some other error occurs return Null
Public Sub SessionBriefListCloneMostRecent As SessionBriefData
	Dim TempSessBriefList As List = SessionBriefListGetSortedSessionBriefs(0, GetEndOfToday)
	If (TempSessBriefList.Size <= 1) Then
		Return Null
	End If
	'Return CurSortSessBriefList.Get(0).As(SortableSessBriefPair).WrappedSessionBrief
	Return TempSessBriefList.Get(0)
End Sub

' If it works return the latest session
' If There are no session briefs in the list or some other error occurs return Null
Public Sub GetSessionBriefListLatest As SessionBriefData
	If (CurSortSessBriefList.Size <= 0) Then
		Return Null
	End If
	Return CurSortSessBriefList.Get(0).As(SortableSessBriefPair).WrappedSessionBrief
End Sub


' If it works return the oldest session
' If There are no session briefs in the list or some other error occurs return Null
Public Sub GetSessionBriefListOldest As SessionBriefData
	If (CurSortSessBriefList.Size <= 0) Then
		Return Null
	End If
	Return CurSortSessBriefList.Get(CurSortSessBriefList.Size - 1).As(SortableSessBriefPair).WrappedSessionBrief
End Sub

' Loads a list of SessionBriefData instances for the current athlete from the data store
' returns the number of sessions loaded from DB
Public Sub SessionBriefListLoadForCurrentAthleteFromDb(ClearListFirst As Boolean) As Int
	' First Clear all athletes from the list
	If (ClearListFirst) Then
		CurSortSessBriefList.Clear()
	End If

	' Get All Sessions from the persistent storage into the current sessions list
	Dim AthSessBriefList As List
	AthSessBriefList.Initialize
	If (Not(CurAthlete.GetAthleteId == AppConsts.ATHLETE_INVALID_ID)) Then
		' we have a real ID so load sessions
		DataFactory.GetDataManager().SessionBriefGetAllForAthlete(CurAthlete, AthSessBriefList)
		LogInfoUtil("Loaded " & AthSessBriefList.Size & " sessions briefs for athlete " & CurAthlete.GetAthleteId)
		
		For Each OneSessBrief As SessionBriefData In AthSessBriefList
			SessionBriefListAddSessionBrief(OneSessBrief, False)
		Next
		SessionBriefListSortIt
	End If
	
	' return the size of the list (the number of athletes that were retrieved)
	Return CurSortSessBriefList.Size
End Sub


' Return a list of SessionBriefData instances that are sorted in the internal order we 
' maintain in the CurSortSessBriefList List and of a specific sensor config version
' SensorConfigVerToInclude is the sensor configuration version to include in the list.
'                 session briefs with some other sensor configuration version will
'                 not be included in the list.
' The caller should not modify the SessionBriefData instances as they are not copies
' but are the actual instances in the internal current list.
Private Sub SessionBriefListGetSortedSessionBriefsForSensorCfg(SensorConfigVerToInclude As Int, FromTime As Long, ToTime As Long) As List
	Dim SortedSessBriefList As List
	SortedSessBriefList.Initialize
	
	For Each OnePair As SortableSessBriefPair In CurSortSessBriefList
		Dim SessionData As SessionBriefData = OnePair.WrappedSessionBrief
		If (SessionData.SessionSensorConfigVer == SensorConfigVerToInclude And SessionData.SessionDateTimeTicks >= FromTime And SessionData.SessionDateTimeTicks <= ToTime) Then
			SortedSessBriefList.Add(OnePair.WrappedSessionBrief)
		End If
	Next
	
	Return SortedSessBriefList
End Sub


' creates a new list of sesion briefs, filter by FromTime and ToTime, then sorted  in the internal orderand only including
' the session briefs that were recorded with the current sensor config version.  
' Caller should not modify the session briefs in the list as they are not copies
' but are pointers to the current session brief list.
Public Sub SessionBriefListGetSortedSessionBriefs(FromTime As Long, ToTime As Long) As List
	Dim CurSensorCfgVer As Int = AppVars.SettingsGetSensorConfigVer
	Return SessionBriefListGetSortedSessionBriefsForSensorCfg(CurSensorCfgVer, FromTime, ToTime)
End Sub


' Get a list of athlete ID strings in their ranking order
' the ranking is based on their Impact Score.
Public Sub GetAthleteRankingListSync As List
	Dim AthIdList As List
	AthIdList.Initialize
	DataFactory.GetDataManager.AthleteGetAllIds(AthIdList)
	
	Dim WrappedAthIdList As List
	WrappedAthIdList.Initialize
	
	For Each OneAthId As String In AthIdList
		LogInfoUtil("GetAthleteRankingList - AthID: " & OneAthId)
		Dim OneSessBriefList As List
		OneSessBriefList.Initialize
		DataFactory.GetDataManager.SessionBriefGetForAthleteIdAndSensorConfig(OneAthId, AppVars.SettingsGetSensorConfigVer, OneSessBriefList)
		Dim SessScoreSum As Double = 0
		If (AppVars.SettingsGetUseEnhancedSamples) Then
			' Enhanced samples
			For Each OneSessBrief As SessionBriefData In OneSessBriefList
				SessScoreSum = SessScoreSum + OneSessBrief.SessionScoreEnh
			Next
		Else
			' raw samples
			For Each OneSessBrief As SessionBriefData In OneSessBriefList
				SessScoreSum = SessScoreSum + OneSessBrief.SessionScoreEnh
			Next
		End If
		Dim OneImpactScore As Double = 0
		If (OneSessBriefList.Size > 0) Then
			OneImpactScore = SessScoreSum / OneSessBriefList.Size
		End If
	
		Dim WrappedAthId As SortableDoubleAthIdPair
		WrappedAthId.Initialize
		WrappedAthId.AthId = OneAthId
		WrappedAthId.SortField = OneImpactScore
		LogInfoUtil("    ImpactScore = " & OneImpactScore)
		
		WrappedAthIdList.Add(WrappedAthId)
	Next
	
	' sort our list of athlete IDs and impact scores based on impact score
	' from highest impact score to lowest
	WrappedAthIdList.SortType("SortField", False)
	
	' list of athlete IDs to return in sorted order from highest
	' impact score to lowest
	Dim AthIdRankList As List
	AthIdRankList.Initialize
	
	For Each Wrapper As SortableDoubleAthIdPair In WrappedAthIdList
		AthIdRankList.Add(Wrapper.AthId)
	Next
	
	Return AthIdRankList
End Sub


' Asynchronously get a list of athlete ID strings in their ranking order
' the ranking is based on their Impact Score.
' CallBackObj is an object that must have a method with this signature
'    Public Sub AthleteRankingListDone(RankingList As List)
Public Sub GetAthleteRankingListAsync(CallBackObj As Object)
	Dim AthIdList As List
	AthIdList.Initialize
	DataFactory.GetDataManager.AthleteGetAllIds(AthIdList)
	
	Dim WrappedAthIdList As List
	WrappedAthIdList.Initialize
	
	For Each OneAthId As String In AthIdList
		LogInfoUtil("GetAthleteRankingListAsync - AthID: " & OneAthId)
		Dim OneSessBriefList As List
		OneSessBriefList.Initialize
		DataFactory.GetDataManager.SessionBriefGetForAthleteIdAndSensorConfig(OneAthId, AppVars.SettingsGetSensorConfigVer, OneSessBriefList)
		Dim SessScoreSum As Double = 0
		If (AppVars.SettingsGetUseEnhancedSamples) Then
			' Enhanced samples
			For Each OneSessBrief As SessionBriefData In OneSessBriefList
				SessScoreSum = SessScoreSum + OneSessBrief.SessionScoreEnh
			Next
		Else
			' raw samples
			For Each OneSessBrief As SessionBriefData In OneSessBriefList
				SessScoreSum = SessScoreSum + OneSessBrief.SessionScoreEnh
			Next
		End If
		Dim OneImpactScore As Double = 0
		If (OneSessBriefList.Size > 0) Then
			OneImpactScore = SessScoreSum / OneSessBriefList.Size
		End If
		
		Dim WrappedAthId As SortableDoubleAthIdPair
		WrappedAthId.Initialize
		WrappedAthId.AthId = OneAthId
		WrappedAthId.SortField = OneImpactScore
		LogInfoUtil("    ImpactScore = " & OneImpactScore)
		
		WrappedAthIdList.Add(WrappedAthId)
		Sleep(0)
	
' uncomment this loop out to simulate taking a long time to calculate
' the ranking list.  this is useful when checking UI responsiveness etc.
'		Dim Count As Int
'		For Count = 0 To Power(2, 25)
'			If Count Mod 200000 == 0 Then
'				LogColor("Count: " & Count, Colors.Blue)
'				Sleep(0)
'			End If
'		Next
	Next
	
	' sort our list of athlete IDs and impact scores based on impact score
	' from highest impact score to lowest
	WrappedAthIdList.SortType("SortField", False)
	
	' list of athlete IDs to return in sorted order from highest
	' impact score to lowest
	Dim AthIdRankList As List
	AthIdRankList.Initialize
	
	For Each Wrapper As SortableDoubleAthIdPair In WrappedAthIdList
		AthIdRankList.Add(Wrapper.AthId)
	Next
	
	CallSub2(CallBackObj, "U_AthleteRankListDone", AthIdRankList)
End Sub



' Return a list of SessionBriefData instances that are sorted in the internal order we 
' maintain in the CurSortSessBriefList List
' The caller should not modify the SessionBriefData instances as they are not copies
' but are the actual instances in the internal current list.
Private Sub SessionBriefListGetAllSortedSessionBriefs As List 'ignore
	Dim SortedSessBriefList As List
	SortedSessBriefList.Initialize
	
	For Each OnePair As SortableSessBriefPair In CurSortSessBriefList
		SortedSessBriefList.Add(OnePair.WrappedSessionBrief)
	Next
	
	Return SortedSessBriefList
End Sub

Private Sub SessionBriefListAddSessionBrief(SessBriefToAdd As SessionBriefData, SortIt As Boolean)
	Dim OnePair As SortableSessBriefPair
	OnePair.Initialize
	OnePair.WrappedSessionBrief = SessBriefToAdd
	OnePair.SortField = SessBriefToAdd.SessionDateTimeTicks
	CurSortSessBriefList.Add(OnePair)
	
	If (SortIt) Then
		SessionBriefListSortIt
	End If
	
End Sub


' Sort the current sortable session brief list of SortableSessBriefPair instances
' This is the only way we should be sorting the list
Private Sub SessionBriefListSortIt
	CurSortSessBriefList.SortType("SortField", False)
End Sub


''''''''''''' Logging for utilities below

Public Sub LogFatalUtil(Msg As String)
	ImpLog.LogCatFatal(Msg, ImpLog.LOG_CAT_UTIL)
End Sub


Public Sub LogErrorUtil(Msg As String)
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_UTIL)
End Sub

Public Sub LogWarnUtil(Msg As String)
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_UTIL)
End Sub

Public Sub LogInfoUtil(Msg As String)
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_UTIL)
End Sub

Public Sub LogVerboseUtil(Msg As String)
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_UTIL)
End Sub

''''''''''''' DateTime utilities below

' Gets the timestamp for the beginning of today (midnight)
' Returns: Long - Unix timestamp representing today at 00:00:00
Public Sub GetBeginningOfToday As Long
	Return DateTime.DateParse(DateTime.Date(DateTime.Now)) ' Beginning of today at midnight
End Sub

' Gets the timestamp for the end of today (midnight of the next day)
' Returns: Long - Unix timestamp representing tomorrow at 00:00:00
Public Sub GetEndOfToday As Long
	Dim TodayMidnight As Long = GetBeginningOfToday
	Return DateTime.Add(TodayMidnight, 0, 0, 1)
End Sub


''''''''''''''' Deprecated SessionList subroutines
'' Deprecated
'Private Sub SessionListUpdateSession(SessToUpdate As Session) As Boolean 'ignore
'	Dim FoundInList As Boolean = False
'	For Each OnePair As SortableSessPair In CurSortSessList
'		Dim OneSess As Session = OnePair.WrappedSession
'		If ((OneSess.GetSessionId == SessToUpdate.GetSessionId) And (OneSess.GetSessionAthleteId == SessToUpdate.GetSessionAthleteId)) Then
'			FoundInList = True
'			Exit
'		End If
'	Next
'	If (Not(FoundInList)) Then
'		' not in cur session list
'		Return False
'	End If
'	
'	Dim ExistingSess As Session
'	ExistingSess = DataFactory.GetDataManager.SessionGetForAthleteAndSessionId(SessToUpdate.GetSessionId, SessToUpdate.GetSessionAthleteId)
'	If (ExistingSess == Null) Then
'		Return False
'	End If
'
'	If (Not(DataFactory.GetDataManager.SessionCreate(SessToUpdate, True, False))) Then
'		Return False
'	End If
'
'	OneSess.AssignFrom(SessToUpdate)
'	Return True
'	
'End Sub
'
'' Delete a Session from the list of current sessions and also delete it from the persistent storage
'' Deprecated
'Private Sub SessionListDeleteSession(SessToDelete As Session) As Boolean 'ignore
'	Dim FoundInList As Boolean = False
'	Dim SessIndex As Int = 0
'	For SessIndex = 0 To CurSortSessList.Size-1
'		Dim OnePair As SortableSessPair =  CurSortSessList.Get(SessIndex)
'		Dim OneSess As Session = OnePair.WrappedSession
'		If ((OneSess.GetSessionId == SessToDelete.GetSessionId) And (OneSess.GetSessionAthleteId == SessToDelete.GetSessionAthleteId)) Then
'			FoundInList = True
'			Exit
'		End If
'	Next
'	If (Not(FoundInList)) Then
'		' not in cur session list
'		Return False
'	End If
'	
'	If (Not(DataFactory.GetDataManager.SessionDeleteForId(SessToDelete.GetSessionId, SessToDelete.GetSessionAthleteId))) Then
'		Return False
'	End If
'
'	CurSortSessList.RemoveAt(SessIndex)
'	
'	Return True
'	
'End Sub
'
'' Delete a session from the current list of sessions and form the persistant session storage
'' AthId must be the athlete that owns the session in the current session list.
'' Returns true if works or false if doesn't work (for example ath id in session 
'' doesn't match the athid passed.
'' Deprecated
'Private Sub SessionListDeleteSessionById(SessId As String, AthId As String) As Boolean
'	Dim FoundInList As Boolean = False
'	Dim SessIndex As Int = 0
'	For SessIndex = 0 To CurSortSessList.Size-1
'		Dim OnePair As SortableSessPair = CurSortSessList.Get(SessIndex)
'		Dim OneSess As Session = OnePair.WrappedSession
'		If ((OneSess.GetSessionId == SessId) And (OneSess.GetSessionAthleteId == AthId)) Then
'			FoundInList = True
'			Exit
'		End If
'	Next
'	If (Not(FoundInList)) Then
'		' not in cur session list
'		Return False
'	End If
'	
'	If (Not(DataFactory.GetDataManager.SessionDeleteForId(SessId, AthId))) Then
'		Return False
'	End If
'
'	CurSortSessList.RemoveAt(SessIndex)
'	Return True
'End Sub
'
'
'' Create a list of SessIdTicksPair and returns it
'' If SortAssending is True then sort the list by date assending
'' If SortAssending is False then sort in descending order
'' Deprecated
'Private Sub SessionListGetSortedPairList(SortAscending As Boolean) As List
'	Dim PairList As List
'	PairList.Initialize
'	
'	For Each SortPair As SortableSessPair In CurSortSessList
'		Dim Pair As SessIdTicksPair
'		Pair.Initialize
'		Pair.SessId = SortPair.WrappedSession.GetSessionId
'		Pair.SessStartTicks = SortPair.WrappedSession.GetDateTimeTicks
'		PairList.Add(Pair)
'	Next
'	
'	PairList.SortType("SessStartTicks", SortAscending)
'	Return PairList
'End Sub
'
'
'
'' finds the NumSessionsToDelete oldest sessions and deletes them from the list and 
'' also deletes them from persistent storage.  Note this method does not depend
'' on the internal order that is maintained by the CurSortSessList so that list can be
'' sorted in different ways in the future and it won't affect this subroutine.
'' Returns -1 if error prevented any sessions from being deleted
'' or the number of sessions that were deleted
'' Deprecated
'Private Sub SessionListDeleteOldest(NumSessionsToDelete As Int) As Int 'ignore
'	LogInfoUtil("Utilities, SessionListDeleteOldest deleting " & NumSessionsToDelete)
'	Dim SortedPairList As List = SessionListGetSortedPairList(True)
'	
'	Dim AthId As String = CurAthlete.GetAthleteId
'	If ((ImpStr.StrNullOrEmpty(AthId)) Or (AthId == AppConsts.ATHLETE_INVALID_ID)) Then
'		Return -1
'	End If
'	
'	Dim RealNumberSessionsToDelete As Int = Min(NumSessionsToDelete, CurSortSessList.Size)
'	Dim DeletedCount As Int = 0
'	Dim ListIndex As Int
'	For ListIndex = 0 To (RealNumberSessionsToDelete - 1)
'		Dim Pair As SessIdTicksPair
'		Pair = SortedPairList.Get(ListIndex)
'		If (SessionListDeleteSessionById(Pair.SessId, AthId)) Then
'			DeletedCount = DeletedCount + 1
'		End If
'	Next
'	
'	Return DeletedCount
'End Sub
'
'
'' Loads a list of sessions for the current athlete from the data store
'' returns the number of sessions loaded from DB
'' Deprecated
'Private Sub SessionListLoadForCurrentAthleteFromDb(ClearListFirst As Boolean) As Int 'ignore
'
'	' First Clear all athletes from the list
'	If (ClearListFirst) Then
'		CurSortSessList.Clear()
'	End If
'
'	' Get All Sessions from the persistent storage into the current sessions list
'	Dim AthSessList As List
'	AthSessList.Initialize
'	If (Not(CurAthlete.GetAthleteId == AppConsts.ATHLETE_INVALID_ID)) Then
'		' we have a real ID so load sessions
'		DataFactory.GetDataManager().SessionGetAllForAthlete(CurAthlete, AthSessList)
'		LogInfoUtil("Loaded " & AthSessList.Size & " sessions for athlete " & CurAthlete.GetAthleteId)
'		
'		For Each OneSess As Session In AthSessList
'			SessionListAddSession(OneSess, False)
'		Next
'		SessionListSortIt
'	End If
'	
'	' return the size of the list (the number of athletes that were retrieved)
'	Return AthSessList.Size
'	
'End Sub
'
'' Add a session to the internal Sorted list of SortableSessPair instances
'' This is the only way a session should be added to the current session list
'' Deprecated
'Private Sub SessionListAddSession(SessToAdd As Session, SortIt As Boolean)
'	Dim OnePair As SortableSessPair
'	OnePair.Initialize
'	OnePair.WrappedSession = SessToAdd
'	OnePair.SortField = SessToAdd.GetDateTimeTicks
'	CurSortSessList.Add(OnePair)
'	
'	If (SortIt) Then
'		SessionListSortIt
'	End If
'End Sub
'
'' Sort the current sortable session list of SortableSessPair instances
'' This is the only way we should be sorting the list
'' Deprecated
'Private Sub SessionListSortIt
'	CurSortSessList.SortType("SortField", False)
'End Sub
'
'' Returns the size of the current session list
'' Deprecated
'Private Sub SessionListGetSize As Int 'ignore
'	' Gets the number of sessions in the list
'	Return CurSortSessList.Size
'End Sub
'
'
'' Return a list of sessions that are sorted in the internal order we 
'' maintain in the CurSortSessList List
'' Deprecated
'Private Sub SessionListGetSortedSessions As List 'ignore
'	Dim SortedSessList As List
'	SortedSessList.Initialize
'	
'	For Each OnePair As SortableSessPair In CurSortSessList
'		SortedSessList.Add(OnePair.WrappedSession)
'	Next
'	
'	Return SortedSessList
'End Sub
'
'' copy the most recent session in the current session list to 
'' The destination session (DestSess)
'' If it works return true.  
'' If There are no sessions in the current session list or if an error occurs return False
'' Deprecated
'Private Sub SessionListCopyMostRecent(DestSess As Session) As Boolean 'ignore
'	
'	If ((DestSess == Null) Or (Not(DestSess.IsInitialized)) Or (CurSortSessList.Size <= 0)) Then
'		Return False
'	End If
'
'	Dim RetVal As Boolean
'	RetVal = DestSess.AssignFrom(CurSortSessList.Get(0).As(SortableSessPair).WrappedSession)
'	Return RetVal
'	
'End Sub
'

'-----------------------------------------------------------------
' Processes the selected/captured profile image and saves it as
' the current athlete’s profile picture in internal storage / DB.
'-----------------------------------------------------------------
Public Sub AthleteCurrentSaveProfilePicToDb(Result As MediaChooserResult)
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	DataMgr.AthleteSaveProfilePicForId(CurAthlete.GetAthleteId, Result.MediaDir, Result.MediaFile)
End Sub

'-----------------------------------------------------------------
' Deletes the current athlete’s profile picture from storage.
'-----------------------------------------------------------------
Sub AthleteCurrentDeleteProfilePic
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	DataMgr.AthleteDeleteProfilePicForId(CurAthlete.GetAthleteId)
End Sub

'-----------------------------------------------------------------
' Checks whether the current athlete has a profile picture saved.
' Returns True if the profile picture exists; otherwise False.
'-----------------------------------------------------------------
Public Sub AthleteCurrentProfilePicExists As Boolean
	Return AthleteProfilePicExists(CurAthlete)
End Sub

'-----------------------------------------------------------------
' Loads and returns the athlete avatar bitmap.
' Priority:
' 1) Temporary image result (e.g. newly captured or selected photo)
'    with rotation fixed.
' 2) Saved avatar image from internal storage.
' Returns an uninitialized Bitmap if no image is found.
'-----------------------------------------------------------------
Public Sub AthleteCurrentProfilePicBitmap(TempProfilePic As MediaChooserResult) As Bitmap
	If TempProfilePic <> Null Then
		If ImageHelper.CheckTempProfilePicExistsForMediaChooserResult(TempProfilePic) Then
			Dim bmp As Bitmap = ImageHelper.GetTempProfilePicDataForMediaChooserResult(TempProfilePic)
			bmp = ImageHelper.FixRotationWithoutExif(bmp)
			Return bmp
		End If
	End If
	
	Return AthleteProfilePicBitmap(CurAthlete)
End Sub

'==============================================================
' Checks whether a saved profile picture exists for the given athlete.
'
' This method queries the DataManager using the athlete's unique ID.
'
' Parameters:
'   Ath (Athlete) - Athlete object to check.
'
' Returns:
'   Boolean - True if a profile picture exists, otherwise False.
'==============================================================
Public Sub AthleteProfilePicExists(Ath As Athlete) As Boolean
	'Get DataManager instance (handles athlete data storage)
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	
	'Check if profile picture exists for this athlete ID
	Return DataMgr.AthleteProfilePicExistsForId(Ath.GetAthleteId)
End Sub


'==============================================================
' Loads and returns the athlete's saved profile picture as a Bitmap.
'
' If the athlete does not have a saved profile picture, this method
' returns an uninitialized / empty Bitmap.
'
' NOTE:
'   Always call AthleteProfilePicExists(Ath) first if you need to
'   guarantee that a valid bitmap is returned.
'
' Parameters:
'   Ath (Athlete) - Athlete object to load the profile picture for.
'
' Returns:
'   Bitmap - The athlete's profile picture bitmap (empty if not found).
'==============================================================
Public Sub AthleteProfilePicBitmap(Ath As Athlete) As Bitmap
	'Get DataManager instance (handles athlete data storage)
	Dim DataMgr As DataManager = DataFactory.GetDataManager
	
	'Bitmap result (will be empty if no profile picture exists)
	Dim bmp As Bitmap
	
	'Return empty bitmap if profile picture does not exist
	If AthleteProfilePicExists(Ath) = False Then
		Return bmp
	End If
	
	'Load and return profile picture bitmap from storage
	bmp = DataMgr.AthleteProfilePicDataForId(Ath.GetAthleteId)
	Return bmp
End Sub