-- =============================================
-- HR Management System - Sample Data
-- =============================================

USE HRManagementDB;

-- Insert sample employees (password: Employee@123)
INSERT INTO Employees (EmployeeCode, FirstName, LastName, Email, Password, Phone, Address, DateOfBirth, Gender, DepartmentId, Position, Salary, JoiningDate, Role) VALUES
('EMP002', 'John', 'Smith', 'john.smith@hrms.com', '$2a$11$rBNMVxJQF8lTQD8lqT8pQeOFGQvLQ4kKjHWMFVB6qGp9J5Y3qH8Ky', '555-0101', '123 Main St, City', '1990-05-15', 'Male', 2, 'Software Developer', 65000.00, '2022-01-15', 'Employee'),
('EMP003', 'Sarah', 'Johnson', 'sarah.johnson@hrms.com', '$2a$11$rBNMVxJQF8lTQD8lqT8pQeOFGQvLQ4kKjHWMFVB6qGp9J5Y3qH8Ky', '555-0102', '456 Oak Ave, Town', '1988-08-22', 'Female', 3, 'Accountant', 55000.00, '2021-06-10', 'Employee'),
('EMP004', 'Michael', 'Williams', 'michael.williams@hrms.com', '$2a$11$rBNMVxJQF8lTQD8lqT8pQeOFGQvLQ4kKjHWMFVB6qGp9J5Y3qH8Ky', '555-0103', '789 Pine Rd, Village', '1992-03-10', 'Male', 4, 'Marketing Executive', 50000.00, '2023-02-01', 'Employee'),
('EMP005', 'Emily', 'Brown', 'emily.brown@hrms.com', '$2a$11$rBNMVxJQF8lTQD8lqT8pQeOFGQvLQ4kKjHWMFVB6qGp9J5Y3qH8Ky', '555-0104', '321 Elm St, Borough', '1995-11-28', 'Female', 2, 'QA Engineer', 48000.00, '2023-05-20', 'Employee'),
('EMP006', 'David', 'Taylor', 'david.taylor@hrms.com', '$2a$11$rBNMVxJQF8lTQD8lqT8pQeOFGQvLQ4kKjHWMFVB6qGp9J5Y3qH8Ky', '555-0105', '654 Maple Dr, District', '1987-07-04', 'Male', 5, 'Operations Manager', 70000.00, '2020-09-15', 'Employee');

-- Insert sample attendance records for current month
INSERT INTO Attendance (EmployeeId, AttendanceDate, CheckInTime, CheckOutTime, Status) VALUES
(2, CURDATE(), '09:00:00', NULL, 'Present'),
(3, CURDATE(), '09:15:00', NULL, 'Late'),
(4, CURDATE(), NULL, NULL, 'Absent'),
(5, CURDATE(), '08:55:00', NULL, 'Present'),
(6, CURDATE(), '09:05:00', NULL, 'Present');

-- Insert sample leave requests
INSERT INTO LeaveRequests (EmployeeId, LeaveType, StartDate, EndDate, TotalDays, Reason, Status) VALUES
(2, 'Casual', DATE_ADD(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 8 DAY), 2, 'Personal work at hometown', 'Pending'),
(3, 'Sick', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_SUB(CURDATE(), INTERVAL 2 DAY), 2, 'Fever and cold', 'Approved'),
(4, 'Annual', DATE_ADD(CURDATE(), INTERVAL 14 DAY), DATE_ADD(CURDATE(), INTERVAL 21 DAY), 7, 'Family vacation planned', 'Pending'),
(5, 'Casual', DATE_ADD(CURDATE(), INTERVAL 5 DAY), DATE_ADD(CURDATE(), INTERVAL 5 DAY), 1, 'Doctor appointment', 'Pending');
