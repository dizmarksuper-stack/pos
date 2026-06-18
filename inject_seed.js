const fs = require('fs');
const path = require('path');
const dbSqlPath = path.join('c:', 'Users', 'DIZMARK PVT LTD', 'Desktop', 'pos 2', 'api', 'index.php');
let php = fs.readFileSync(dbSqlPath, 'utf8');

if (!php.includes("case 'seedCOA':")) {
    const seedCase = `
        case 'seedCOA':
            $pdo->exec("INSERT INTO chartOfAccounts (code, name, type, isActive, isSystem) VALUES
                ('1000', 'Cash', 'Asset', 1, 1),
                ('1010', 'Bank', 'Asset', 1, 1),
                ('1100', 'Accounts Receivable', 'Asset', 1, 1),
                ('1200', 'Inventory', 'Asset', 1, 1),
                ('2000', 'Accounts Payable', 'Liability', 1, 1),
                ('2100', 'Sales Tax Payable', 'Liability', 1, 1),
                ('3000', 'Owner Equity', 'Equity', 1, 1),
                ('3100', 'Retained Earnings', 'Equity', 1, 1),
                ('4000', 'Sales Revenue', 'Revenue', 1, 1),
                ('4100', 'Service Revenue', 'Revenue', 1, 1),
                ('4200', 'Discount Given', 'Expense', 1, 1),
                ('5000', 'Cost of Goods Sold', 'Expense', 1, 1),
                ('6000', 'Operating Expenses', 'Expense', 1, 1),
                ('6100', 'Rent Expense', 'Expense', 1, 1),
                ('6200', 'Utilities Expense', 'Expense', 1, 1),
                ('6300', 'Salaries Expense', 'Expense', 1, 1),
                ('6400', 'Stock Adjustments', 'Expense', 1, 1),
                ('7000', 'Other Income', 'Revenue', 1, 1)
            ");
            echo json_encode(['success' => true]);
            break;
`;
    php = php.replace('switch ($action) {', 'switch ($action) {' + seedCase);
    fs.writeFileSync(dbSqlPath, php, 'utf8');
    console.log('Added seedCOA action');
} else {
    console.log('Action exists');
}
