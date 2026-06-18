-- Supermarket POS Centralized Database Schema (MySQL)

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(255) NOT NULL,
    password VARCHAR(255) NOT NULL,
    fullName VARCHAR(255) NULL,
    role VARCHAR(50),
    status VARCHAR(50),
    branchId INT NULL
);

CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    barcode VARCHAR(255) UNIQUE,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(50) DEFAULT 'product',
    categoryId INT,
    stock INT DEFAULT 0,
    reorderLevel INT DEFAULT 0,
    price DECIMAL(10,2) DEFAULT 0.00,
    cost DECIMAL(10,2) DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    phone VARCHAR(50) UNIQUE,
    name VARCHAR(255),
    email VARCHAR(255) NULL,
    loyaltyPoints INT DEFAULT 0,
    creditLimit DECIMAL(10,2) DEFAULT 0.00,
    outstandingBalance DECIMAL(10,2) DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS suppliers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    contact VARCHAR(255),
    email VARCHAR(255) NULL,
    address TEXT NULL
);

CREATE TABLE IF NOT EXISTS branches (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50),
    contact VARCHAR(255),
    address TEXT
);

CREATE TABLE IF NOT EXISTS branchStocks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    branchId INT,
    productId INT,
    stock INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS sales (
    id INT AUTO_INCREMENT PRIMARY KEY,
    invoiceNo VARCHAR(100) UNIQUE,
    timestamp DATETIME,
    cashierId INT,
    subtotal DECIMAL(10,2) DEFAULT 0.00,
    discount DECIMAL(10,2) DEFAULT 0.00,
    totalAmount DECIMAL(10,2),
    cashReceived DECIMAL(10,2) DEFAULT 0.00,
    changeAmount DECIMAL(10,2) DEFAULT 0.00,
    paymentMethod VARCHAR(50),
    status VARCHAR(50),
    branchId INT,
    customerId INT NULL
);

CREATE TABLE IF NOT EXISTS saleItems (
    id INT AUTO_INCREMENT PRIMARY KEY,
    saleId INT,
    productId INT,
    productName VARCHAR(255) NULL,
    quantity INT,
    price DECIMAL(10,2),
    discount DECIMAL(10,2) DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS purchases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    purchaseNo VARCHAR(100) UNIQUE,
    supplierId INT,
    timestamp DATETIME,
    totalAmount DECIMAL(10,2),
    paidAmount DECIMAL(10,2) DEFAULT 0.00,
    status VARCHAR(50),
    paymentMethod VARCHAR(50),
    accountId INT NULL,
    branchId INT
);

CREATE TABLE IF NOT EXISTS purchaseItems (
    id INT AUTO_INCREMENT PRIMARY KEY,
    purchaseId INT,
    productId INT,
    quantity INT,
    costPrice DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS expenses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    expenseNo VARCHAR(100) UNIQUE,
    category VARCHAR(100),
    accountId INT,
    timestamp DATETIME,
    branchId INT,
    amount DECIMAL(10,2) DEFAULT 0.00,
    description TEXT
);

CREATE TABLE IF NOT EXISTS stockTransfers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    transferNo VARCHAR(100) UNIQUE,
    sourceBranchId INT,
    destinationBranchId INT,
    timestamp DATETIME,
    status VARCHAR(50),
    totalQty INT
);

CREATE TABLE IF NOT EXISTS stockTransferItems (
    id INT AUTO_INCREMENT PRIMARY KEY,
    transferId INT,
    productId INT,
    quantity INT
);

CREATE TABLE IF NOT EXISTS stockLedger (
    id INT AUTO_INCREMENT PRIMARY KEY,
    productId INT,
    branchId INT,
    type VARCHAR(50),
    quantity INT,
    oldStock INT,
    newStock INT,
    reference VARCHAR(100),
    timestamp DATETIME
);

CREATE TABLE IF NOT EXISTS currencies (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(10),
    name VARCHAR(100),
    symbol VARCHAR(10),
    rateToBase DECIMAL(10,4),
    isBase TINYINT(1) DEFAULT 0
);

CREATE TABLE IF NOT EXISTS chartOfAccounts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50),
    name VARCHAR(255),
    type VARCHAR(50),
    currencyId INT,
    parentId INT NULL,
    isActive TINYINT(1) DEFAULT 1,
    description TEXT
);

CREATE TABLE IF NOT EXISTS journalEntries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    reference VARCHAR(100),
    timestamp DATETIME,
    description TEXT,
    currencyId INT NULL,
    exchangeRate DECIMAL(10,4) NULL
);

CREATE TABLE IF NOT EXISTS journalLines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entryId INT,
    accountId INT,
    type VARCHAR(10), -- 'DR' or 'CR'
    amount DECIMAL(10,2),
    baseAmount DECIMAL(10,2),
    branchId INT NULL,
    contactId INT NULL
);

CREATE TABLE IF NOT EXISTS recurringEntries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255),
    amount DECIMAL(10,2),
    frequency VARCHAR(50),
    nextRunDate DATE,
    drAccountId INT,
    crAccountId INT
);

CREATE TABLE IF NOT EXISTS holdBills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    timestamp DATETIME,
    holdData JSON
);

CREATE TABLE IF NOT EXISTS accounts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255),
    type VARCHAR(50),
    balance DECIMAL(10,2) DEFAULT 0.00,
    branchId INT NULL,
    isActive TINYINT(1) DEFAULT 1,
    description TEXT NULL
);

CREATE TABLE IF NOT EXISTS accountTransactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    accountId INT,
    type VARCHAR(10),
    amount DECIMAL(10,2),
    description TEXT,
    reference VARCHAR(100),
    timestamp DATETIME,
    branchId INT NULL
);

-- Seed Data
INSERT INTO users (username, password, fullName, role, status) VALUES ('admin', 'admin123', 'Administrator', 'admin', 'active');
INSERT INTO currencies (code, name, symbol, rateToBase, isBase) VALUES ('LKR', 'Sri Lankan Rupee', 'Rs', 1.0000, 1);
INSERT INTO branches (name, code, contact, address) VALUES ('Main Branch', 'MAIN', '', '');
INSERT INTO accounts (name, type, balance, isActive, description) VALUES ('Main Cash', 'cash', 0.00, 1, 'Main cash account');
INSERT INTO accounts (name, type, balance, isActive, description) VALUES ('Bank Account', 'bank', 0.00, 1, 'Primary bank account');


CREATE TABLE `roles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `permissions` text DEFAULT NULL,
  `isSystem` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `roles` (`id`, `name`, `permissions`, `isSystem`) VALUES
(1, 'admin', '["all"]', 1),
(2, 'manager', '["view_dashboard","manage_inventory","view_reports"]', 1),
(3, 'cashier', '["view_pos","process_sales"]', 1);


INSERT INTO chartOfAccounts (id, code, name, type, isActive) VALUES
(1, '1000', 'Cash', 'Asset', 1),
(2, '1010', 'Bank', 'Asset', 1),
(3, '1100', 'Accounts Receivable', 'Asset', 1),
(4, '1200', 'Inventory', 'Asset', 1),
(5, '2000', 'Accounts Payable', 'Liability', 1),
(6, '2100', 'Sales Tax Payable', 'Liability', 1),
(7, '3000', 'Owner Equity', 'Equity', 1),
(8, '3100', 'Retained Earnings', 'Equity', 1),
(9, '4000', 'Sales Revenue', 'Revenue', 1),
(10, '4100', 'Service Revenue', 'Revenue', 1),
(11, '4200', 'Discount Given', 'Expense', 1),
(12, '5000', 'Cost of Goods Sold', 'Expense', 1),
(13, '6000', 'Operating Expenses', 'Expense', 1),
(14, '6100', 'Rent Expense', 'Expense', 1),
(15, '6200', 'Utilities Expense', 'Expense', 1),
(16, '6300', 'Salaries Expense', 'Expense', 1),
(17, '6400', 'Stock Adjustments', 'Expense', 1),
(18, '7000', 'Other Income', 'Revenue', 1);
