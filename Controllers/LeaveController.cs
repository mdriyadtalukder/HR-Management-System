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
    public class LeaveController : Controller
    {
        private readonly ApplicationDbContext _context;

        public LeaveController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Leave (Admin - View all)
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> Index(string? status)
        {
            var leaves = _context.LeaveRequests
                .Include(l => l.Employee)
                .ThenInclude(e => e!.Department)
                .AsQueryable();

            if (!string.IsNullOrEmpty(status))
            {
                leaves = leaves.Where(l => l.Status == status);
            }

            ViewBag.SelectedStatus = status;

            return View(await leaves.OrderByDescending(l => l.AppliedAt).ToListAsync());
        }

        // GET: Leave/Pending (Admin - View pending only)
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> Pending()
        {
            var pendingLeaves = await _context.LeaveRequests
                .Include(l => l.Employee)
                .ThenInclude(e => e!.Department)
                .Where(l => l.Status == "Pending")
                .OrderBy(l => l.AppliedAt)
                .ToListAsync();

            return View(pendingLeaves);
        }

        // GET: Leave/MyLeaves (Employee - View own leaves)
        public async Task<IActionResult> MyLeaves()
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");

            var leaves = await _context.LeaveRequests
                .Where(l => l.EmployeeId == userId)
                .OrderByDescending(l => l.AppliedAt)
                .ToListAsync();

            return View(leaves);
        }

        // GET: Leave/Apply
        public IActionResult Apply()
        {
            return View(new LeaveRequestViewModel());
        }

        // POST: Leave/Apply
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Apply(LeaveRequestViewModel model)
        {
            if (model.EndDate < model.StartDate)
            {
                ModelState.AddModelError("EndDate", "End date must be after start date");
            }

            if (model.StartDate < DateTime.Today)
            {
                ModelState.AddModelError("StartDate", "Start date cannot be in the past");
            }

            if (!ModelState.IsValid)
            {
                return View(model);
            }

            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");

            // Check for overlapping leave requests
            var hasOverlap = await _context.LeaveRequests
                .AnyAsync(l => l.EmployeeId == userId &&
                              l.Status != "Rejected" &&
                              ((l.StartDate <= model.EndDate && l.EndDate >= model.StartDate)));

            if (hasOverlap)
            {
                ModelState.AddModelError("", "You already have a leave request for these dates");
                return View(model);
            }

            var leaveRequest = new LeaveRequest
            {
                EmployeeId = userId,
                LeaveType = model.LeaveType,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                Reason = model.Reason,
                Status = "Pending",
                AppliedAt = DateTime.Now
            };

            _context.LeaveRequests.Add(leaveRequest);
            await _context.SaveChangesAsync();

            TempData["Success"] = "Leave request submitted successfully!";
            return RedirectToAction(nameof(MyLeaves));
        }

        // GET: Leave/Details/5
        public async Task<IActionResult> Details(int? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var leave = await _context.LeaveRequests
                .Include(l => l.Employee)
                .ThenInclude(e => e!.Department)
                .FirstOrDefaultAsync(l => l.LeaveRequestId == id);

            if (leave == null)
            {
                return NotFound();
            }

            // Check if user can view this leave (admin or own leave)
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");
            var userRole = User.FindFirstValue(ClaimTypes.Role);

            if (userRole != "Admin" && leave.EmployeeId != userId)
            {
                return Forbid();
            }

            return View(leave);
        }

        // POST: Leave/Approve/5
        [Authorize(Roles = "Admin")]
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Approve(int id, string? adminRemarks)
        {
            var leave = await _context.LeaveRequests.FindAsync(id);
            
            if (leave == null)
            {
                return NotFound();
            }

            if (leave.Status != "Pending")
            {
                TempData["Error"] = "This leave request has already been processed.";
                return RedirectToAction(nameof(Pending));
            }

            var adminId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");

            leave.Status = "Approved";
            leave.ApprovedBy = adminId;
            leave.ApprovedAt = DateTime.Now;
            leave.AdminRemarks = adminRemarks;

            await _context.SaveChangesAsync();

            TempData["Success"] = "Leave request approved successfully!";
            return RedirectToAction(nameof(Pending));
        }

        // POST: Leave/Reject/5
        [Authorize(Roles = "Admin")]
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Reject(int id, string? adminRemarks)
        {
            var leave = await _context.LeaveRequests.FindAsync(id);
            
            if (leave == null)
            {
                return NotFound();
            }

            if (leave.Status != "Pending")
            {
                TempData["Error"] = "This leave request has already been processed.";
                return RedirectToAction(nameof(Pending));
            }

            var adminId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");

            leave.Status = "Rejected";
            leave.ApprovedBy = adminId;
            leave.ApprovedAt = DateTime.Now;
            leave.AdminRemarks = adminRemarks;

            await _context.SaveChangesAsync();

            TempData["Success"] = "Leave request rejected.";
            return RedirectToAction(nameof(Pending));
        }

        // POST: Leave/Cancel/5 (Employee cancels own pending leave)
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Cancel(int id)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier) ?? "0");
            
            var leave = await _context.LeaveRequests
                .FirstOrDefaultAsync(l => l.LeaveRequestId == id && l.EmployeeId == userId);
            
            if (leave == null)
            {
                return NotFound();
            }

            if (leave.Status != "Pending")
            {
                TempData["Error"] = "Only pending leave requests can be cancelled.";
                return RedirectToAction(nameof(MyLeaves));
            }

            _context.LeaveRequests.Remove(leave);
            await _context.SaveChangesAsync();

            TempData["Success"] = "Leave request cancelled successfully!";
            return RedirectToAction(nameof(MyLeaves));
        }
    }
}
