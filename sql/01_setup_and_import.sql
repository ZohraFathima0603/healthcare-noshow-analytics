CREATE DATABASE IF NOT EXISTS healthcare_noshow_db;
USE healthcare_noshow_db;

DROP TABLE IF EXISTS appointments;

CREATE TABLE appointments (
    Appointment_ID BIGINT PRIMARY KEY,
    Patient_ID BIGINT,
    Gender VARCHAR(10),
    Age INT,
    Age_Group VARCHAR(30),
    Neighbourhood VARCHAR(100),
    Scheduled_Date DATE,
    Appointment_Date DATE,
    Appointment_Weekday VARCHAR(15),
    Lead_Time_Days INT,
    Lead_Time_Bucket VARCHAR(25),
    Scholarship TINYINT,
    Hypertension TINYINT,
    Diabetes TINYINT,
    Alcoholism TINYINT,
    Handicap TINYINT,
    SMS_Received TINYINT,
    No_Show VARCHAR(5),
    No_Show_Flag TINYINT
);

SELECT 
    COUNT(*) AS Total_Appointments,
    SUM(No_Show_Flag) AS Total_No_Shows,
    ROUND(AVG(No_Show_Flag) * 100, 2) AS No_Show_Rate_Pct
FROM appointments;
