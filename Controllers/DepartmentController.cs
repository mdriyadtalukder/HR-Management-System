using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Microsoft.EntityFrameworkCore;
using HRManagementSystem.Data;
using HRManagementSystem.Models;

namespace HRManagementSystem.Controllers
{
    [Authorize(Roles = "Admin")]
    public class DepartmentController : Controller
    {
        private readonly ApplicationDbContext _context;

        public DepartmentController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Department
        public async Task<IActionResult> Index()
        {
            var departments = await _context.Departments
                .Where(d => d.IsActive)
                .Select(d => new 
                {
                    Department = d,
                    EmployeeCount = d.Employees!.Count(e => e.IsActive)
                })
                .ToListAsync();

            ViewBag.EmployeeCounts = departments.ToDictionary(d => d.Department.DepartmentId, d => d.EmployeeCount);
            return View(departments.Select(d => d.Department).ToList());
        }

        // GET: Department/Details/5
        public async Task<IActionResult> Details(int? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var department = await _context.Departments
                .Include(d => d.Employees!.Where(e => e.IsActive))
                .FirstOrDefaultAsync(d => d.DepartmentId == id);

            if (department == null)
            {
                return NotFound();
            }

            return View(department);
        }

        // GET: Department/Create
        public IActionResult Create()
        {
            return View();
        }

        // POST: Department/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(Department department)
        {
            if (await _context.Departments.AnyAsync(d => d.Name == department.Name && d.IsActive))
            {
                ModelState.AddModelError("Name", "Department name already exists");
            }

            if (ModelState.IsValid)
            {
                department.CreatedAt = DateTime.Now;
                _context.Add(department);
                await _context.SaveChangesAsync();
                TempData["Success"] = "Department created successfully!";
                return RedirectToAction(nameof(Index));
            }
            return View(department);
        }

        // GET: Department/Edit/5
        public async Task<IActionResult> Edit(int? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var department = await _context.Departments.FindAsync(id);
            if (department == null)
            {
                return NotFound();
            }
            return View(department);
        }

        // POST: Department/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Edit(int id, Department department)
        {
            if (id != department.DepartmentId)
            {
                return NotFound();
            }

            if (await _context.Departments.AnyAsync(d => d.Name == department.Name && d.DepartmentId != id && d.IsActive))
            {
                ModelState.AddModelError("Name", "Department name already exists");
            }

            if (ModelState.IsValid)
            {
                try
                {
                    var existing = await _context.Departments.AsNoTracking()
                        .FirstOrDefaultAsync(d => d.DepartmentId == id);
                    
                    if (existing != null)
                    {
                        department.CreatedAt = existing.CreatedAt;
                    }

                    _context.Update(department);
                    await _context.SaveChangesAsync();
                    TempData["Success"] = "Department updated successfully!";
                    return RedirectToAction(nameof(Index));
                }
                catch (DbUpdateConcurrencyException)
                {
                    if (!DepartmentExists(department.DepartmentId))
                    {
                        return NotFound();
                    }
                    throw;
                }
            }
            return View(department);
        }

        // GET: Department/Delete/5
        public async Task<IActionResult> Delete(int? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var department = await _context.Departments
                .FirstOrDefaultAsync(d => d.DepartmentId == id);

            if (department == null)
            {
                return NotFound();
            }

            ViewBag.EmployeeCount = await _context.Employees
                .CountAsync(e => e.DepartmentId == id && e.IsActive);

            return View(department);
        }

        // POST: Department/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> DeleteConfirmed(int id)
        {
            var hasEmployees = await _context.Employees.AnyAsync(e => e.DepartmentId == id && e.IsActive);
            
            if (hasEmployees)
            {
                TempData["Error"] = "Cannot delete department with active employees!";
                return RedirectToAction(nameof(Index));
            }

            var department = await _context.Departments.FindAsync(id);
            if (department != null)
            {
                department.IsActive = false;
                await _context.SaveChangesAsync();
                TempData["Success"] = "Department deleted successfully!";
            }
            return RedirectToAction(nameof(Index));
        }

        private bool DepartmentExists(int id)
        {
            return _context.Departments.Any(d => d.DepartmentId == id);
        }
    }
}
