-- ============================================================
-- LeaveRequests Table
-- This table stores employee leave requests
-- ============================================================

USE HRManagementDB;

-- Drop table if exists (for fresh start)
DROP TABLE IF EXISTS LeaveRequests;

-- Create LeaveRequests table
CREATE TABLE LeaveRequests (
    LeaveRequestId INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeId INT NOT NULL,
    LeaveType VARCHAR(50) NOT NULL DEFAULT 'Annual',  -- Annual, Sick, Personal, Unpaid
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Reason VARCHAR(500) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending',  -- Pending, Approved, Rejected
    AdminRemarks VARCHAR(500) NULL,
    ApprovedBy INT NULL,
    ApprovedAt DATETIME NULL,
    AppliedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraints
    CONSTRAINT fk_leave_employee 
        FOREIGN KEY (EmployeeId) 
        REFERENCES Employees(EmployeeId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    -- Check constraint for date validation
    CONSTRAINT chk_leave_dates CHECK (EndDate >= StartDate),
    
    -- Indexes for better performance
    INDEX idx_leave_employee (EmployeeId),
    INDEX idx_leave_status (Status),
    INDEX idx_leave_dates (StartDate, EndDate),
    INDEX idx_leave_type (LeaveType),
    INDEX idx_leave_applied (AppliedAt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Show table structure
DESCRIBE LeaveRequests;

-- Verify table creation
SHOW CREATE TABLE LeaveRequests;
