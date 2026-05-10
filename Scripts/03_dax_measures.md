# 03 Power BI DAX Measures & Business Logic

This document outlines the advanced DAX (Data Analysis Expressions) formulas used to power the **Autonomous-UAV-Analytics** dashboard. These measures transform raw telemetry and detection logs into high-level tactical KPIs.

---

### 1. VSLAM Failure Rate (%)
**Business Logic:** This measure calculates the percentage of total flight time where the Visual SLAM (Autonomous Navigation) system was inactive. A high percentage indicates areas of high visual noise or sensor malfunction.

```dax
VSLAM Failure Rate % = 
VAR TotalLogs = COUNTROWS('telemetry_logs')
VAR FailedLogs = CALCULATE(
    COUNTROWS('telemetry_logs'),
    'telemetry_logs'[vslam_active] = FALSE()
)
RETURN 
DIVIDE(FailedLogs, TotalLogs, 0)
```

### 2. Total Flight Time (Hours)
**Business Logic:** Since the system captures telemetry at a 1Hz frequency (1 log per second), we derive the total operational hours by counting the total rows and normalizing them into a time-based format (Seconds / 3600).

```dax
Total Flight Time (Hours) = 
VAR TotalFlightSeconds = COUNTROWS('telemetry_logs')
RETURN 
DIVIDE(TotalFlightSeconds, 3600, 0)
```

### 3. Critical Temperature Events
**Business Logic:** This metric counts the number of telemetry logs where the companion computer (Raspberry Pi) exceeded the 80°C safety threshold. It helps identify missions at risk of thermal throttling.

```dax
Critical Temperature Events = 
CALCULATE(
    COUNTROWS('telemetry_logs'),
    'telemetry_logs'[pi_cpu_temp_c] > 80
)
```

### 4. Reliable Detections (>90%)
**Business Logic:** To ensure high-precision reconnaissance, this measure filters out low-confidence AI hits, counting only detections where the YOLO model reported a confidence score of 0.90 or higher.

```dax
Reliable Detections = 
CALCULATE(
    COUNTROWS('ai_detections'),
    'ai_detections'[yolo_confidence] >= 0.90
)
```