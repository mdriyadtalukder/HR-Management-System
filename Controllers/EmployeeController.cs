using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using HRManagementSystem.Data;
using HRManagementSystem.Models;

namespace HRManagementSystem.Controllers
{
    [Authorize(Roles = "Admin")]
    public class EmployeeController : Controller
    {
        private readonly ApplicationDbContext _context;

        public EmployeeController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Employee
        public async Task<IActionResult> Index(string? searchString, int? departmentId)
        {
            var employees = _context.Employees
                .Include(e => e.Department)
                .Where(e => e.IsActive)
                .AsQueryable();

            if (!string.IsNullOrEmpty(searchString))
            {
                employees = employees.Where(e =>
                    e.FirstName.Contains(searchString) ||
                    e.LastName.Contains(searchString) ||
                    e.Email.Contains(searchString));
            }

            if (departmentId.HasValue)
            {
                employees = employees.Where(e => e.DepartmentId == departmentId);
            }

            ViewBag.Departments = new SelectList(
                await _context.Departments.Where(d => d.IsActive).ToListAsync(),
                "DepartmentId", "Name");
            ViewBag.SearchString = searchString;
            ViewBag.DepartmentId = departmentId;

            return View(await employees.OrderBy(e => e.FirstName).ToListAsync());
        }

        // GET: Employee/Details/5
        public async Task<IActionResult> Details(int? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var employee = await _context.Employees
                .Include(e => e.Department)
                .Include(e => e.Attendances.OrderByDescending(a => a.Date).Take(10))
                .Include(e => e.LeaveRequests.OrderByDescending(l => l.AppliedAt).Take(10))
                .FirstOrDefaultAsync(e => e.EmployeeId == id);

            if (employee == null)
            {
                return NotFound();
            }

            return View(employee);
        }

        // GET: Employee/Create
        public async Task<IActionResult> Create()
        {
            ViewBag.Departments = new SelectList(
                await _context.Departments.Where(d => d.IsActive).ToListAsync(),
                "DepartmentId", "Name");
            return View();
        }

        // POST: Employee/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(Employee employee)
        {
            if (await _context.Employees.AnyAsync(e => e.Email == employee.Email))
            {
                ModelState.AddModelError("Email", "Email already exists");
            }

            if (ModelState.IsValid)
            {
                employee.Password = BCrypt.Net.BCrypt.HashPassword(employee.Password);
                employee.CreatedAt = DateTime.Now;
                _context.Add(employee);
                await _context.SaveChangesAsync();
                TempData["Success"] = "Employee created successfully!";
                return RedirectToAction(nameof(Index));
            }

            ViewBag.Departments = new SelectList(
                await _context.Departments.Where(d => d.IsActive).ToListAsync(),
                "DepartmentId", "Name", employee.DepartmentId);
            return View(employee);
        }

        // GET: Employee/Edit/5
        public async Task<IActionResult> Edit(int? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var employee = await _context.Employees.FindAsync(id);
            if (employee == null)
            {
                return NotFound();
            }

            ViewBag.Departments = new SelectList(
                await _context.Departments.Where(d => d.IsActive).ToListAsync(),
                "DepartmentId", "Name", employee.DepartmentId);
            return View(employee);
        }

        // POST: Employee/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Edit(int id, Employee employee, string? newPassword)
        {
            if (id != employee.EmployeeId)
            {
                return NotFound();
            }

            var existingEmployee = await _context.Employees.AsNoTracking()
                .FirstOrDefaultAsync(e => e.EmployeeId == id);

            if (existingEmployee == null)
            {
                return NotFound();
            }

            // Check for duplicate email
            if (await _context.Employees.AnyAsync(e => e.Email == employee.Email && e.EmployeeId != id))
            {
                ModelState.AddModelError("Email", "Email already exists");
            }

            // Keep the old password if not changing
            if (string.IsNullOrEmpty(newPassword))
            {
                employee.Password = existingEmployee.Password;
                ModelState.Remove("Password");
            }
            else
            {
                employee.Password = BCrypt.Net.BCrypt.HashPassword(newPassword);
            }

            if (ModelState.IsValid)
            {
                try
                {
                    employee.CreatedAt = existingEmployee.CreatedAt;
                    _context.Update(employee);
                    await _context.SaveChangesAsync();
                    TempData["Success"] = "Employee updated successfully!";
                    return RedirectToAction(nameof(Index));
                }
                catch (DbUpdateConcurrencyException)
                {
                    if (!EmployeeExists(employee.EmployeeId))
                    {
                        return NotFound();
                    }
                    throw;
                }
            }

            ViewBag.Departments = new SelectList(
                await _context.Departments.Where(d => d.IsActive).ToListAsync(),
                "DepartmentId", "Name", employee.DepartmentId);
            return View(employee);
        }

        // GET: Employee/Delete/5
        public async Task<IActionResult> Delete(int? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var employee = await _context.Employees
                .Include(e => e.Department)
                .FirstOrDefaultAsync(e => e.EmployeeId == id);

            if (employee == null)
            {
                return NotFound();
            }

            return View(employee);
        }

        // POST: Employee/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> DeleteConfirmed(int id)
        {
            var employee = await _context.Employees.FindAsync(id);
            if (employee != null)
            {
                // Soft delete
                employee.IsActive = false;
                await _context.SaveChangesAsync();
                TempData["Success"] = "Employee deleted successfully!";
            }
            return RedirectToAction(nameof(Index));
        }

        private bool EmployeeExists(int id)
        {
            return _context.Employees.Any(e => e.EmployeeId == id);
        }
    }
}
