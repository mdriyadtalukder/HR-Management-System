-- =============================================
-- HR Management System - Views
-- =============================================

USE HRManagementDB;

-- =============================================
-- Employee Details View
-- =============================================
CREATE OR REPLACE VIEW VW_EmployeeDetails AS
SELECT 
    e.EmployeeId,
    e.EmployeeCode,
    e.FirstName,
    e.LastName,
    CONCAT(e.FirstName, ' ', e.LastName) AS FullName,
    e.Email,
    e.Phone,
    e.Address,
    e.DateOfBirth,
    e.Gender,
    e.DepartmentId,
    d.DepartmentName,
    e.Position,
    e.Salary,
    e.JoiningDate,
    e.Role,
    e.ProfileImage,
    e.IsActive,
    e.CreatedAt,
    e.UpdatedAt
FROM Employees e
LEFT JOIN Departments d ON e.DepartmentId = d.DepartmentId;

-- =============================================
-- Leave Request Details View
-- =============================================
CREATE OR REPLACE VIEW VW_LeaveRequestDetails AS
SELECT 
    l.LeaveId,
    l.EmployeeId,
    e.EmployeeCode,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.DepartmentName,
    l.LeaveType,
    l.StartDate,
    l.EndDate,
    l.TotalDays,
    l.Reason,
    l.Status,
    l.ApprovedBy,
    CONCAT(a.FirstName, ' ', a.LastName) AS ApprovedByName,
    l.ApprovalDate,
    l.AdminRemarks,
    l.CreatedAt
FROM LeaveRequests l
INNER JOIN Employees e ON l.EmployeeId = e.EmployeeId
LEFT JOIN Departments d ON e.DepartmentId = d.DepartmentId
LEFT JOIN Employees a ON l.ApprovedBy = a.EmployeeId;

-- =============================================
-- Today's Attendance View
-- =============================================
CREATE OR REPLACE VIEW VW_TodayAttendance AS
SELECT 
    e.EmployeeId,
    e.EmployeeCode,
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    d.DepartmentName,
    a.AttendanceId,
    a.CheckInTime,
    a.CheckOutTime,
    COALESCE(a.Status, 'Not Marked') AS Status,
    a.Notes
FROM Employees e
LEFT JOIN Departments d ON e.DepartmentId = d.DepartmentId
LEFT JOIN Attendance a ON e.EmployeeId = a.EmployeeId AND a.AttendanceDate = CURDATE()
WHERE e.IsActive = TRUE AND e.Role = 'Employee';
