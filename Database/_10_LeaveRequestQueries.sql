-- ============================================================
-- Leave Request CRUD Operations
-- Learning: Status management, Date calculations, Approvals
-- ============================================================

USE HRManagementDB;

-- ============================================================
-- SELECT Operations (Read)
-- ============================================================

-- Get all leave requests
SELECT * FROM LeaveRequests ORDER BY AppliedAt DESC;

-- Get leave request by ID with employee details
SELECT 
    l.LeaveRequestId,
    l.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    e.Email,
    d.Name AS Department,
    l.LeaveType,
    l.StartDate,
    l.EndDate,
    DATEDIFF(l.EndDate, l.StartDate) + 1 AS TotalDays,
    l.Reason,
    l.Status,
    l.AdminRemarks,
    l.ApprovedBy,
    l.ApprovedAt,
    l.AppliedAt
FROM LeaveRequests l
INNER JOIN Employees e ON l.EmployeeId = e.EmployeeId
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE l.LeaveRequestId = 1;

-- Get all pending leave requests (for admin)
SELECT 
    l.LeaveRequestId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.Name AS Department,
    l.LeaveType,
    l.StartDate,
    l.EndDate,
    DATEDIFF(l.EndDate, l.StartDate) + 1 AS TotalDays,
    l.Reason,
    l.AppliedAt
FROM LeaveRequests l
INNER JOIN Employees e ON l.EmployeeId = e.EmployeeId
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE l.Status = 'Pending'
ORDER BY l.AppliedAt ASC;

-- Get employee's leave requests
SELECT 
    l.LeaveRequestId,
    l.LeaveType,
    l.StartDate,
    l.EndDate,
    DATEDIFF(l.EndDate, l.StartDate) + 1 AS TotalDays,
    l.Reason,
    l.Status,
    l.AdminRemarks,
    l.AppliedAt
FROM LeaveRequests l
WHERE l.EmployeeId = 2
ORDER BY l.AppliedAt DESC;

-- Get leaves by status
SELECT * FROM LeaveRequests WHERE Status = 'Approved' ORDER BY AppliedAt DESC;
SELECT * FROM LeaveRequests WHERE Status = 'Rejected' ORDER BY AppliedAt DESC;
SELECT * FROM LeaveRequests WHERE Status = 'Pending' ORDER BY AppliedAt DESC;

-- Get leaves by type
SELECT * FROM LeaveRequests WHERE LeaveType = 'Sick' ORDER BY AppliedAt DESC;
SELECT * FROM LeaveRequests WHERE LeaveType = 'Annual' ORDER BY AppliedAt DESC;

-- Get upcoming approved leaves
SELECT 
    l.*,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName
FROM LeaveRequests l
INNER JOIN Employees e ON l.EmployeeId = e.EmployeeId
WHERE l.Status = 'Approved' 
AND l.StartDate >= CURDATE()
ORDER BY l.StartDate;

-- Get employees on leave today
SELECT 
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.Name AS Department,
    l.LeaveType,
    l.StartDate,
    l.EndDate
FROM LeaveRequests l
INNER JOIN Employees e ON l.EmployeeId = e.EmployeeId
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE l.Status = 'Approved'
AND CURDATE() BETWEEN l.StartDate AND l.EndDate;

-- Count leave requests by status
SELECT 
    Status,
    COUNT(*) AS Count
FROM LeaveRequests
GROUP BY Status;

-- Count pending requests
SELECT COUNT(*) AS PendingCount FROM LeaveRequests WHERE Status = 'Pending';

-- Employee's leave summary (total leaves taken by type)
SELECT 
    l.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    l.LeaveType,
    COUNT(*) AS TotalRequests,
    SUM(DATEDIFF(l.EndDate, l.StartDate) + 1) AS TotalDays
FROM LeaveRequests l
INNER JOIN Employees e ON l.EmployeeId = e.EmployeeId
WHERE l.Status = 'Approved'
GROUP BY l.EmployeeId, e.FirstName, e.LastName, l.LeaveType
ORDER BY l.EmployeeId, l.LeaveType;

-- Monthly leave report
SELECT 
    YEAR(l.StartDate) AS Year,
    MONTH(l.StartDate) AS Month,
    l.LeaveType,
    COUNT(*) AS TotalRequests,
    SUM(CASE WHEN l.Status = 'Approved' THEN 1 ELSE 0 END) AS Approved,
    SUM(CASE WHEN l.Status = 'Rejected' THEN 1 ELSE 0 END) AS Rejected,
    SUM(CASE WHEN l.Status = 'Pending' THEN 1 ELSE 0 END) AS Pending
FROM LeaveRequests l
GROUP BY YEAR(l.StartDate), MONTH(l.StartDate), l.LeaveType
ORDER BY Year DESC, Month DESC;

-- ============================================================
-- INSERT Operations (Create)
-- ============================================================

-- Apply for leave
INSERT INTO LeaveRequests (
    EmployeeId, LeaveType, StartDate, EndDate, Reason
) VALUES (
    2, 'Annual', 
    DATE_ADD(CURDATE(), INTERVAL 14 DAY),
    DATE_ADD(CURDATE(), INTERVAL 16 DAY),
    'Planning a short vacation'
);

-- Get the new leave request ID
SELECT LAST_INSERT_ID() AS NewLeaveRequestId;

-- ============================================================
-- UPDATE Operations (Update)
-- ============================================================

-- Approve leave request
UPDATE LeaveRequests 
SET 
    Status = 'Approved',
    ApprovedBy = 1,  -- Admin's EmployeeId
    ApprovedAt = NOW(),
    AdminRemarks = 'Approved. Enjoy your vacation!'
WHERE LeaveRequestId = 1;

-- Reject leave request
UPDATE LeaveRequests 
SET 
    Status = 'Rejected',
    ApprovedBy = 1,
    ApprovedAt = NOW(),
    AdminRemarks = 'Sorry, we need you during that period for a project deadline.'
WHERE LeaveRequestId = 2;

-- Update leave request (only if pending)
UPDATE LeaveRequests 
SET 
    LeaveType = 'Personal',
    StartDate = DATE_ADD(CURDATE(), INTERVAL 20 DAY),
    EndDate = DATE_ADD(CURDATE(), INTERVAL 21 DAY),
    Reason = 'Updated reason for leave'
WHERE LeaveRequestId = 3 AND Status = 'Pending';

-- ============================================================
-- DELETE Operations (Delete)
-- ============================================================

-- Cancel leave request (employee can only cancel pending requests)
DELETE FROM LeaveRequests 
WHERE LeaveRequestId = 3 AND Status = 'Pending' AND EmployeeId = 2;

-- Admin delete (any status)
DELETE FROM LeaveRequests WHERE LeaveRequestId = 5;

-- Delete old rejected requests (cleanup)
DELETE FROM LeaveRequests 
WHERE Status = 'Rejected' 
AND AppliedAt < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);
