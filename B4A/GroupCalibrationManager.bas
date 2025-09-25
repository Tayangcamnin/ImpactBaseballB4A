B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
' Single-window, group-based calibration manager.
' Collects samples for selected muscles over a duration, computes avgMin/avgMax/mean (with tail trimming),
' and can persist/load profiles and build frames to apply them - likely useful if calibrating mutiple users

Sub Process_Globals
    Type MuscleStat(muscleId As Int, avgMin As Float, avgMax As Float, mean As Float, sampleCount As Int)
    Type CalibrationProfile(id As String, name As String, garment As String, durationMs As Int, tailPct As Float, createdAt As Long, muscles As List)
    Type MuscleCalibration(muscleId As Int, avgMin As Float, avgMax As Float, mean As Float, sampleCount As Int)
    Type SessionState(active As Boolean, devNum As Int, garment As String, durationMs As Int, tailPct As Float, _
        startMs As Long, selected As List, buffers As Map, lastVals As Map, minSoFar As Map, maxSoFar As Map, lastLogMs As Long)
    ' buffers: muscleId -> List of Float samples
    Private sessions As Map ' key: devNum -> SessionState
    Private Const DEFAULT_DURATION_MS As Int = 10000
    Private Const DEFAULT_TAIL_PCT As Float = 0.05
    Private Const MAX_MUSCLES As Int = 5
    Private Const LIVE_LOG_INTERVAL_MS As Int = 250
    Public LiveLog As Boolean = False
End Sub

' Initialize internal session map; safe to call repeatedly before using other APIs.
Public Sub Init
    If sessions.IsInitialized = False Then sessions.Initialize
End Sub

' Start a new group-calibration window for the given device and set of muscle IDs.
Public Sub Begin(devNum As Int, garment As String, selectedMuscles As List, durationMs As Int, tailPct As Float)
    Init
    If durationMs <= 0 Then durationMs = DEFAULT_DURATION_MS
    If tailPct <= 0 Or tailPct >= 0.5 Then tailPct = DEFAULT_TAIL_PCT
    If selectedMuscles.IsInitialized = False Or selectedMuscles.Size = 0 Then Return
    If selectedMuscles.Size > MAX_MUSCLES Then
        Log("GroupCalibration: limiting selection to first " & MAX_MUSCLES)
        Do While selectedMuscles.Size > MAX_MUSCLES
            selectedMuscles.RemoveAt(selectedMuscles.Size - 1)
        Loop
    End If
    Dim st As SessionState
    st.Initialize
    st.active = True
    st.devNum = devNum
    st.garment = garment
    st.durationMs = durationMs
    st.tailPct = tailPct
    st.startMs = DateTime.Now
    st.selected.Initialize
    For i = 0 To selectedMuscles.Size - 1
        st.selected.Add(selectedMuscles.Get(i))
    Next
    st.buffers.Initialize
    For Each mid As Int In st.selected
        Dim lst As List : lst.Initialize
        st.buffers.Put(mid, lst)
        If st.lastVals.IsInitialized = False Then st.lastVals.Initialize
        If st.minSoFar.IsInitialized = False Then st.minSoFar.Initialize
        If st.maxSoFar.IsInitialized = False Then st.maxSoFar.Initialize
        st.lastVals.Put(mid, -1)
        st.minSoFar.Put(mid, 1e9)
        st.maxSoFar.Put(mid, -1e9)
    Next
    st.lastLogMs = DateTime.Now
    sessions.Put(devNum, st)
End Sub

' Returns True while the specified device is actively collecting samples.
Public Sub IsActive(devNum As Int) As Boolean
    If sessions.ContainsKey(devNum) = False Then Return False
    Dim st As SessionState = sessions.Get(devNum)
    Return st.active
End Sub

' Milliseconds elapsed since Begin was called for this device (0 if no session).
Public Sub ElapsedMs(devNum As Int) As Int
    If sessions.ContainsKey(devNum) = False Then Return 0
    Dim st As SessionState = sessions.Get(devNum)
    Return DateTime.Now - st.startMs
End Sub

' Helper to test whether the collection window duration has been reached.
Public Sub IsExpired(devNum As Int) As Boolean
    If sessions.ContainsKey(devNum) = False Then Return True
    Dim st As SessionState = sessions.Get(devNum)
    Return (DateTime.Now - st.startMs) >= st.durationMs
End Sub

' Stop collecting samples for the device without clearing buffered data.
Public Sub Stop(devNum As Int)
    If sessions.ContainsKey(devNum) = False Then Return
    Dim st As SessionState = sessions.Get(devNum)
    st.active = False
    sessions.Put(devNum, st)
End Sub

' Feed raw EMG bytes (27 channels) from the device for ongoing sessions.
' Only selected muscles for the session's garment are sampled.
' Append a fresh EMG packet to any active sessions (call on every EMG update).
Public Sub FeedEmg(devNum As Int, data() As Byte)
    If sessions.ContainsKey(devNum) = False Then Return
    Dim st As SessionState = sessions.Get(devNum)
    If st.active = False Then Return
    Dim n As Int = Min(data.Length, 27)
    ' For each selected muscle, map to channel index and append value
    For Each mid As Int In st.selected
        Dim ch As Int = MuscleToChannel(st.garment, mid)
        If ch >= 0 And ch < n Then
            Dim v As Float = Bit.And(0xFF, data(ch))
            Dim lst As List = st.buffers.Get(mid)
            lst.Add(v)
            ' track last value and min/max so far for live logging
            Dim curMin As Float = st.minSoFar.Get(mid)
            Dim curMax As Float = st.maxSoFar.Get(mid)
            If v < curMin Then curMin = v
            If v > curMax Then curMax = v
            st.lastVals.Put(mid, v)
            st.minSoFar.Put(mid, curMin)
            st.maxSoFar.Put(mid, curMax)
        End If
    Next
    ' live log throttle - turn off for less verbose logging
    If LiveLog Then
        Dim now As Long = DateTime.Now
        If now - st.lastLogMs >= LIVE_LOG_INTERVAL_MS Then
            Dim sb As StringBuilder : sb.Initialize
            sb.Append("GC live dev=").Append(devNum).Append(": ")
            Dim first As Boolean = True
            For Each mid As Int In st.selected
                If first = False Then sb.Append(" | ")
                first = False
                Dim lv As Float = st.lastVals.Get(mid)
                Dim lmin As Float = st.minSoFar.Get(mid)
                Dim lmax As Float = st.maxSoFar.Get(mid)
                sb.Append(mid).Append("=").Append(lv).Append(" (min=").Append(lmin).Append(", max=").Append(lmax).Append(")")
            Next
            Log(sb.ToString)
            st.lastLogMs = now
        End If
    End If
    sessions.Put(devNum, st)
End Sub

Private Sub MuscleToChannel(garment As String, muscleId As Int) As Int
    If garment = "Shirt" Then
        If muscleId >= 1 And muscleId <= 15 Then Return (muscleId - 1)
    Else If garment = "Pants" Then
        If muscleId >= 16 And muscleId <= 27 Then Return (muscleId - 16)
    End If
    Return -1
End Sub

' Compute avgMin/avgMax/mean stats for each selected muscle; keys are muscle IDs.
Public Sub ComputeStats(devNum As Int) As Map
    Dim out As Map : out.Initialize ' muscleId -> MuscleStat
    If sessions.ContainsKey(devNum) = False Then Return out
    Dim st As SessionState = sessions.Get(devNum)
    For Each mid As Int In st.selected
        Dim lst As List = st.buffers.Get(mid)
        Dim ms As MuscleStat = StatsForList(lst, st.tailPct, mid)
        out.Put(mid, ms)
    Next
    Return out
End Sub

Private Sub StatsForList(lst As List, tailPct As Float, muscleId As Int) As MuscleStat
    Dim ms As MuscleStat
    ms.Initialize
    ms.muscleId = muscleId
    If lst.IsInitialized = False Or lst.Size = 0 Then Return ms
    Dim n As Int = lst.Size
    Dim sum As Double = 0
    For i = 0 To n - 1
        sum = sum + lst.Get(i)
    Next
    Dim mean As Float = sum / n
    Dim k As Int = Max(1, Floor(n * tailPct))
    If k > n Then k = n
    Dim lowMean As Float = MeanOfKSmallest(lst, k)
    Dim highMean As Float = MeanOfKLargest(lst, k)
    ms.mean = mean
    ms.avgMin = lowMean
    ms.avgMax = highMean
    ms.sampleCount = n
    Return ms
End Sub

Private Sub MeanOfKSmallest(lst As List, k As Int) As Float
    ' Maintain a fixed-size buffer of current K smallest values (descending order)
    Dim buf(k) As Float
    For i = 0 To k - 1
        buf(i) = 1e9
    Next
    For i = 0 To lst.Size - 1
        Dim v As Float = lst.Get(i)
        ' Find position to insert if v is smaller than current max in buf
        Dim maxIdx As Int = 0, maxVal As Float = buf(0)
        For j = 1 To k - 1
            If buf(j) > maxVal Then
                maxVal = buf(j)
                maxIdx = j
            End If
        Next
        If v < maxVal Then
            buf(maxIdx) = v
        End If
    Next
    Dim count As Int = 0
    Dim sum As Double = 0
    For i = 0 To k - 1
        If buf(i) < 1e9 Then
            count = count + 1
            sum = sum + buf(i)
        End If
    Next
    If count = 0 Then Return 0
    Return sum / count
End Sub

Private Sub MeanOfKLargest(lst As List, k As Int) As Float
    ' Maintain a fixed-size buffer of current K largest values (ascending order)
    Dim buf(k) As Float
    For i = 0 To k - 1
        buf(i) = -1e9
    Next
    For i = 0 To lst.Size - 1
        Dim v As Float = lst.Get(i)
        ' Find position to insert if v is larger than current min in buf
        Dim minIdx As Int = 0, minVal As Float = buf(0)
        For j = 1 To k - 1
            If buf(j) < minVal Then
                minVal = buf(j)
                minIdx = j
            End If
        Next
        If v > minVal Then
            buf(minIdx) = v
        End If
    Next
    Dim count As Int = 0
    Dim sum As Double = 0
    For i = 0 To k - 1
        If buf(i) > -1e9 Then
            count = count + 1
            sum = sum + buf(i)
        End If
    Next
    If count = 0 Then Return 0
    Return sum / count
End Sub

' NPS: moving to CI_CoreInterface
'' Build list of frames to apply stats (avgMin/avgMax) for a set of muscles
'' Convert a stats map (as returned by ComputeStats) into CMD frames to send to the device.
'Public Sub BuildFramesFromStats(stats As Map) As List
'    Dim lst As List : lst.Initialize
'    For Each mid As Int In stats.Keys
'        Dim ms As MuscleStat = stats.Get(mid)
'        Dim f() As Byte = CoreImpact.BuildCalibrateMuscleFrame(mid, ms.avgMin, ms.avgMax)
'        If f <> Null Then lst.Add(f)
'    Next
'    Return lst
'End Sub
'

