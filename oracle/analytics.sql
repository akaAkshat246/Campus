-- Analytical SQL Queries for Rollbook (run after oracle/setup.sql)

-- 1. Total Students
SELECT COUNT(*) AS total_students FROM sp_results;

-- 2. Passed Students
SELECT COUNT(*) AS passed_students FROM sp_results WHERE "Passed" = 1;

-- 3. Failed Students (excluding AB)
SELECT COUNT(*) AS failed_students FROM sp_results WHERE "Grade" = 'F';

-- 4. Absent Students
SELECT COUNT(*) AS absent_students FROM sp_results WHERE "Grade" = 'AB';

-- 5. Overall Pass Percentage
SELECT ROUND(AVG("Passed") * 100, 2) AS pass_percentage FROM sp_results;

-- 6. Overall Average Score & Attendance
SELECT ROUND(AVG("Score"), 2) AS avg_score,
       ROUND(AVG("Attendance"), 2) AS avg_attendance
FROM sp_results;

-- 7. Highest & Lowest Score
SELECT MAX("Score") AS highest_score, MIN("Score") AS lowest_score FROM sp_results;

-- 8. Grade Distribution
SELECT "Grade", COUNT(*) AS student_count
FROM sp_results
GROUP BY "Grade"
ORDER BY CASE "Grade"
    WHEN 'A+' THEN 1 WHEN 'A' THEN 2 WHEN 'B' THEN 3 WHEN 'C' THEN 4
    WHEN 'D' THEN 5 WHEN 'E' THEN 6 WHEN 'F' THEN 7 ELSE 8 END;

-- 9. Section-Wise Performance Summary
SELECT "Section",
       COUNT(*) AS total_students,
       SUM("Passed") AS passed_students,
       ROUND(AVG("Passed") * 100, 2) AS pass_rate,
       ROUND(AVG("Score"), 2) AS avg_score,
       ROUND(AVG("Attendance"), 2) AS avg_attendance,
       SUM("Low") AS low_attendance_count
FROM sp_results
GROUP BY "Section"
ORDER BY "Section";

-- 10. Subject-Wise Average & Failure Count (excluding AB)
SELECT subject_name,
       ROUND(AVG(mark_val), 2) AS avg_marks,
       SUM(CASE WHEN mark_val < 40 THEN 1 ELSE 0 END) AS fail_count
FROM (
    SELECT 'Python' AS subject_name, TO_NUMBER("Python") AS mark_val FROM sp_results WHERE "Python" <> 'AB'
    UNION ALL
    SELECT 'SQL', TO_NUMBER("SQL") FROM sp_results WHERE "SQL" <> 'AB'
    UNION ALL
    SELECT 'Maths', TO_NUMBER("Maths") FROM sp_results WHERE "Maths" <> 'AB'
    UNION ALL
    SELECT 'English', TO_NUMBER("English") FROM sp_results WHERE "English" <> 'AB'
    UNION ALL
    SELECT 'Statistics', TO_NUMBER("Statistics") FROM sp_results WHERE "Statistics" <> 'AB'
)
GROUP BY subject_name
ORDER BY avg_marks ASC;

-- 11. Section Toppers (handles tied ranks)
SELECT "ID", "Name", "Section", "Score", "Grade", "Attendance", "RankInClass"
FROM sp_results
WHERE "RankInClass" = 1
ORDER BY "Section", "ID";

-- 12. Top 10 Overall Students
SELECT * FROM (
    SELECT "ID", "Name", "Section", "Score", "Grade", "Attendance"
    FROM sp_results
    WHERE "Passed" = 1
    ORDER BY "Score" DESC, "ID"
) WHERE ROWNUM <= 10;

-- 13. Low Attendance Students (< 75%)
SELECT "ID", "Name", "Section", "Attendance", "Score", "Grade"
FROM sp_results
WHERE "Low" = 1
ORDER BY "Attendance" ASC, "ID";

-- 14. Attendance Category Breakdown
SELECT CASE
           WHEN "Attendance" >= 90 THEN 'Excellent (90-100%)'
           WHEN "Attendance" >= 75 THEN 'Satisfactory (75-89.9%)'
           WHEN "Attendance" >= 60 THEN 'Warning (60-74.9%)'
           ELSE 'Critical (<60%)'
       END AS attendance_category,
       COUNT(*) AS student_count
FROM sp_results
GROUP BY CASE
             WHEN "Attendance" >= 90 THEN 'Excellent (90-100%)'
             WHEN "Attendance" >= 75 THEN 'Satisfactory (75-89.9%)'
             WHEN "Attendance" >= 60 THEN 'Warning (60-74.9%)'
             ELSE 'Critical (<60%)'
         END;

-- 15. High Marks (>= 80%) with Low Attendance (< 75%)
SELECT "ID", "Name", "Section", "Score", "Grade", "Attendance"
FROM sp_results
WHERE "Score" >= 80 AND "Low" = 1
ORDER BY "Score" DESC;

-- 16. Student Risk Classification
SELECT CASE
           WHEN "Low" = 1 AND ("Passed" = 0 OR "Score" < 60) THEN 'High Risk'
           WHEN "Low" = 1 THEN 'Attendance Risk'
           WHEN "Passed" = 0 OR "Score" < 60 THEN 'Academic Risk'
           ELSE 'Low Risk'
       END AS risk_level,
       COUNT(*) AS student_count
FROM sp_results
GROUP BY CASE
             WHEN "Low" = 1 AND ("Passed" = 0 OR "Score" < 60) THEN 'High Risk'
             WHEN "Low" = 1 THEN 'Attendance Risk'
             WHEN "Passed" = 0 OR "Score" < 60 THEN 'Academic Risk'
             ELSE 'Low Risk'
         END;

-- 17. Attendance vs Score Correlation
SELECT ROUND(CORR("Attendance", "Score"), 4) AS attendance_score_corr
FROM sp_results;
