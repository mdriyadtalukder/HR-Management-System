-- ============================================================
-- Employee CRUD Operations
-- Learning: JOIN, WHERE, ORDER BY, LIMIT
-- ============================================================

USE HRManagementDB;

-- ============================================================
-- SELECT Operations (Read)
-- ============================================================

-- Get all employees
SELECT * FROM Employees;

-- Get all active employees
SELECT * FROM Employees WHERE IsActive = TRUE;

-- Get employee by ID with department info
SELECT 
    e.EmployeeId,
    e.FirstName,
    e.LastName,
    CONCAT(e.FirstName, ' ', e.LastName) AS FullName,
    e.Email,
    e.Phone,
    e.DateOfBirth,
    e.HireDate,
    e.Address,
    e.Role,
    e.IsActive,
    d.Name AS DepartmentName,
    d.DepartmentId
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
WHERE e.EmployeeId = 1;

-- Get employee by email (for login)
SELECT * FROM Employees 
WHERE Email = 'admin@hrms.com' AND IsActive = TRUE;

-- Get all employees with department names
SELECT 
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS FullName,
    e.Email,
    e.Role,
    d.Name AS Department,
    e.HireDate,
    e.IsActive
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
ORDER BY e.FirstName, e.LastName;

-- Get employees by department
SELECT 
    e.EmployeeId,
    CONCAT(e.FirstName, ' ', e.LastName) AS FullName,
    e.Email,
    e.Role
FROM Employees e
WHERE e.DepartmentId = 2 AND e.IsActive = TRUE
ORDER BY e.FirstName;

-- Get only admins
SELECT * FROM Employees WHERE Role = 'Admin' AND IsActive = TRUE;

-- Get only regular employees
SELECT * FROM Employees WHERE Role = 'Employee' AND IsActive = TRUE;

-- Search employees by name
SELECT * FROM Employees 
WHERE (FirstName LIKE '%John%' OR LastName LIKE '%John%') 
AND IsActive = TRUE;

-- Get recent employees (hired in last 30 days)
SELECT * FROM Employees 
WHERE HireDate >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
AND IsActive = TRUE
ORDER BY HireDate DESC;

-- Pagination: Get employees with LIMIT and OFFSET
SELECT * FROM Employees 
WHERE IsActive = TRUE
ORDER BY EmployeeId
LIMIT 10 OFFSET 0;  -- First page (10 records)

-- Count total employees
SELECT COUNT(*) AS TotalEmployees FROM Employees WHERE IsActive = TRUE;

-- Count employees by department
SELECT 
    d.Name AS Department,
    COUNT(e.EmployeeId) AS EmployeeCount
FROM Departments d
LEFT JOIN Employees e ON d.DepartmentId = e.DepartmentId AND e.IsActive = TRUE
WHERE d.IsActive = TRUE
GROUP BY d.DepartmentId, d.Name
ORDER BY EmployeeCount DESC;

-- ============================================================
-- INSERT Operations (Create)
-- ============================================================

-- Insert a new employee
INSERT INTO Employees (
    FirstName, LastName, Email, Password, Phone,
    DateOfBirth, HireDate, Address, DepartmentId, Role
) VALUES (
    'Sarah', 'Williams', 'sarah.williams@hrms.com',
    '$2a$11$hashedpassword...', '3333333333',
    '1995-03-15', CURDATE(), '100 New Street, City',
    2, 'Employee'
);

-- Get the new employee ID
SELECT LAST_INSERT_ID() AS NewEmployeeId;

-- ============================================================
-- UPDATE Operations (Update)
-- ============================================================

-- Update employee details
UPDATE Employees 
SET 
    FirstName = 'Sarah',
    LastName = 'Williams-Jones',
    Phone = '3333334444',
    Address = '200 Updated Street, City'
WHERE EmployeeId = 5;

-- Change employee department
UPDATE Employees 
SET DepartmentId = 3 
WHERE EmployeeId = 5;

-- Promote to admin
UPDATE Employees 
SET Role = 'Admin' 
WHERE EmployeeId = 2;

-- Demote to employee
UPDATE Employees 
SET Role = 'Employee' 
WHERE EmployeeId = 2;

-- Update password (after hashing in application)
UPDATE Employees 
SET Password = '$2a$11$newhashedpassword...' 
WHERE EmployeeId = 5;

-- Deactivate employee (soft delete)
UPDATE Employees 
SET IsActive = FALSE 
WHERE EmployeeId = 5;

-- Reactivate employee
UPDATE Employees 
SET IsActive = TRUE 
WHERE EmployeeId = 5;

-- ============================================================
-- DELETE Operations (Delete)
-- ============================================================

-- Hard delete (use with caution - cascades to attendance/leave)
DELETE FROM Employees WHERE EmployeeId = 5;

-- Recommended: Always use soft delete
UPDATE Employees SET IsActive = FALSE WHERE EmployeeId = 5;
