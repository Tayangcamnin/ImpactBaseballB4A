# Body Plus Calibration
Body Plus stored the calibration info on the server and downloaded it for each user.  Below is an example of the json that was downloaded to the app from the server for a user.  
**Note:** The eModulus was used as a multiplier for the max values found during calibration.  The gModulus was used in and advanced calibration mode but its unknown how exactly.  For both eModulus and gModulus its unclear how these values were derived.

# JSON
```
{
    "status": 200,
    "showType": 2,
    "msg": "登录成功",
    "data": {
        "user": {
            "userId": "27604",
            "loginType": "5",
            "mobile": "",
            "email": "yongpan.he@bodyplus.cc",
            "isBeta": "0",
            "nickname": "yongpan.he@bodyplus.cc",
            "avatarUrl": "",
            "qrCodeUrl": "https://mp.weixin.qq.com/cgi-bin/showqrcode?ticket=gQEp7zwAAAAAAAAAAS5odHRwOi8vd2VpeGluLnFxLmNvbS9xLzAycTktbUJZbE5lemkxOUhCYjFGY20AAgR7JuRoAwTwficA",
            "weChat": "0",
            "gender": "1",
            "birth": "1992-04-10",
            "height": "172",
            "weight": "78",
            "profile": "",
            "province": "",
            "city": "",
            "emUser": "",
            "hasCoach": "0",
            "isPerfect": "1",
            "adjustNum": "51",
            "maxHeartRate": ""
        },
        "club": {
            "clubId": "100000",
            "clubName": "训练图腾联盟",
            "clubNum": "1"
        },
        "statis": {
            "train": "7944",
            "run": "0.00",
            "walk": "0.00",
            "bicyc": "0.00",
            "climb": "0.00"
        },
        "app": {
            "newesVn": "4.1.3",
            "packageUrl": "http://f.cdn.bodyplus.cc/uploads/apk/20190625105450.apk",
            "isUpgrade": "0"
        },
        "ble": {
            "newesVn": "7",
            "isBeta": "1",
            "packageUrl": "http://f.cdn.bodyplus.cc/uploads/ble/nrf_0007_160901.zip"
        },
        "iEmg": [
            {
                "muscleId": "1",
                "maxVal": "6912",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "2",
                "maxVal": "7062",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "3",
                "maxVal": "11297",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.69",
                "gModulus": "1.69"
            },
            {
                "muscleId": "4",
                "maxVal": "8645",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "5",
                "maxVal": "8122",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "6",
                "maxVal": "3046",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "7",
                "maxVal": "9655",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "8",
                "maxVal": "8455",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "9",
                "maxVal": "12661",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.69",
                "gModulus": "1.69"
            },
            {
                "muscleId": "10",
                "maxVal": "9271",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "11",
                "maxVal": "9134",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "12",
                "maxVal": "4310",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "13",
                "maxVal": "6946",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "14",
                "maxVal": "8839",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "15",
                "maxVal": "10797",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.3",
                "gModulus": "1.3"
            },
            {
                "muscleId": "16",
                "maxVal": "52684",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "12",
                "gModulus": "1.3"
            },
            {
                "muscleId": "17",
                "maxVal": "2549",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "2",
                "gModulus": "1.3"
            },
            {
                "muscleId": "18",
                "maxVal": "25623",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "2.5",
                "gModulus": "1.3"
            },
            {
                "muscleId": "19",
                "maxVal": "0",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "2",
                "gModulus": "1.3"
            },
            {
                "muscleId": "20",
                "maxVal": "29118",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "12",
                "gModulus": "1.3"
            },
            {
                "muscleId": "21",
                "maxVal": "82866",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "15",
                "gModulus": "1.3"
            },
            {
                "muscleId": "22",
                "maxVal": "37362",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "2",
                "gModulus": "1.88"
            },
            {
                "muscleId": "23",
                "maxVal": "14971",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.5",
                "gModulus": "1.3"
            },
            {
                "muscleId": "24",
                "maxVal": "7400",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "2",
                "gModulus": "1.88"
            },
            {
                "muscleId": "25",
                "maxVal": "13984",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "1.5",
                "gModulus": "1.3"
            },
            {
                "muscleId": "26",
                "maxVal": "43858",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "15",
                "gModulus": "1.3"
            },
            {
                "muscleId": "27",
                "maxVal": "4652",
                "minVal": "0",
                "isAdjust": "1",
                "eModulus": "2.5",
                "gModulus": "1.3"
            }
        ],
        "bindCore": [
            {
                "sn": "1014190135",
                "swVn": "328",
                "hwVn": "276",
                "bleVn": "7",
                "bleName": "BodyPlus",
                "firmSwVn": "328",
                "firmIsBeta": "0",
                "firmAppVerMin": "1.4.0",
                "firmAppVerMax": "4.2.8",
                "firmPackageUrl": "http://f.cdn.bodyplus.cc/uploads/firmware/stm_0114_0148.zip",
                "firmUpdateLog": "修复硬件不休眠的BUG"
            }
        ]
    }
}
```
