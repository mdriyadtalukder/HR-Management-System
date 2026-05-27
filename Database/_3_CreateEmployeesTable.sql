-- ============================================================
-- Employees Table
-- This table stores employee information with login credentials
-- ============================================================

USE HRManagementDB;

-- Drop table if exists (for fresh start)
DROP TABLE IF EXISTS Employees;

-- Create Employees table
CREATE TABLE Employees (
    EmployeeId INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Password VARCHAR(255) NOT NULL,  -- Stores BCrypt hashed password
    Phone VARCHAR(20) NULL,
    DateOfBirth DATE NULL,
    HireDate DATE NOT NULL DEFAULT (CURRENT_DATE),
    Address VARCHAR(200) NULL,
    DepartmentId INT NOT NULL,
    Role VARCHAR(20) NOT NULL DEFAULT 'Employee',  -- 'Admin' or 'Employee'
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraint
    CONSTRAINT fk_employee_department 
        FOREIGN KEY (DepartmentId) 
        REFERENCES Departments(DepartmentId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    -- Indexes for better performance
    INDEX idx_employee_email (Email),
    INDEX idx_employee_department (DepartmentId),
    INDEX idx_employee_role (Role),
    INDEX idx_employee_active (IsActive),
    INDEX idx_employee_name (FirstName, LastName)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Show table structure
DESCRIBE Employees;

-- Verify table creation
SHOW CREATE TABLE Employees;
