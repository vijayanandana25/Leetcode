# Write your MySQL query statement below
WITH week_meeting_hours AS (
    SELECT
        employee_id,
        YEAR(meeting_date) AS year,
        WEEK(meeting_date, 1) AS week,
        SUM(duration_hours) AS hours
    FROM meetings
    GROUP BY employee_id, year, week
),
overbooked_weeks AS (
    SELECT 
        employee_id,
        year,
        week,
        hours
    FROM week_meeting_hours
    WHERE hours > 20
),
employee_week_counts AS (
    SELECT 
        employee_id,
        COUNT(*) AS overbooked_count
    FROM overbooked_weeks
    GROUP BY employee_id
    HAVING COUNT(*) >= 2
)
SELECT 
    E.employee_id,
    E.employee_name,
    E.department,
    EWC.overbooked_count AS meeting_heavy_weeks
FROM employees E
JOIN employee_week_counts EWC
    ON E.employee_id = EWC.employee_id
ORDER BY meeting_heavy_weeks DESC, employee_name ASC;