# Dual Garment Model Sensor Layout
There is a separate sensor layout for pitching and hitting garments.  In both cases there is a top and bottom garment and the top and bottom each 
have their own Core device which connects via BLE to the app.  Each Core device has up to 15 EMG sensors that it can report to the app.  The Core 
device reports values for each sensor and is usually referenced by its sensor number when reporting its value to the app. The sensors
layouts and numbers for the hitting and pitching garments are shown below.  The number of each sensor that is labeled __"body+ Core AD No:"__ is the 
relevant number which the Core will report to the app however it needs to converted from a one based index to a zero based index (see numbers in green circles below) which is how the app refers to it.

**$${\color{red}Important-Note}$$**, the following sensors are known to be reversed in at least some **hitting garments** such that what is denoted as a right muscle in the original document are the left muscle on the actual garment and vice versa: **Delt, Pec, Trap, Forearm** 

The zero based sensor IDs in the green circles below take these reversals into account.  These zero based sensor IDs are what is used in the app.

|Hitting Top Front|
|-------|
| ![image](dual_garment_hitter_top_front.png) |



|Hitting Top Back|
|-------|
| ![image](dual_garment_hitter_top_back.png) |


|Hitting Bottom Front|
|-------|
| ![image](dual_garment_hitter_bottom_front.png) |


|Hitting Bottom Back|
|-------|
| ![image](dual_garment_hitter_bottom_back.png) |

-------

|Pitching Top Front|
|-------|
| ![image](dual_garment_pitcher_top_front.png) |


|Pitching Top Back|
|-------|
![image](dual_garment_pitcher_top_back.png)


|Pitching Bottom Front|
|-------|
| ![image](dual_garment_pitcher_bottom_front.png) |


|Pitching Bottom Back|
|-------|
| ![image](dual_garment_pitcher_bottom_back.png) |





