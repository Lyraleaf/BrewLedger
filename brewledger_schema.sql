-- ============================================================================
-- BrewLedger Database Schema (PostgreSQL DDL)
-- Project: BrewLedger - Part 4: TO BE Data Architecture
-- Team: Team Ikigai | PUP Open University System (MSIT - October 2026)
-- Author: Molde, Bonete, Caraig, Pacionista, Benibe
-- Description: Core Relational Database System of Record (19 Tables)
-- ============================================================================

-- Enable pgvector extension if available for AI semantic vector search
CREATE EXTENSION IF NOT EXISTS vector;

-- 1. BRANCH Table
CREATE TABLE IF NOT EXISTS branch (
    branch_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. STAFF Table
CREATE TABLE IF NOT EXISTS staff (
    staff_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL REFERENCES branch(branch_id) ON DELETE RESTRICT,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(50) NOT NULL CHECK (role IN ('Cashier', 'Barista', 'BM', 'Manager', 'Admin')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. SUPPLIER Table
CREATE TABLE IF NOT EXISTS supplier (
    supplier_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    contact_email VARCHAR(100),
    phone VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE
);

-- 4. INGREDIENT Table
CREATE TABLE IF NOT EXISTS ingredient (
    ingredient_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    unit VARCHAR(30) NOT NULL, -- e.g., 'g', 'ml', 'pcs', 'shots'
    reorder_level DECIMAL(10, 2) NOT NULL DEFAULT 10.00,
    cost_per_unit DECIMAL(10, 2) DEFAULT 0.00
);

-- 5. STOCK_BATCH Table
CREATE TABLE IF NOT EXISTS stock_batch (
    batch_id SERIAL PRIMARY KEY,
    ingredient_id INT NOT NULL REFERENCES ingredient(ingredient_id) ON DELETE RESTRICT,
    branch_id INT NOT NULL REFERENCES branch(branch_id) ON DELETE RESTRICT,
    expiry_date DATE NOT NULL,
    qty_on_hand DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (qty_on_hand >= 0),
    batch_code VARCHAR(50)
);

-- 6. MENU_ITEM Table
CREATE TABLE IF NOT EXISTS menu_item (
    menu_item_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL, -- 'Espresso', 'Cold Brew', 'Non-Coffee', 'Pastry'
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    available BOOLEAN NOT NULL DEFAULT TRUE
);

-- 7. RECIPE_LINE Table (Composite PK)
CREATE TABLE IF NOT EXISTS recipe_line (
    menu_item_id INT NOT NULL REFERENCES menu_item(menu_item_id) ON DELETE CASCADE,
    ingredient_id INT NOT NULL REFERENCES ingredient(ingredient_id) ON DELETE RESTRICT,
    qty_required DECIMAL(10, 2) NOT NULL CHECK (qty_required > 0),
    PRIMARY KEY (menu_item_id, ingredient_id)
);

-- 8. TRANSFER Table
CREATE TABLE IF NOT EXISTS transfer (
    transfer_id SERIAL PRIMARY KEY,
    from_branch INT NOT NULL REFERENCES branch(branch_id) ON DELETE RESTRICT,
    to_branch INT NOT NULL REFERENCES branch(branch_id) ON DELETE RESTRICT,
    status VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'transferred', 'cancelled')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT check_different_branches CHECK (from_branch <> to_branch)
);

-- 9. STOCK_MOVEMENT Table
CREATE TABLE IF NOT EXISTS stock_movement (
    movement_id SERIAL PRIMARY KEY,
    batch_id INT NOT NULL REFERENCES stock_batch(batch_id) ON DELETE CASCADE,
    transfer_id INT REFERENCES transfer(transfer_id) ON DELETE SET NULL,
    type VARCHAR(50) NOT NULL, -- 'fast', 'slow', 'sale', 'waste', 'transfer_in', 'transfer_out', 'receipt'
    qty DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 10. SALE_ORDER Table
CREATE TABLE IF NOT EXISTS sale_order (
    order_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL REFERENCES branch(branch_id) ON DELETE RESTRICT,
    channel VARCHAR(50) NOT NULL CHECK (channel IN ('in-store', 'grab', 'foodpanda', 'online')),
    status VARCHAR(50) NOT NULL DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'cancelled')),
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 11. SALE_LINE Table
CREATE TABLE IF NOT EXISTS sale_line (
    order_id INT NOT NULL REFERENCES sale_order(order_id) ON DELETE CASCADE,
    menu_item_id INT NOT NULL REFERENCES menu_item(menu_item_id) ON DELETE RESTRICT,
    qty INT NOT NULL CHECK (qty > 0),
    unit_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, menu_item_id)
);

-- 12. PURCHASE_ORDER Table
CREATE TABLE IF NOT EXISTS purchase_order (
    po_id SERIAL PRIMARY KEY,
    supplier_id INT NOT NULL REFERENCES supplier(supplier_id) ON DELETE RESTRICT,
    approved_by INT NOT NULL REFERENCES staff(staff_id) ON DELETE RESTRICT,
    status VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'partial', 'complete', 'rejected')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 13. PO_LINE Table
CREATE TABLE IF NOT EXISTS po_line (
    po_id INT NOT NULL REFERENCES purchase_order(po_id) ON DELETE CASCADE,
    ingredient_id INT NOT NULL REFERENCES ingredient(ingredient_id) ON DELETE RESTRICT,
    qty_ordered DECIMAL(10, 2) NOT NULL CHECK (qty_ordered > 0),
    PRIMARY KEY (po_id, ingredient_id)
);

-- 14. GOODS_RECEIPT Table
CREATE TABLE IF NOT EXISTS goods_receipt (
    receipt_id SERIAL PRIMARY KEY,
    po_id INT NOT NULL REFERENCES purchase_order(po_id) ON DELETE RESTRICT,
    received_on DATE NOT NULL DEFAULT CURRENT_DATE,
    notes TEXT
);

-- 15. INVOICE Table
CREATE TABLE IF NOT EXISTS invoice (
    invoice_id SERIAL PRIMARY KEY,
    po_id INT NOT NULL REFERENCES purchase_order(po_id) ON DELETE RESTRICT,
    due_date DATE NOT NULL,
    pay_status VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK (pay_status IN ('pending', 'completed', 'overdue')),
    total_due DECIMAL(10, 2) NOT NULL DEFAULT 0.00
);

-- 16. WASTE_LOG Table
CREATE TABLE IF NOT EXISTS waste_log (
    waste_id SERIAL PRIMARY KEY,
    batch_id INT NOT NULL REFERENCES stock_batch(batch_id) ON DELETE CASCADE,
    reason VARCHAR(100) NOT NULL, -- 'wrong order', 'expired', 'spillage', 'defective'
    qty DECIMAL(10, 2) NOT NULL CHECK (qty > 0),
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 17. EQUIPMENT Table
CREATE TABLE IF NOT EXISTS equipment (
    equipment_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    branch_id INT NOT NULL REFERENCES branch(branch_id) ON DELETE RESTRICT,
    warranty_end DATE NOT NULL,
    serial_number VARCHAR(100)
);

-- 18. MAINTENANCE_TICKET Table
CREATE TABLE IF NOT EXISTS maintenance_ticket (
    ticket_id SERIAL PRIMARY KEY,
    equipment_id INT NOT NULL REFERENCES equipment(equipment_id) ON DELETE CASCADE,
    vendor VARCHAR(100) NOT NULL,
    cost DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    issue_description TEXT,
    status VARCHAR(50) DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'completed')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 19. AUDIT_LOG Table
CREATE TABLE IF NOT EXISTS audit_log (
    audit_id SERIAL PRIMARY KEY,
    staff_id INT REFERENCES staff(staff_id) ON DELETE SET NULL,
    action TEXT NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_stock_batch_ingredient ON stock_batch(ingredient_id, branch_id);
CREATE INDEX IF NOT EXISTS idx_stock_batch_expiry ON stock_batch(expiry_date);
CREATE INDEX IF NOT EXISTS idx_sale_order_branch ON sale_order(branch_id, created_at);
CREATE INDEX IF NOT EXISTS idx_recipe_menu_item ON recipe_line(menu_item_id);
CREATE INDEX IF NOT EXISTS idx_transfer_branches ON transfer(from_branch, to_branch);
