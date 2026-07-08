## Data Normalization Explanation (1NF to 3NF)Database normalization was systematically performed on the unnormalized dataset (`Dataset_RiwiSupply`) to eliminate redundancy, avoid update/insertion/deletion anomalies, and improve data integrity.### 1. First Normal Form (1NF)_ **Goal:** Ensure each table cell holds atomic (indivisible) values and each record is unique._ **Actions Taken:** _ Removed multi-valued fields and nested attributes. _ Defined unique primary keys (`*_id`) for every entity. \* Standardized data types (e.g., separating date values and numeric costs into `DATE`, `INT`, and `DECIMAL(12,2)`).

### 2. Second Normal Form (2NF)

- **Goal:** Eliminate partial dependencies (ensure all non-key attributes fully depend on the entire primary key).
- **Actions Taken:**
  - Separated transactional events from entity master data.
  - Created dedicated catalog tables for independent entities: `riwi_city`, `riwi_category`, `riwi_supplier`, `riwi_warehouse`, and `riwi_product`.
  - Removed product and supplier metadata from the movement logs, referencing them via Foreign Keys instead.

### 3. Third Normal Form (3NF)

- **Goal:** Eliminate transitive dependencies (ensure non-key attributes depend **only** on the primary key and not on other non-key attributes).
- **Actions Taken:**
  - **Location Decoupling:** Cities were extracted into `riwi_city`. Previously, `supplier_name` or `warehouse_name` determined `city_name`, creating a transitive dependency (`Supplier -> City`).
  - **Order Decoupling:** Purchase details (`po_number`, `purchase_date`, `supplier_id`) were extracted into `riwi_purchase`. Inventory movements (`riwi_movement`) now reference `purchase_id` rather than redundantly storing PO information.

---

## 🛠 Database Schema DDL & DML Scripts

### 1. DDL Script (Table Creation)

```sql
CREATE DATABASE IF NOT EXISTS riwi_supply_db;
USE riwi_supply_db;

-- 1. Cities
CREATE TABLE riwi_city (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL
);

-- 2. Categories
CREATE TABLE riwi_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

-- 3. Suppliers
CREATE TABLE riwi_supplier (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES riwi_city(city_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 4. Warehouses
CREATE TABLE riwi_warehouse (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(150) NOT NULL,
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES riwi_city(city_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 5. Products
CREATE TABLE riwi_product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES riwi_category(category_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 6. Purchases
CREATE TABLE riwi_purchase (
    purchase_id INT AUTO_INCREMENT PRIMARY KEY,
    po_number VARCHAR(50) NOT NULL UNIQUE,
    supplier_id INT,
    purchase_date DATE NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES riwi_supplier(supplier_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 7. Inventory Movements
CREATE TABLE riwi_movement (
    movement_id INT AUTO_INCREMENT PRIMARY KEY,
    purchase_id INT,
    product_id INT,
    warehouse_id INT,
    movement_date DATE NOT NULL,
    movement_type ENUM('IN', 'OUT') NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12, 2) NOT NULL,
    FOREIGN KEY (purchase_id) REFERENCES riwi_purchase(purchase_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES riwi_product(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (warehouse_id) REFERENCES riwi_warehouse(warehouse_id) ON DELETE CASCADE ON UPDATE CASCADE
);
```
