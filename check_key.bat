@echo off
cd ..\..
IF EXIST "impact_baseball_upload.keystore" (
	Echo "Found kestore"
) ELSE (
	Echo "MISSING KEYSTORE, put impact_baseball_upload.keystore in root and set in IDE (menu: tools->private sign key)"
	Exit /B -1
)
Exit
