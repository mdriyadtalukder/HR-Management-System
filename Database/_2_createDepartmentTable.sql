-- ============================================================
-- Departments Table
-- This table stores department information
-- ============================================================

USE HRManagementDB;

-- Drop table if exists (for fresh start)
DROP TABLE IF EXISTS Departments;

-- Create Departments table
CREATE TABLE Departments (
    DepartmentId INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Description VARCHAR(500) NULL,
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes for better performance
    INDEX idx_department_name (Name),
    INDEX idx_department_active (IsActive)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Show table structure
DESCRIBE Departments;

-- Verify table creation
SHOW CREATE TABLE Departments;
