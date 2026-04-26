# expense-tracker-sql
Developed a full-stack expense tracking application supporting multi-account management, transaction categorization, and budget monitoring. Implemented REST APIs and optimized database operations using indexing and relational schema design to ensure efficient data processing and real-time balance updates.

# 💰 ExpenseIQ — Expense Tracker (SQL Project)

A complete expense tracking system with MySQL database and interactive dashboard.

## Features
- MySQL schema with 5 tables, triggers, stored procedures, and views
- Window functions (RANK, DENSE_RANK, running totals)
- Budget alerts and monthly reports
- Interactive HTML dashboard (no framework needed)
- Multi-account support (bank, wallet, credit)

## Files
- `expense_tracker_schema.sql` — Full MySQL database schema + seed data
- `expense_tracker_dashboard.html` — Interactive frontend dashboard

## How to Run
1. Run the SQL: `mysql -u root -p < expense_tracker_schema.sql`
2. Open `expense_tracker_dashboard.html` in any browser
