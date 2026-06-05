# HR Management System

A fully responsive HR Management System built with ASP.NET Core MVC and MySQL.

## 📸 Project Screenshots

---

### 🔐 Account Module

#### Login Page

![Login](https://i.ibb.co/x8BMHSgv/screencapture-localhost-5176-Account-Login-2026-06-05-13-53-15.png)

#### Change Password

![Change Password](https://i.ibb.co/ymqXYqkY/screencapture-localhost-5176-Account-Change-Password-2026-06-05-14-02-17.png)

#### Profile Page

![Profile](https://i.ibb.co/vvMcFCkx/screencapture-localhost-5176-Account-Profile-2026-06-05-14-02-05.png)

---

### 👨‍💼 Employee & Department

#### Employee List

![Employee](https://i.ibb.co/Q39YXG1p/screencapture-localhost-5176-Employee-2026-06-05-13-58-07.png)

#### Department List

![Department](https://i.ibb.co/601rG4bM/screencapture-localhost-5176-Department-2026-06-05-13-58-40.png)

---

### ⏱️ Attendance Module

#### Attendance Dashboard

![Attendance](https://i.ibb.co/5hMfrNg4/screencapture-localhost-5176-Attendance-2026-06-05-13-58-57.png)

#### Mark Attendance

![Mark Attendance](https://i.ibb.co/1f3F8ndk/screencapture-localhost-5176-Attendance-Mark-2026-06-05-13-59-55.png)

#### Attendance History

![Attendance History](https://i.ibb.co/VpC665dk/screencapture-localhost-5176-Attendance-History-2026-06-05-14-00-18.png)

---

### 📝 Leave Management

#### Apply Leave

![Apply Leave](https://i.ibb.co/wNx5qfMN/screencapture-localhost-5176-Leave-Apply-2026-06-05-14-00-32.png)

#### My Leaves

![My Leaves](https://i.ibb.co/0px5THsH/screencapture-localhost-5176-Leave-My-Leaves-2026-06-05-14-01-26.png)

#### Pending Leaves (Admin)

![Pending Leaves](https://i.ibb.co/GvKW3BBm/screencapture-localhost-5176-Leave-Pending-2026-06-05-13-59-32.png)

---

### 🏠 Dashboard

#### Home Page

![Dashboard](https://i.ibb.co/HT1rVV7p/screencapture-localhost-5176-2026-06-05-13-54-41.png)

## Features

### Admin Features

- **Dashboard** - View total employees, attendance counts, pending leaves
- **Employee Management** - Add, Edit, Delete, View employees (CRUD)
- **Department Management** - Manage company departments
- **Attendance Tracking** - View all employee attendance records
- **Leave Management** - Approve/Reject employee leave requests

### Employee Features

- **Login/Logout** - Secure authentication
- **View Profile** - See personal information
- **Mark Attendance** - Check-in/Check-out daily
- **Request Leave** - Apply for different types of leave
- **View Leave History** - Track leave request status

## Tech Stack

- **Backend**: ASP.NET Core 8.0 MVC
- **Database**: MySQL 8.0
- **ORM**: Entity Framework Core
- **Frontend**: Bootstrap 5, Font Awesome, Custom CSS
- **Authentication**: Cookie-based authentication

## Prerequisites

- .NET 10.0 SDK
- MySQL Server 8.0+
- Visual Studio 2022 / VS Code

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd HRManagementSystem
```

### 2. Setup MySQL Database

Run the SQL scripts in order from the `Database` folder:

```bash
mysql -u root -p < Database/01_CreateDatabase.sql
mysql -u root -p HRManagementDB < Database/02_CreateDepartmentsTable.sql
mysql -u root -p HRManagementDB < Database/03_CreateEmployeesTable.sql
mysql -u root -p HRManagementDB < Database/04_CreateAttendancesTable.sql
mysql -u root -p HRManagementDB < Database/05_CreateLeaveRequestsTable.sql
mysql -u root -p HRManagementDB < Database/06_SeedData.sql
```

Or run all at once in MySQL Workbench.

### 3. Configure Connection String

Update `appsettings.json` with your MySQL credentials:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=HRManagementDB;User=root;Password=your_password;"
  }
}
```

### 4. Run the Application

```bash
dotnet restore
dotnet run
```

The application will be available at `https://localhost:5001` or `http://localhost:5000`

## Default Login Credentials

### Admin

- **Email**: admin@company.com
- **Password**: Admin@123

### Employee

- **Email**: john.doe@company.com
- **Password**: Employee@123

## Database Structure

### Tables

1. **Departments** - Company departments
2. **Employees** - Employee information and login credentials
3. **Attendances** - Daily attendance records
4. **LeaveRequests** - Employee leave applications

### SQL Files (for Learning)

The `Database` folder contains individual SQL files:

| File                              | Description                       |
| --------------------------------- | --------------------------------- |
| `01_CreateDatabase.sql`           | Create database                   |
| `02_CreateDepartmentsTable.sql`   | Departments table with indexes    |
| `03_CreateEmployeesTable.sql`     | Employees table with foreign keys |
| `04_CreateAttendancesTable.sql`   | Attendances table                 |
| `05_CreateLeaveRequestsTable.sql` | Leave requests table              |
| `06_SeedData.sql`                 | Sample data                       |
| `07_DepartmentQueries.sql`        | Department CRUD queries           |
| `08_EmployeeQueries.sql`          | Employee CRUD queries             |
| `09_AttendanceQueries.sql`        | Attendance queries                |
| `10_LeaveRequestQueries.sql`      | Leave request queries             |
| `11_DashboardQueries.sql`         | Dashboard statistics queries      |

## Project Structure

```
HRManagementSystem/
├── Controllers/
│   ├── AccountController.cs
│   ├── AttendanceController.cs
│   ├── DepartmentController.cs
│   ├── EmployeeController.cs
│   ├── HomeController.cs
│   └── LeaveController.cs
├── Data/
│   ├── ApplicationDbContext.cs
│   └── SeedData.cs
├── Database/
│   └── [SQL files for learning]
├── Models/
│   ├── Attendance.cs
│   ├── Department.cs
│   ├── Employee.cs
│   ├── LeaveRequest.cs
│   └── ViewModels/
├── Views/
│   ├── Account/
│   ├── Attendance/
│   ├── Department/
│   ├── Employee/
│   ├── Home/
│   ├── Leave/
│   └── Shared/
├── wwwroot/
│   ├── css/
│   └── js/
├── Program.cs
├── appsettings.json
└── HRManagementSystem.csproj
```

## Responsive Design

The application is fully responsive and works on:

- Desktop (1200px+)
- Tablet (768px - 1199px)
- Mobile (< 768px)

Features:

- Collapsible sidebar navigation
- Mobile-friendly data tables with card views
- Touch-friendly buttons and inputs
- Responsive charts and statistics

## Screenshots

### Login Page

Clean, centered login form with validation.

### Admin Dashboard

Overview with statistics cards, charts, and quick actions.

### Employee Management

Full CRUD operations with search and pagination.

### Attendance Tracking

Mark attendance with check-in/check-out times.

### Leave Management

Apply for leaves, view history, approve/reject requests.

## License

This project is for educational purposes.
