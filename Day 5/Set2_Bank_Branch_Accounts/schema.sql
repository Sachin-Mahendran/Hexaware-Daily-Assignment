CREATE DATABASE IF NOT EXISTS bank_branch_accounts;
USE bank_branch_accounts;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    address VARCHAR(150) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL,
    branch_city VARCHAR(60) NOT NULL,
    branch_code VARCHAR(10) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE relationship_managers (
    manager_id INT AUTO_INCREMENT PRIMARY KEY,
    manager_name VARCHAR(80) NOT NULL,
    manager_phone VARCHAR(15) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE branch_managers (
    branch_id INT NOT NULL,
    manager_id INT NOT NULL,
    PRIMARY KEY (branch_id, manager_id),
    CONSTRAINT fk_bm_branch FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id),
    CONSTRAINT fk_bm_manager FOREIGN KEY (manager_id)
        REFERENCES relationship_managers(manager_id)
) ENGINE=InnoDB;

CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    manager_id INT NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    opened_date DATE NOT NULL,
    CONSTRAINT chk_account_balance CHECK (balance >= 0),
    CONSTRAINT chk_account_type CHECK (account_type IN ('SAVINGS', 'CURRENT', 'SALARY')),
    CONSTRAINT fk_account_customer FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),
    CONSTRAINT fk_account_branch_manager FOREIGN KEY (branch_id, manager_id)
        REFERENCES branch_managers(branch_id, manager_id)
) ENGINE=InnoDB;
