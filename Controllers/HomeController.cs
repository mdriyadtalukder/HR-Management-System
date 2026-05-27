using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Microsoft.EntityFrameworkCore;
using HRManagementSystem.Data;
using HRManagementSystem.Models;
using HRManagementSystem.Models.ViewModels;
using System.Security.Claims;

namespace HRManagementSystem.Controllers
{
    [Authorize]
    public class HomeController : Controller
    {
        private readonly ApplicationDbContext _context;

        public HomeController(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<IActionResult> Index()
        {
            var userRole = User.FindFirstValue(ClaimTypes.Role);
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");

            if (userRole == "Admin")
            {
                return await AdminDashboard();
            }
            else
            {
                return await EmployeeDashboard(userId);
            }
        }

        private async Task<IActionResult> AdminDashboard()
        {
            var today = DateTime.Today;

            var viewModel = new DashboardViewModel
            {
                TotalEmployees = await _context.Employees.CountAsync(e => e.IsActive),
                TotalDepartments = await _context.Departments.CountAsync(d => d.IsActive),
                PresentToday = await _context.Attendances.CountAsync(a => a.Date == today && a.Status == "Present"),
                AbsentToday = await _context.Employees.CountAsync(e => e.IsActive) - 
                              await _context.Attendances.CountAsync(a => a.Date == today),
                PendingLeaveRequests = await _context.LeaveRequests.CountAsync(l => l.Status == "Pending"),
                ApprovedLeaveRequests = await _context.LeaveRequests.CountAsync(l => l.Status == "Approved" && 
                    l.StartDate <= today && l.EndDate >= today),
                RecentEmployees = await _context.Employees
                    .Include(e => e.Department)
                    .Where(e => e.IsActive)
                    .OrderByDescending(e => e.CreatedAt)
                    .Take(5)
                    .ToListAsync(),
                RecentLeaveRequests = await _context.LeaveRequests
                    .Include(l => l.Employee)
                    .Where(l => l.Status == "Pending")
                    .OrderByDescending(l => l.AppliedAt)
                    .Take(5)
                    .ToListAsync(),
                TodayAttendance = await _context.Attendances
                    .Include(a => a.Employee)
                    .Where(a => a.Date == today)
                    .OrderByDescending(a => a.CheckInTime)
                    .Take(10)
                    .ToListAsync()
            };

            ViewBag.IsAdmin = true;
            return View("AdminDashboard", viewModel);
        }

        private async Task<IActionResult> EmployeeDashboard(int employeeId)
        {
            var today = DateTime.Today;
            var employee = await _context.Employees
                .Include(e => e.Department)
                .FirstOrDefaultAsync(e => e.EmployeeId == employeeId);

            if (employee == null)
            {
                return RedirectToAction("Login", "Account");
            }

            var viewModel = new EmployeeProfileViewModel
            {
                Employee = employee,
                TodayAttendance = await _context.Attendances
                    .FirstOrDefaultAsync(a => a.EmployeeId == employeeId && a.Date == today),
                RecentLeaveRequests = await _context.LeaveRequests
                    .Where(l => l.EmployeeId == employeeId)
                    .OrderByDescending(l => l.AppliedAt)
                    .Take(5)
                    .ToListAsync(),
                TotalPresent = await _context.Attendances
                    .CountAsync(a => a.EmployeeId == employeeId && a.Status == "Present"),
                TotalAbsent = await _context.Attendances
                    .CountAsync(a => a.EmployeeId == employeeId && a.Status == "Absent"),
                TotalLeavesTaken = await _context.LeaveRequests
                    .CountAsync(l => l.EmployeeId == employeeId && l.Status == "Approved")
            };

            ViewBag.IsAdmin = false;
            return View("EmployeeDashboard", viewModel);
        }

        [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
        public IActionResult Error()
        {
            return View();
        }
    }
}
