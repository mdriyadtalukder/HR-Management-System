using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using HRManagementSystem.Data;
using HRManagementSystem.Models;
using HRManagementSystem.Models.ViewModels;
using System.Security.Claims;

namespace HRManagementSystem.Controllers
{
    [Authorize]
    public class AttendanceController : Controller
    {
        private readonly ApplicationDbContext _context;

        public AttendanceController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Attendance (Admin - View all)
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> Index(DateTime? date, int? departmentId)
        {
            var selectedDate = date ?? DateTime.Today;

            var attendances = _context.Attendances
                .Include(a => a.Employee)
                .ThenInclude(e => e!.Department)
                .Where(a => a.Date == selectedDate)
                .AsQueryable();

            if (departmentId.HasValue)
            {
                attendances = attendances.Where(a => a.Employee!.DepartmentId == departmentId);
            }

            ViewBag.SelectedDate = selectedDate;
            ViewBag.Departments = new SelectList(
                await _context.Departments.Where(d => d.IsActive).ToListAsync(), 
                "DepartmentId", "Name", departmentId);
            ViewBag.DepartmentId = departmentId;

            // Get employees who haven't marked attendance
            var markedEmployeeIds = await attendances.Select(a => a.EmployeeId).ToListAsync();
            var unmarkedEmployees = await _context.Employees
                .Include(e => e.Department)
                .Where(e => e.IsActive && !markedEmployeeIds.Contains(e.EmployeeId))
                .Where(e => !departmentId.HasValue || e.DepartmentId == departmentId)
                .ToListAsync();

            ViewBag.UnmarkedEmployees = unmarkedEmployees;

            return View(await attendances.OrderBy(a => a.Employee!.FirstName).ToListAsync());
        }

        // GET: Attendance/Mark (Employee marks their own attendance)
        public async Task<IActionResult> Mark()
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");
            var today = DateTime.Today;

            var existingAttendance = await _context.Attendances
                .FirstOrDefaultAsync(a => a.EmployeeId == userId && a.Date == today);

            if (existingAttendance != null)
            {
                TempData["Info"] = "You have already marked attendance for today.";
                return View("AttendanceMarked", existingAttendance);
            }

            return View(new AttendanceMarkViewModel { EmployeeId = userId });
        }

        // POST: Attendance/Mark
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Mark(AttendanceMarkViewModel model)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");
            var today = DateTime.Today;

            var existingAttendance = await _context.Attendances
                .FirstOrDefaultAsync(a => a.EmployeeId == userId && a.Date == today);

            if (existingAttendance != null)
            {
                TempData["Info"] = "You have already marked attendance for today.";
                return RedirectToAction("Index", "Home");
            }

            var attendance = new Attendance
            {
                EmployeeId = userId,
                Date = today,
                Status = "Present",
                CheckInTime = DateTime.Now.TimeOfDay,
                Remarks = model.Remarks,
                CreatedAt = DateTime.Now
            };

            _context.Attendances.Add(attendance);
            await _context.SaveChangesAsync();

            TempData["Success"] = "Attendance marked successfully!";
            return RedirectToAction("Index", "Home");
        }

        // POST: Attendance/CheckOut (Employee marks check out)
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> CheckOut()
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");
            var today = DateTime.Today;

            var attendance = await _context.Attendances
                .FirstOrDefaultAsync(a => a.EmployeeId == userId && a.Date == today);

            if (attendance == null)
            {
                TempData["Error"] = "Please mark check-in first.";
                return RedirectToAction("Index", "Home");
            }

            if (attendance.CheckOutTime.HasValue)
            {
                TempData["Info"] = "You have already checked out.";
                return RedirectToAction("Index", "Home");
            }

            attendance.CheckOutTime = DateTime.Now.TimeOfDay;
            await _context.SaveChangesAsync();

            TempData["Success"] = "Check-out marked successfully!";
            return RedirectToAction("Index", "Home");
        }

        // GET: Attendance/History (Employee views their own history)
        public async Task<IActionResult> History(int? month, int? year)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");
            var selectedMonth = month ?? DateTime.Today.Month;
            var selectedYear = year ?? DateTime.Today.Year;

            var attendances = await _context.Attendances
                .Where(a => a.EmployeeId == userId && 
                            a.Date.Month == selectedMonth && 
                            a.Date.Year == selectedYear)
                .OrderByDescending(a => a.Date)
                .ToListAsync();

            ViewBag.SelectedMonth = selectedMonth;
            ViewBag.SelectedYear = selectedYear;

            return View(attendances);
        }

        // GET: Attendance/Report (Admin - Monthly report)
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> Report(int? month, int? year, int? departmentId)
        {
            var selectedMonth = month ?? DateTime.Today.Month;
            var selectedYear = year ?? DateTime.Today.Year;

            var query = _context.Employees
                .Include(e => e.Department)
                .Include(e => e.Attendances!.Where(a => 
                    a.Date.Month == selectedMonth && a.Date.Year == selectedYear))
                .Where(e => e.IsActive)
                .AsQueryable();

            if (departmentId.HasValue)
            {
                query = query.Where(e => e.DepartmentId == departmentId);
            }

            var employees = await query.ToListAsync();

            ViewBag.SelectedMonth = selectedMonth;
            ViewBag.SelectedYear = selectedYear;
            ViewBag.Departments = new SelectList(
                await _context.Departments.Where(d => d.IsActive).ToListAsync(), 
                "DepartmentId", "Name", departmentId);
            ViewBag.DepartmentId = departmentId;

            return View(employees);
        }

        // POST: Attendance/AdminMark (Admin marks attendance for employee)
        [Authorize(Roles = "Admin")]
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> AdminMark(int employeeId, DateTime date, string status, string? remarks)
        {
            var existingAttendance = await _context.Attendances
                .FirstOrDefaultAsync(a => a.EmployeeId == employeeId && a.Date == date);

            if (existingAttendance != null)
            {
                existingAttendance.Status = status;
                existingAttendance.Remarks = remarks;
            }
            else
            {
                var attendance = new Attendance
                {
                    EmployeeId = employeeId,
                    Date = date,
                    Status = status,
                    CheckInTime = status == "Present" ? new TimeSpan(9, 0, 0) : null,
                    Remarks = remarks,
                    CreatedAt = DateTime.Now
                };
                _context.Attendances.Add(attendance);
            }

            await _context.SaveChangesAsync();
            TempData["Success"] = "Attendance updated successfully!";
            return RedirectToAction(nameof(Index), new { date = date.ToString("yyyy-MM-dd") });
        }
    }
}
