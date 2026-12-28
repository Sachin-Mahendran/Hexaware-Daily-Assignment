# Set 3 – Hospital Patient Records

## 1. Normalisation to 3NF
The original wide sheet repeats patient, doctor and department details for each visit. It is separated into five tables:
- `patients`: patient name and address.
- `departments`: department name.
- `doctors`: doctor name and the department where the doctor works.
- `visits`: patient, doctor, visit date, diagnosis and prescription.
- `billing`: bill amount and bill status for a visit.

### Decomposition steps
1. Patient details are stored once in `patients`, not repeated for every visit.
2. Department names are stored once in `departments`.
3. Doctor details are stored in `doctors`; `department_id` links each doctor to a department.
4. Each visit is stored in `visits`; patient and doctor IDs connect the visit to the correct records.
5. Bill details are stored in `billing`; `visit_id` is unique so one visit has one billing row.

This reduces repeated data and makes updates easier.

## 2. Constraints
- Primary and foreign keys connect the tables.
- `visit_date` is a DATE and has a reasonable allowed range from 2000-01-01 to 2099-12-31.
- `bill_amount` must be zero or more.
- `bill_status` defaults to `OPEN`.

## 3. Database and table commands
`operations.sql` demonstrates creating a user-defined database and renaming a table. `database_demo.sql` separately demonstrates dropping and recreating a practice database. Do not run the drop command on a database containing important work.

MySQL manages the physical database files in its configured data directory. Dropping a database removes its database objects and associated stored data; users should not manually delete database files. The exact storage files and location depend on the MySQL installation and configuration.

## 4. Data changes and retrieval
`operations.sql` demonstrates inserting, updating and deleting sample records. It also retrieves patients visited in a selected month and doctors by department.

## 5. SQL and NoSQL comparison
See `SQL_vs_NoSQL_Comparison.md` for the required short comparison of structure, consistency, scalability and typical use.
