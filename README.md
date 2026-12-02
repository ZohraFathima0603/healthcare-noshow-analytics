# 🏥 Healthcare Appointment No-Show & Clinic Capacity Optimization

![Healthcare Appointment No-Show Dashboard](dashboard/Screenshots/healthcare_noshow_dashboard.pdf)

## 1. Executive Summary
Outpatient clinics lose significant physician capacity and operational revenue when patients miss scheduled appointments. In this end-to-end analytics project, I cleaned and analyzed **110,514 medical appointment records** using **Python (Pandas, NumPy)**, **MySQL**, and **Power BI** to uncover the primary behavioral, scheduling, and demographic drivers behind patient no-shows (**20.19% overall no-show rate**) and design data-backed scheduling interventions.

---

## 2. Business Problem & Objectives
* **Quantify Capacity Loss:** Measure overall appointment attendance (`88.2K` attended vs. `22.3K` missed) and identify peak no-show bottlenecks across clinic schedules.
* **Evaluate Scheduling Lead Time:** Determine how the gap between booking date (`Scheduled_Date`) and visit date (`Appointment_Date`) affects patient follow-through.
* **Audit SMS Reminder Impact:** Assess whether automated SMS reminders reduce no-shows across short-term (`1-7 Days`), medium-term (`8-30 Days`), and long-term (`30+ Days`) booking windows.
* **Segment High-Risk Cohorts:** Identify demographic (`Age_Group`), clinical (`Hypertension`, `Diabetes`), weekday, and neighborhood-level patterns to prioritize targeted patient outreach.

---

## 3. Tech Stack & Project Architecture
* **Data Cleaning & Feature Engineering:** Python (`Pandas`, `NumPy`, `unicodedata`) in Jupyter Notebook
* **Database & Business Analysis:** MySQL (`MySQL Workbench`, SQL aggregations, conditional `CASE` segmentation)
* **BI & Visual Storytelling:** Power BI Desktop (`DAX` measures, calculated sorting columns, conditional formatting)

```text
healthcare-noshow-analytics/
├── data/
│   ├── medical_appointments_raw.csv        # Raw Kaggle dataset (110,527 records)
│   └── medical_appointments_cleaned.csv    # Cleaned, ASCII-normalized & feature-engineered dataset
├── notebooks/
│   └── 01_data_cleaning_and_eda.ipynb      # Python data cleaning, outlier removal & bucket engineering
├── sql/
│   ├── 01_setup_and_import.sql             # MySQL database schema & CSV import script
│   └── 02_business_analysis.sql            # 5 core business queries (lead time, SMS, risk cohorts)
├── dashboard/
│   ├── healthcare_noshow_dashboard.pbix    # Interactive single-page Power BI report
│   └── screenshots/
│       └── healthcare_noshow_dashboard.pdf # High-resolution dashboard export
└── README.md
```

---

## 4. Data Cleaning & Feature Engineering (Python)
Using `notebooks/01_data_cleaning_and_eda.ipynb`, the raw dataset (`KaggleV2-May-2016.csv`) underwent structured preprocessing:
* **Schema & Type Standardization:** Renamed misspelled headers (`Hipertension` $\rightarrow$ `Hypertension`, `Handcap` $\rightarrow$ `Handicap`), converted `Patient_ID` from scientific floats to clean `int64` identifiers, and normalized `Handicap` multi-disability flags (`2–4`) to binary (`0`/`1`).
* **Outlier & Anomaly Removal:** Removed invalid age entries (`< 0` or `> 100`) and filtered out erroneous records where `Appointment_Date` preceded `Scheduled_Date` (`Lead_Time_Days < 0`), yielding **110,514 valid records**.
* **ASCII Text Normalization:** Applied `unicodedata` normalization on `Neighbourhood` names to strip Portuguese diacritics and prevent Windows `cp1252` encoding errors during MySQL ingestion.
* **Feature Engineering:** Created `Lead_Time_Days`, `Lead_Time_Bucket` (`Same Day (0d)`, `1-7 Days`, `8-30 Days`, `30+ Days`), `Age_Group` (`Child/Teen (0-17)`, `Young Adult (18-35)`, `Middle-Aged (36-59)`, `Senior (60+)`), `Appointment_Weekday`, and binary `No_Show_Flag`.

---

## 5. Key Analytical Insights (MySQL & Power BI)
* **Baseline Capacity Loss:** Across **110,514** scheduled visits, **22,315 appointments (`20.19%`)** resulted in a no-show, with an average scheduling lead time of **10.2 days**.
* **Lead Time Is the #1 No-Show Driver:** Same-day bookings (`0d`) achieve the highest attendance, whereas no-show rates climb sharply once lead times exceed **7 days** and peak in the **`8-30 Days`** and **`30+ Days`** buckets.
* **SMS Reminders Alone Do Not Offset Long Lead Times:** For advance bookings (`> 0` days), long wait times erode patient commitment even when an SMS reminder is sent—showing that single reminders need to be paired with two-way confirmation or shorter booking horizons.
* **Demographic & Weekday Variance:** Young adults (`18-35`) exhibit higher no-show propensity than senior cohorts (`60+`), while mid-week clinic days carry the highest total volume of lost appointment slots.

---

## 6. Power BI Dashboard & DAX Measures
The single-page executive dashboard (`healthcare_noshow_dashboard.pbix`) tracks **5 core KPIs**, **3 interactive slicers** (`Lead_Time_Bucket`, `SMS Status`, `Age_Group`), and **6 diagnostic visuals** covering lead-time escalation, SMS effectiveness, weekday capacity loss, demographic/chronic risk matrices, and top neighborhoods by missed visits.

### Core DAX Measures
```dax
Total Appointments = COUNT(appointments[Appointment_ID])

Attended Appointments = CALCULATE(COUNT(appointments[Appointment_ID]), appointments[No_Show_Flag] = 0)

Missed Appointments = SUM(appointments[No_Show_Flag])

No-Show Rate % = DIVIDE([Missed Appointments], [Total Appointments], 0)

Avg Lead Time (Days) = AVERAGE(appointments[Lead_Time_Days])
```

### Helper Calculated Columns
```dax
SMS Status = IF(appointments[SMS_Received] = 1, "SMS Sent", "No SMS")

Lead Time Sort = 
SWITCH(
    appointments[Lead_Time_Bucket],
    "Same Day (0d)", 1,
    "1-7 Days", 2,
    "8-30 Days", 3,
    "30+ Days", 4,
    5
)
```

---

## 7. Actionable Clinic Recommendations
1. **Cap Routine Advance Booking Windows:** Restrict non-urgent routine scheduling to a **14-to-21-day horizon** and reserve dedicated daily slots for same-day/next-day triage to capture the highest-attendance cohort.
2. **Implement Tiered SMS Confirmation Workflows:** Replace passive one-way SMS alerts for `8+ Day` appointments with an interactive **72-hour + 24-hour two-way SMS confirmation** (`Reply 1 to Confirm / 2 to Reschedule`) so canceled slots can be backfilled automatically.
3. **Deploy Targeted Overbooking for High-Risk Segments:** Apply controlled predictive overbooking (`5%–8%`) on high-volume weekdays and within high-no-show neighborhoods and `18-35` age cohorts to protect physician utilization.

---

## 8. How to Reproduce This Project
1. **Clone the repository:**
   ```bash
   git clone https://github.com/ZohraFathima0603/healthcare-noshow-analytics.git
   ```
2. **Run Python preprocessing:** Open `notebooks/01_data_cleaning_and_eda.ipynb` in Jupyter Notebook and execute all cells to generate `data/medical_appointments_cleaned.csv`.
3. **Execute SQL scripts:** Run `sql/01_setup_and_import.sql` followed by `sql/02_business_analysis.sql` in MySQL Workbench.
4. **Explore the dashboard:** Open `dashboard/healthcare_noshow_dashboard.pbix` in Power BI Desktop and export your final visual screenshot to `dashboard/screenshots/healthcare_noshow_dashboard.png`.
