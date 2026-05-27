-- ============================================================
-- Dashboard & Report Queries
-- Learning: Complex JOINs, Subqueries, Aggregations
-- ============================================================

USE HRManagementDB;

-- ============================================================
-- Dashboard Statistics
-- ============================================================

-- Total active employees
SELECT COUNT(*) AS TotalEmployees 
FROM Employees 
WHERE IsActive = TRUE;

-- Total active departments
SELECT COUNT(*) AS TotalDepartments 
FROM Departments 
WHERE IsActive = TRUE;

-- Today's attendance counts
SELECT 
    SUM(CASE WHEN Status = 'Present' THEN 1 ELSE 0 END) AS PresentToday,
    SUM(CASE WHEN Status = 'Absent' THEN 1 ELSE 0 END) AS AbsentToday,
    SUM(CASE WHEN Status = 'Late' THEN 1 ELSE 0 END) AS LateToday,
    COUNT(*) AS TotalMarked
FROM Attendances 
WHERE Date = CURDATE();

-- Employees who haven't marked attendance today
SELECT 
    (SELECT COUNT(*) FROM Employees WHERE IsActive = TRUE) - 
    (SELECT COUNT(*) FROM Attendances WHERE Date = CURDATE()) AS NotMarked;

-- Pending leave requests count
SELECT COUNT(*) AS PendingLeaveRequests 
FROM LeaveRequests 
WHERE Status = 'Pending';

-- Leave requests this month
SELECT 
    SUM(CASE WHEN Status = 'Approved' THEN 1 ELSE 0 END) AS ApprovedThisMonth,
    SUM(CASE WHEN Status = 'Rejected' THEN 1 ELSE 0 END) AS RejectedThisMonth,
    SUM(CASE WHEN Status = 'Pending' THEN 1 ELSE 0 END) AS PendingThisMonth
FROM LeaveRequests 
WHERE YEAR(AppliedAt) = YEAR(CURDATE()) 
AND MONTH(AppliedAt) = MONTH(CURDATE());

-- Complete dashboard data in one query
SELECT 
    (SELECT COUNT(*) FROM Employees WHERE IsActive = TRUE) AS TotalEmployees,
    (SELECT COUNT(*) FROM Departments WHERE IsActive = TRUE) AS TotalDepartments,
    (SELECT COUNT(*) FROM Attendances WHERE Date = CURDATE() AND Status = 'Present') AS PresentToday,
    (SELECT COUNT(*) FROM Attendances WHERE Date = CURDATE() AND Status = 'Absent') AS AbsentToday,
    (SELECT COUNT(*) FROM LeaveRequests WHERE Status = 'Pending') AS PendingLeaves,
    (SELECT COUNT(*) FROM LeaveRequests WHERE Status = 'Approved' 
        AND CURDATE() BETWEEN StartDate AND EndDate) AS OnLeaveToday;

-- ============================================================
-- Recent Activity
-- ============================================================

-- Recent 5 employees (newly hired)
SELECT 
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS FullName,
    e.Email,
    d.Name AS Department,
    e.HireDate
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE e.IsActive = TRUE
ORDER BY e.CreatedAt DESC
LIMIT 5;

-- Recent leave requests
SELECT 
    l.LeaveRequestId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    l.LeaveType,
    l.StartDate,
    l.EndDate,
    l.Status,
    l.AppliedAt
FROM LeaveRequests l
INNER JOIN Employees e ON l.EmployeeId = e.EmployeeId
ORDER BY l.AppliedAt DESC
LIMIT 10;

-- Today's attendance with employee details
SELECT 
    a.AttendanceId,
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.Name AS Department,
    a.Status,
    a.CheckInTime,
    a.CheckOutTime
FROM Attendances a
INNER JOIN Employees e ON a.EmployeeId = e.EmployeeId
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE a.Date = CURDATE()
ORDER BY a.CheckInTime;

-- ============================================================
-- Reports
-- ============================================================

-- Department-wise employee distribution
SELECT 
    d.Name AS Department,
    COUNT(e.EmployeeId) AS EmployeeCount,
    ROUND(COUNT(e.EmployeeId) * 100.0 / 
        (SELECT COUNT(*) FROM Employees WHERE IsActive = TRUE), 2) AS Percentage
FROM Departments d
LEFT JOIN Employees e ON d.DepartmentId = e.DepartmentId AND e.IsActive = TRUE
WHERE d.IsActive = TRUE
GROUP BY d.DepartmentId, d.Name
ORDER BY EmployeeCount DESC;

-- Monthly attendance report
SELECT 
    YEAR(Date) AS Year,
    MONTH(Date) AS Month,
    COUNT(DISTINCT EmployeeId) AS UniqueEmployees,
    SUM(CASE WHEN Status = 'Present' THEN 1 ELSE 0 END) AS TotalPresent,
    SUM(CASE WHEN Status = 'Absent' THEN 1 ELSE 0 END) AS TotalAbsent,
    SUM(CASE WHEN Status = 'Late' THEN 1 ELSE 0 END) AS TotalLate,
    COUNT(*) AS TotalRecords
FROM Attendances
GROUP BY YEAR(Date), MONTH(Date)
ORDER BY Year DESC, Month DESC;

-- Weekly attendance trend (last 7 days)
SELECT 
    Date,
    DAYNAME(Date) AS DayName,
    SUM(CASE WHEN Status = 'Present' THEN 1 ELSE 0 END) AS Present,
    SUM(CASE WHEN Status = 'Absent' THEN 1 ELSE 0 END) AS Absent,
    COUNT(*) AS Total
FROM Attendances
WHERE Date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY Date
ORDER BY Date;

-- Employee attendance percentage (this month)
SELECT 
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.Name AS Department,
    COUNT(a.AttendanceId) AS DaysWorked,
    SUM(CASE WHEN a.Status = 'Present' THEN 1 ELSE 0 END) AS PresentDays,
    ROUND(
        SUM(CASE WHEN a.Status = 'Present' THEN 1 ELSE 0 END) * 100.0 / 
        NULLIF(COUNT(a.AttendanceId), 0), 2
    ) AS AttendancePercentage
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
LEFT JOIN Attendances a ON e.EmployeeId = a.EmployeeId 
    AND YEAR(a.Date) = YEAR(CURDATE()) 
    AND MONTH(a.Date) = MONTH(CURDATE())
WHERE e.IsActive = TRUE
GROUP BY e.EmployeeId, e.FirstName, e.LastName, d.Name
ORDER BY AttendancePercentage DESC;

-- Leave balance/usage report
SELECT 
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    l.LeaveType,
    COUNT(l.LeaveRequestId) AS TotalRequests,
    SUM(DATEDIFF(l.EndDate, l.StartDate) + 1) AS TotalDaysTaken
FROM Employees e
LEFT JOIN LeaveRequests l ON e.EmployeeId = l.EmployeeId 
    AND l.Status = 'Approved'
    AND YEAR(l.StartDate) = YEAR(CURDATE())
WHERE e.IsActive = TRUE
GROUP BY e.EmployeeId, e.FirstName, e.LastName, l.LeaveType
ORDER BY e.EmployeeId, l.LeaveType;
