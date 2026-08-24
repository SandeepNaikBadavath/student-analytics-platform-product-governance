# BI Dimensional Data Model & Analytics Specification

## 1. Dimensional Architecture (Star Schema)
* **Fact Table:** `Fact_Student_Academic_Performance` (Enrollment_Key, Student_Key, Course_Key, Term_Key, Department_Key, GPA, Attendance_Rate, Fee_Paid_Amount, Credits_Earned, Drop_Risk_Flag)
* **Dimension Tables:**
  * `Dim_Student` (Student_Key, Student_ID, Gender, Admission_Tier, Major, Cohort_Year)
  * `Dim_Course` (Course_Key, Course_ID, Course_Name, Credits, Department_ID, Prereq_Required)
  * `Dim_Term` (Term_Key, Academic_Year, Semester, Term_Start_Date, Term_End_Date)
  * `Dim_Department` (Department_Key, Department_ID, Faculty_Name, Dean_Name)

## 2. Core DAX & Analytics Measures

### Student Retention Rate (%)
```dax
Student_Retention_Rate = 
VAR ReturningStudents = CALCULATE(DISTINCTCOUNT(Fact_Student_Academic_Performance[Student_Key]), Dim_Term[Semester] = "Spring 2026")
VAR InitialStudents = CALCULATE(DISTINCTCOUNT(Fact_Student_Academic_Performance[Student_Key]), Dim_Term[Semester] = "Fall 2025")
RETURN
DIVIDE(ReturningStudents, InitialStudents, 0) * 100
```

### At-Risk Student Count
```dax
At_Risk_Student_Cohort = 
CALCULATE(
    DISTINCTCOUNT(Fact_Student_Academic_Performance[Student_Key]),
    Fact_Student_Academic_Performance[GPA] < 2.5 || Fact_Student_Academic_Performance[Attendance_Rate] < 0.75
)
```

### Production Incident MTTR (Hours)
```dax
Incident_MTTR_Hours = 
AVERAGEX(
    Fact_Incident_Log,
    DATEDIFF(Fact_Incident_Log[Created_Timestamp], Fact_Incident_Log[Resolved_Timestamp], MINUTE) / 60.0
)
```
