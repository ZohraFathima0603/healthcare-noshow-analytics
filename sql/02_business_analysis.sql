USE healthcare_noshow_db;

-- 1. Executive KPI Summary
SELECT 
    COUNT(*) AS Total_Appointments,
    SUM(CASE WHEN No_Show_Flag = 0 THEN 1 ELSE 0 END) AS Attended_Appointments,
    SUM(No_Show_Flag) AS Missed_Appointments,
    ROUND(AVG(No_Show_Flag) * 100, 2) AS Overall_No_Show_Pct,
    ROUND(AVG(Lead_Time_Days), 1) AS Avg_Lead_Time_Days
FROM appointments;

-- 2. Scheduling Lead Time Impact on No-Show Rate
SELECT 
    Lead_Time_Bucket,
    COUNT(*) AS Total_Appointments,
    SUM(No_Show_Flag) AS Missed_Appointments,
    ROUND(AVG(No_Show_Flag) * 100, 2) AS No_Show_Rate_Pct
FROM appointments
GROUP BY Lead_Time_Bucket
ORDER BY FIELD(Lead_Time_Bucket, 'Same Day (0d)', '1-7 Days', '8-30 Days', '30+ Days');

-- 3. SMS Reminder Effectiveness Across Lead Time Buckets
SELECT 
    Lead_Time_Bucket,
    CASE WHEN SMS_Received = 1 THEN 'SMS Sent' ELSE 'No SMS' END AS Reminder_Status,
    COUNT(*) AS Total_Appointments,
    ROUND(AVG(No_Show_Flag) * 100, 2) AS No_Show_Rate_Pct
FROM appointments
WHERE Lead_Time_Bucket <> 'Same Day (0d)'
GROUP BY Lead_Time_Bucket, SMS_Received
ORDER BY FIELD(Lead_Time_Bucket, '1-7 Days', '8-30 Days', '30+ Days'), Reminder_Status;

-- 4. Age Group & Chronic Condition Risk Segmentation
SELECT 
    Age_Group,
    COUNT(*) AS Total_Appointments,
    ROUND(AVG(No_Show_Flag) * 100, 2) AS No_Show_Rate_Pct,
    ROUND(AVG(CASE WHEN Hypertension = 1 OR Diabetes = 1 THEN No_Show_Flag END) * 100, 2) AS Chronic_Patient_No_Show_Pct
FROM appointments
GROUP BY Age_Group
ORDER BY No_Show_Rate_Pct DESC;

-- 5. Clinic Capacity Loss by Day of Week
SELECT 
    Appointment_Weekday,
    COUNT(*) AS Total_Appointments,
    SUM(No_Show_Flag) AS Lost_Slots,
    ROUND(AVG(No_Show_Flag) * 100, 2) AS No_Show_Rate_Pct
FROM appointments
GROUP BY Appointment_Weekday
ORDER BY FIELD(Appointment_Weekday, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday');