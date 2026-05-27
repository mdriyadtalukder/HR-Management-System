-- ============================================================
-- Attendances Table
-- This table stores daily attendance records
-- ============================================================

USE HRManagementDB;

-- Drop table if exists (for fresh start)
DROP TABLE IF EXISTS Attendances;

-- Create Attendances table
CREATE TABLE Attendances (
    AttendanceId INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeId INT NOT NULL,
    Date DATE NOT NULL DEFAULT (CURRENT_DATE),
    Status VARCHAR(20) NOT NULL DEFAULT 'Present',  -- Present, Absent, Late, HalfDay
    CheckInTime TIME NULL,
    CheckOutTime TIME NULL,
    Remarks VARCHAR(500) NULL,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraint
    CONSTRAINT fk_attendance_employee 
        FOREIGN KEY (EmployeeId) 
        REFERENCES Employees(EmployeeId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    -- Unique constraint: one attendance per employee per day
    CONSTRAINT uq_employee_date UNIQUE (EmployeeId, Date),
    
    -- Indexes for better performance
    INDEX idx_attendance_employee (EmployeeId),
    INDEX idx_attendance_date (Date),
    INDEX idx_attendance_status (Status),
    INDEX idx_attendance_employee_date (EmployeeId, Date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Show table structure
DESCRIBE Attendances;

-- Verify table creation
SHOW CREATE TABLE Attendances;
