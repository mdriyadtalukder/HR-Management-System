-- ============================================================
-- Attendance CRUD Operations
-- Learning: DATE functions, Time operations, Aggregations
-- ============================================================

USE HRManagementDB;

-- ============================================================
-- SELECT Operations (Read)
-- ============================================================

-- Get all attendance records
SELECT * FROM Attendances ORDER BY Date DESC, EmployeeId;

-- Get today's attendance
SELECT 
    a.AttendanceId,
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.Name AS Department,
    a.Date,
    a.Status,
    a.CheckInTime,
    a.CheckOutTime,
    a.Remarks
FROM Attendances a
INNER JOIN Employees e ON a.EmployeeId = e.EmployeeId
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE a.Date = CURDATE()
ORDER BY e.FirstName;

-- Check if employee has marked attendance today
SELECT * FROM Attendances 
WHERE EmployeeId = 2 AND Date = CURDATE();

-- Get attendance for a specific date
SELECT 
    a.*,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName
FROM Attendances a
INNER JOIN Employees e ON a.EmployeeId = e.EmployeeId
WHERE a.Date = '2024-01-15'
ORDER BY e.FirstName;

-- Get attendance for date range
SELECT * FROM Attendances 
WHERE Date BETWEEN '2024-01-01' AND '2024-01-31'
ORDER BY Date DESC, EmployeeId;

-- Get employee's attendance history
SELECT 
    a.AttendanceId,
    a.Date,
    a.Status,
    a.CheckInTime,
    a.CheckOutTime,
    a.Remarks
FROM Attendances a
WHERE a.EmployeeId = 2
ORDER BY a.Date DESC
LIMIT 30;  -- Last 30 records

-- Count attendance by status for today
SELECT 
    Status,
    COUNT(*) AS Count
FROM Attendances
WHERE Date = CURDATE()
GROUP BY Status;

-- Get present count for today
SELECT COUNT(*) AS PresentToday 
FROM Attendances 
WHERE Date = CURDATE() AND Status = 'Present';

-- Get absent employees today (employees who haven't marked attendance)
SELECT 
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.Name AS Department
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE e.IsActive = TRUE
AND e.EmployeeId NOT IN (
    SELECT EmployeeId FROM Attendances WHERE Date = CURDATE()
);

-- Monthly attendance summary for an employee
SELECT 
    EmployeeId,
    YEAR(Date) AS Year,
    MONTH(Date) AS Month,
    SUM(CASE WHEN Status = 'Present' THEN 1 ELSE 0 END) AS PresentDays,
    SUM(CASE WHEN Status = 'Absent' THEN 1 ELSE 0 END) AS AbsentDays,
    SUM(CASE WHEN Status = 'Late' THEN 1 ELSE 0 END) AS LateDays,
    SUM(CASE WHEN Status = 'HalfDay' THEN 1 ELSE 0 END) AS HalfDays,
    COUNT(*) AS TotalRecords
FROM Attendances
WHERE EmployeeId = 2
GROUP BY EmployeeId, YEAR(Date), MONTH(Date)
ORDER BY Year DESC, Month DESC;

-- Department-wise attendance for today
SELECT 
    d.Name AS Department,
    COUNT(CASE WHEN a.Status = 'Present' THEN 1 END) AS Present,
    COUNT(CASE WHEN a.Status = 'Absent' THEN 1 END) AS Absent,
    COUNT(a.AttendanceId) AS Total
FROM Departments d
LEFT JOIN Employees e ON d.DepartmentId = e.DepartmentId AND e.IsActive = TRUE
LEFT JOIN Attendances a ON e.EmployeeId = a.EmployeeId AND a.Date = CURDATE()
WHERE d.IsActive = TRUE
GROUP BY d.DepartmentId, d.Name
ORDER BY d.Name;

-- ============================================================
-- INSERT Operations (Create)
-- ============================================================

-- Mark attendance (Present)
INSERT INTO Attendances (EmployeeId, Date, Status, CheckInTime, Remarks)
VALUES (2, CURDATE(), 'Present', CURTIME(), 'Marked via system');

-- Mark attendance with specific time
INSERT INTO Attendances (EmployeeId, Date, Status, CheckInTime, Remarks)
VALUES (3, CURDATE(), 'Late', '10:30:00', 'Traffic delay');

-- Mark as absent
INSERT INTO Attendances (EmployeeId, Date, Status, Remarks)
VALUES (4, CURDATE(), 'Absent', 'No show');

-- Insert or Update (UPSERT) - Mark attendance
INSERT INTO Attendances (EmployeeId, Date, Status, CheckInTime, Remarks)
VALUES (2, CURDATE(), 'Present', CURTIME(), 'Check in')
ON DUPLICATE KEY UPDATE 
    Status = VALUES(Status),
    CheckInTime = COALESCE(CheckInTime, VALUES(CheckInTime)),
    Remarks = VALUES(Remarks);

-- ============================================================
-- UPDATE Operations (Update)
-- ============================================================

-- Update check-out time
UPDATE Attendances 
SET CheckOutTime = CURTIME()
WHERE EmployeeId = 2 AND Date = CURDATE();

-- Update status
UPDATE Attendances 
SET Status = 'HalfDay', Remarks = 'Left early - Personal emergency'
WHERE AttendanceId = 1;

-- Update remarks
UPDATE Attendances 
SET Remarks = 'Updated remarks'
WHERE EmployeeId = 2 AND Date = CURDATE();

-- ============================================================
-- DELETE Operations (Delete)
-- ============================================================

-- Delete specific attendance record
DELETE FROM Attendances WHERE AttendanceId = 10;

-- Delete all attendance for a specific date (admin operation)
DELETE FROM Attendances WHERE Date = '2024-01-01';

-- Delete old attendance records (cleanup - older than 1 year)
DELETE FROM Attendances WHERE Date < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
