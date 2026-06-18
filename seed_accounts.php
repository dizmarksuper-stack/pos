<?php
require 'api/config.php';

try {
    $accounts = [
        ['1200', 'Inventory Asset', 'asset', 'Current inventory value'],
        ['2000', 'Accounts Payable', 'liability', 'Money owed to suppliers'],
        ['4000', 'Sales Revenue', 'revenue', 'Income from sales'],
        ['5000', 'Cost of Goods Sold', 'expense', 'Direct cost of items sold'],
        ['1000', 'Cash on Hand', 'asset', 'Physical cash']
    ];

    foreach ($accounts as $acc) {
        $stmt = $pdo->prepare("SELECT id FROM chartOfAccounts WHERE code = ?");
        $stmt->execute([$acc[0]]);
        if (!$stmt->fetch()) {
            $insert = $pdo->prepare("INSERT INTO chartOfAccounts (code, name, type, isActive, description) VALUES (?, ?, ?, 1, ?)");
            $insert->execute([$acc[0], $acc[1], $acc[2], $acc[3]]);
            echo "Added account: {$acc[0]} - {$acc[1]}\n";
        }
    }
    echo "Chart of Accounts seeded successfully!\n";
} catch(Exception $e) {
    echo 'Error: ' . $e->getMessage();
}
