# Task Flow Manager

A production-ready task flow management mobile application built with Flutter and Supabase.

## Features

### User Roles
- **Admin/Manager**: Full system access
- **Employee/User**: Limited to own data

### Admin Features
1. **Task Management**
   - Create tasks for today or specific dates
   - Assign to specific employees or all employees
   - Track task states (Pending, In Progress, Completed, Revision, Mistake)
   - Filter tasks by date, employee, and status

2. **Employee Task Review**
   - View all employee tasks
   - Filter by employee, status, and date
   - Provide feedback and update status

3. **Manage Employees**
   - Create, edit, and delete employees
   - Set access permissions
   - View employee profiles with task and attendance history

4. **Reports/Issues**
   - Submit and track issues
   - Filter solved/unsolved reports
   - Add comments and feedback
   - Update report status

5. **Data Export**
   - Export to CSV format
   - Options: Attendance only, Tasks only, or Both
   - Filter by employee and date range

6. **Admin Profile**
   - Edit profile information
   - Change password
   - Logout

### Employee Features
1. **Task Management**
   - View assigned and self-created tasks
   - Today's tasks and filtered views
   - Auto-carry incomplete tasks to next day
   - Update task status

2. **Attendance**
   - Mark daily attendance (Present, Leave, Half Day)
   - View attendance history
   - Check-in/Check-out functionality

3. **My Data Export**
   - Export own CSV data
   - Options: Attendance, Tasks, or Both
   - Date range filtering

4. **Reports**
   - Create and submit issues
   - View and comment on reports
   - Help resolve problems

5. **Employee Profile**
   - Edit personal information
   - Change password
   - Logout

## Technical Stack

### Frontend
- **Flutter SDK 3.6**
- **Riverpod** for state management
- **Clean Architecture** with feature-based structure
- **Material Design 3** theming

### Backend
- **Supabase** (PostgreSQL database)
- **Row Level Security (RLS)** for data protection
- **Realtime subscriptions** for live updates
- **Storage** for file attachments

### Database Schema
The application uses the following main tables:
- `profiles` - User profiles and roles
- `tasks` - Task management
- `attendance` - Daily attendance tracking
- `reports` - Issue reporting system
- `task_assignments` - Many-to-many task assignments
- `task_comments` - Task discussions
- `report_comments` - Report discussions
- `employee_permissions` - Permission management
- `employee_audit_logs` - Audit trail

## Setup Instructions

### 1. Supabase Setup
1. Create a new Supabase project
2. Run the SQL script from `task flow manager.sql` to create all tables and RLS policies
3. Configure environment variables:
   - `SUPABASE_URL`: Your Supabase project URL
   - `SUPABASE_ANON_KEY`: Your Supabase anon key

### 2. Flutter Setup
1. Ensure Flutter SDK 3.6+ is installed
2. Clone this repository
3. Install dependencies:
   ```bash
   flutter pub get