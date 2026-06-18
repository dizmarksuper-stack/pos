# Project Instructions: Advanced Supermarket POS System

This document outlines the comprehensive business and technical requirements for building a production-ready, offline-first Supermarket Point of Sale (POS) system using **HTML5, Tailwind CSS, Vanilla JavaScript (ES6+), and Dexie.js (IndexedDB)**.

---

## 1. Project Overview & Architecture
The system must be highly responsive, optimized for desktop/touch-screen terminal displays (typically 1920x1080 or 1366x768), and capable of running entirely offline. 

### Core Tech Stack:
*   **Frontend UI:** HTML5, Tailwind CSS (via CDN or PostCSS) for utility-first, rapid styling.
*   **Iconography:** FontAwesome / Heroicons.
*   **State & Database:** Vanilla JS with **Dexie.js** to manage IndexedDB seamlessly.
*   **Components:** Modular JS files (Components/Modules) to keep code clean without a heavy framework.

---

## 2. Business Requirements (Functional Modules)

### 2.1. Billing & Checkout Dashboard (The Core Terminal)
*   **Barcode Scanner Integration:** 
    *   Must continuously listen to global keyboard inputs to catch barcode scanner data.
    *   Automatically add the product to the cart if a valid barcode is scanned, incrementing quantity if it already exists.
*   **Product Search:** Real-time search bar by Product Name, SKU, or Category for items without barcodes (e.g., loose vegetables).
*   **Cart Management:**
    *   Dynamic updating of quantities, unit prices, discounts (percentage or fixed amount), and taxes (VAT/NBT).
    *   **Hold/Suspend Bill:** Ability to save the current cart state (Hold Bill) and resume it later so the cashier can serve the next customer.
*   **Payment Gateway Interface:**
    *   Support multiple payment methods: **Cash, Card, Mobile Wallet (QR), and Credit/Loyalty Points**.
    *   Split payment capability (e.g., paying partly in cash, partly by card).
    *   Instant change calculation display for cash payments.
*   **Keyboard Shortcuts:** Cashier must be able to operate entirely via keyboard (e.g., `F2` to focus search, `F8` to hold bill, `F9` to pay, `NumPlus` to increase quantity).

### 2.2. Inventory & Stock Management
*   **Product Database:** Fields for Product Name, Barcode/SKU, Category, Cost Price, Selling Price, Wholesale Price, Tax Rate, Stock Quantity, and Reorder Level.
*   **Batch & Expiry Tracking:** Supermarkets handle perishables. Support tracking items by Batch Number and Expiry Date.
*   **Low Stock Alerts:** Dashboard warnings when items drop below their defined "Reorder Level".
*   **Supplier Management:** Directory of suppliers linked to product purchases.

### 2.3. Customer & Loyalty Program
*   **Customer Profiles:** Walk-in tier vs. Registered Loyalty Members (Name, Phone Number, Tier).
*   **Loyalty Points System:** 
    *   Configurable rules (e.g., Earn 1 point for every Rs. 100 spent).
    *   Redemption logic (e.g., 1 point = Rs. 1 discount on the next bill).

### 2.4. Reports & Analytics
*   **X-Report (Mid-day shift reading):** Summary of current shift sales without closing the drawer.
*   **Z-Report (End-of-day closeout):** Final sales tally by payment method, total taxes collected, total discounts given, and resets the daily drawer.
*   **Inventory Valuation:** Live reporting on total stock value based on Cost Price vs. Selling Price.

### 2.5. User Management & Security
*   **Role-Based Access Control (RBAC):**
    *   *Cashier:* Access only to Billing Terminal, Hold Bills, and basic Customer lookups. Cannot delete items from a cart or give manual discounts without supervisor approval.
    *   *Manager/Admin:* Full access to Inventory, Reports, Price changes, and User configurations.

---

## 3. Technical Requirements & Database Schema (Dexie.js)

To achieve high performance and offline reliability, Dexie.js will store all structural data locally.

### 3.1. Database Schema Initializer
Initialize Dexie with the following tables and indexes:

```javascript
const db = new Dexie('SupermarketPOS');

db.version(1).stores({
  users: '++id, username, role, status',
  products: '++id, &barcode, name, categoryId, stock, reorderLevel',
  categories: '++id, name',
  customers: '++id, &phone, name, loyaltyPoints',
  sales: '++id, invoiceNo, timestamp, cashierId, totalAmount, paymentMethod, status',
  saleItems: '++id, saleId, productId, quantity, price, discount',
  holdBills: '++id, timestamp, holdData',
  suppliers: '++id, name, contact'
});