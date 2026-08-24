-- ========================================================================
-- PRODUCTION ROOT CAUSE INVESTIGATION SCRIPTS: STUDENT ANALYTICS PLATFORM
-- Author: Senior Product Analyst
-- Database: PostgreSQL / SQL Server
-- ========================================================================

-- 1. Identify Students with Active Enrollment but Inactive LMS Access (Sync Failure)
SELECT 
    e.student_id,
    s.student_name,
    e.course_id,
    c.course_name,
    e.enrollment_date,
    l.lms_access_status,
    l.last_sync_timestamp
FROM sis_enrollments e
INNER JOIN students s ON e.student_id = s.student_id
INNER JOIN courses c ON e.course_id = c.course_id
LEFT JOIN lms_user_access l ON e.student_id = l.student_id AND e.course_id = l.course_id
WHERE e.enrollment_status = 'ACTIVE'
  AND (l.lms_access_status IS NULL OR l.lms_access_status = 'INACTIVE');

-- 2. Detect Fee Payment Discrepancies vs Course Allocation
SELECT 
    f.student_id,
    s.student_name,
    SUM(f.amount_paid) AS total_paid,
    SUM(f.total_fee_due) AS total_due,
    COUNT(DISTINCT e.course_id) AS enrolled_courses_count,
    CASE 
        WHEN SUM(f.amount_paid) < SUM(f.total_fee_due) AND COUNT(DISTINCT e.course_id) > 0 THEN 'OVER_ALLOCATED_UNPAID'
        WHEN SUM(f.amount_paid) >= SUM(f.total_fee_due) AND COUNT(DISTINCT e.course_id) = 0 THEN 'PAID_NOT_ENROLLED'
        ELSE 'CONSISTENT'
    END AS reconciliation_status
FROM student_financials f
JOIN students s ON f.student_id = s.student_id
LEFT JOIN sis_enrollments e ON f.student_id = e.student_id AND e.enrollment_status = 'ACTIVE'
GROUP BY f.student_id, s.student_name
HAVING SUM(f.amount_paid) < SUM(f.total_fee_due) AND COUNT(DISTINCT e.course_id) > 0;

-- 3. Identify At-Risk Students based on Attendance and Grade Thresholds
WITH StudentRiskAnalysis AS (
    SELECT 
        s.student_id,
        s.department_id,
        AVG(g.grade_point) AS cumulative_gpa,
        AVG(a.attendance_percentage) AS avg_attendance,
        DATEDIFF(DAY, MAX(l.last_login_date), GETDATE()) AS days_since_last_lms_activity
    FROM students s
    JOIN student_grades g ON s.student_id = g.student_id
    JOIN student_attendance a ON s.student_id = a.student_id
    LEFT JOIN lms_login_logs l ON s.student_id = l.student_id
    WHERE s.academic_year = '2025-2026'
    GROUP BY s.student_id, s.department_id
)
SELECT 
    student_id,
    department_id,
    ROUND(cumulative_gpa, 2) AS gpa,
    ROUND(avg_attendance, 2) AS attendance_pct,
    days_since_last_lms_activity,
    'HIGH_DROPOUT_RISK' AS alert_flag
FROM StudentRiskAnalysis
WHERE cumulative_gpa < 2.5 OR avg_attendance < 75.0 OR days_since_last_lms_activity > 14;
