using HRManagementSystem.Models;
using BCrypt.Net;

namespace HRManagementSystem.Data
{
    public static class SeedData
    {
        public static void Initialize(ApplicationDbContext context)
        {
            // Check if data already exists
            if (context.Departments.Any())
            {
                return; // Database has been seeded
            }

            // Seed Departments
            var departments = new Department[]
            {
                new Department { Name = "Human Resources", Description = "Handles employee relations, recruitment, and benefits" },
                new Department { Name = "Information Technology", Description = "Manages technology infrastructure and software development" },
                new Department { Name = "Finance", Description = "Manages company finances, budgeting, and accounting" },
                new Department { Name = "Marketing", Description = "Handles advertising, promotions, and brand management" },
                new Department { Name = "Operations", Description = "Manages day-to-day business operations" }
            };

            context.Departments.AddRange(departments);
            context.SaveChanges();

            // Seed Admin Employee
            var adminPassword = BCrypt.Net.BCrypt.HashPassword("admin123");
            var admin = new Employee
            {
                FirstName = "Admin",
                LastName = "User",
                Email = "admin@hrms.com",
                Password = adminPassword,
                Phone = "1234567890",
                DateOfBirth = new DateTime(1985, 1, 15),
                HireDate = new DateTime(2020, 1, 1),
                Address = "123 Admin Street, City",
                DepartmentId = 1, // HR Department
                Role = "Admin",
                IsActive = true
            };

            context.Employees.Add(admin);
            context.SaveChanges();

            // Seed Sample Employees
            var employeePassword = BCrypt.Net.BCrypt.HashPassword("employee123");
            var employees = new Employee[]
            {
                new Employee
                {
                    FirstName = "John",
                    LastName = "Doe",
                    Email = "john.doe@hrms.com",
                    Password = employeePassword,
                    Phone = "9876543210",
                    DateOfBirth = new DateTime(1990, 5, 20),
                    HireDate = new DateTime(2021, 3, 15),
                    Address = "456 Employee Lane, City",
                    DepartmentId = 2, // IT
                    Role = "Employee",
                    IsActive = true
                },
                new Employee
                {
                    FirstName = "Jane",
                    LastName = "Smith",
                    Email = "jane.smith@hrms.com",
                    Password = employeePassword,
                    Phone = "5555555555",
                    DateOfBirth = new DateTime(1992, 8, 10),
                    HireDate = new DateTime(2022, 6, 1),
                    Address = "789 Worker Ave, City",
                    DepartmentId = 3, // Finance
                    Role = "Employee",
                    IsActive = true
                },
                new Employee
                {
                    FirstName = "Mike",
                    LastName = "Johnson",
                    Email = "mike.johnson@hrms.com",
                    Password = employeePassword,
                    Phone = "4444444444",
                    DateOfBirth = new DateTime(1988, 12, 25),
                    HireDate = new DateTime(2020, 9, 10),
                    Address = "321 Staff Road, City",
                    DepartmentId = 4, // Marketing
                    Role = "Employee",
                    IsActive = true
                }
            };

            context.Employees.AddRange(employees);
            context.SaveChanges();

            // Seed Sample Attendance Records
            var today = DateTime.Today;
            var attendances = new Attendance[]
            {
                new Attendance
                {
                    EmployeeId = 2, // John
                    Date = today,
                    Status = "Present",
                    CheckInTime = new TimeSpan(9, 0, 0),
                    Remarks = "On time"
                },
                new Attendance
                {
                    EmployeeId = 3, // Jane
                    Date = today,
                    Status = "Present",
                    CheckInTime = new TimeSpan(9, 15, 0),
                    Remarks = "Slight delay"
                }
            };

            context.Attendances.AddRange(attendances);
            context.SaveChanges();

            // Seed Sample Leave Requests
            var leaveRequests = new LeaveRequest[]
            {
                new LeaveRequest
                {
                    EmployeeId = 2, // John
                    LeaveType = "Annual",
                    StartDate = today.AddDays(7),
                    EndDate = today.AddDays(9),
                    Reason = "Family vacation",
                    Status = "Pending"
                },
                new LeaveRequest
                {
                    EmployeeId = 3, // Jane
                    LeaveType = "Sick",
                    StartDate = today.AddDays(-5),
                    EndDate = today.AddDays(-4),
                    Reason = "Medical appointment",
                    Status = "Approved",
                    ApprovedBy = 1,
                    ApprovedAt = today.AddDays(-6),
                    AdminRemarks = "Approved. Get well soon!"
                }
            };

            context.LeaveRequests.AddRange(leaveRequests);
            context.SaveChanges();
        }
    }
}
