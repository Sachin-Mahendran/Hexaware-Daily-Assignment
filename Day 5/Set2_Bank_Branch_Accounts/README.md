# Set 2 – Bank Branch Accounts

## 1. Normalisation to 3NF
The original sheet repeats customer address, branch and relationship-manager details for each account. The data is separated into:
- `customers`: customer name and address.
- `branches`: branch details.
- `relationship_managers`: manager details.
- `branch_managers`: which manager is assigned to which branch.
- `accounts`: account number, type, balance, opening date and related IDs.

The `branch_managers` table uses a **composite primary key** made from `branch_id` and `manager_id`. This prevents the same manager-to-branch assignment from being entered twice. The account number is a candidate key because it is unique. The generated `account_id` is also a candidate key / primary key.

## 2. Data types
- `INT`: numeric IDs.
- `VARCHAR`: names, addresses, phone numbers and account numbers because these are text and may contain leading zeroes.
- `DECIMAL(12,2)`: balances because money needs exact decimal values with two digits after the decimal point.
- `DATE`: account opening date.
- `CHECK`: balance must be zero or more; account type must be one of the listed values.

## 3. DROP, TRUNCATE and DELETE
`operations.sql` creates a separate test table and demonstrates all three commands. The test is designed to be run in steps. It records what happens to rows and the AUTO_INCREMENT counter. `DELETE` removes selected rows, `TRUNCATE` empties the table and resets AUTO_INCREMENT in MySQL, and `DROP` removes the table itself. `TRUNCATE` and `DROP` cause implicit commits in MySQL and cannot be rolled back like ordinary transactional DELETE operations.

## 4. Data changes and retrieval
The script demonstrates INSERT, UPDATE, DELETE and the required `AND`, `OR`, `IN`, `BETWEEN` and `LIKE` operators. It uses 1 July 2026 to 30 September 2026 as the previous quarter based on the assignment date (14 October 2026), so the sample query returns matching accounts.

## 5. ALTER TABLE
The script adds `kyc_status`, renames a practice table and drops a named CHECK constraint. The comments explain each change.
