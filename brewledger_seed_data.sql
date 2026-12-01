-- ============================================================================
-- BrewLedger Seed Data (PostgreSQL DML)
-- Project: BrewLedger - Part 4: TO BE Data Architecture
-- Team: Team Ikigai | PUP Open University System (MSIT - October 2026)
-- Description: Realistic Seed Data for all 19 Tables
-- ============================================================================

-- 1. Branches
INSERT INTO branch (branch_id, name, location) VALUES
(1, 'BrewLedger Flagship Makati', 'Ayala Avenue, Makati City'),
(2, 'BrewLedger BGC High Street', 'Bonifacio Global City, Taguig'),
(3, 'BrewLedger PUP Manila Campus', 'Anonas St., Sta. Mesa, Manila'),
(4, 'BrewLedger Quezon City Hub', 'Katipunan Avenue, Quezon City')
ON CONFLICT (branch_id) DO NOTHING;

-- 2. Staff
INSERT INTO staff (staff_id, branch_id, name, role) VALUES
(101, 1, 'Jan Andrian Von Bonete', 'BM'),
(102, 1, 'Sheilla Mae Molde', 'Barista'),
(103, 1, 'Norman Caraig', 'Cashier'),
(104, 2, 'Raymond Pacionista', 'BM'),
(105, 2, 'Kenneth Benibe', 'Barista'),
(106, 3, 'Maria Santos', 'Cashier'),
(107, 4, 'Carlos Reyes', 'BM')
ON CONFLICT (staff_id) DO NOTHING;

-- 3. Suppliers
INSERT INTO supplier (supplier_id, name, contact_email, phone, is_active) VALUES
(1, 'Benguet Highland Roasters', 'orders@benguethighlands.ph', '+63 917 111 2233', TRUE),
(2, 'Batangas Barako Coffee Traders', 'contact@batangasbarako.ph', '+63 918 333 4455', TRUE),
(3, 'Laguna Farm Dairy Co.', 'supplies@lagunafarm.ph', '+63 920 555 6677', TRUE),
(4, 'Oat-Pure Beverage Philippines', 'b2b@oatpure.ph', '+63 917 888 9900', TRUE),
(5, 'Monin & Sweet Flavor Distributors', 'sales@sweetflavors.ph', '+63 922 444 1122', TRUE)
ON CONFLICT (supplier_id) DO NOTHING;

-- 4. Ingredients
INSERT INTO ingredient (ingredient_id, name, unit, reorder_level, cost_per_unit) VALUES
(1, 'Arabica Espresso Beans (Benguet)', 'g', 1000.00, 1.20),
(2, 'Liberica Barako Beans (Batangas)', 'g', 800.00, 0.90),
(3, 'Whole Fresh Dairy Milk', 'ml', 3000.00, 0.12),
(4, 'Barista Oat Milk', 'ml', 2500.00, 0.22),
(5, 'Vanilla Syrup', 'ml', 500.00, 0.45),
(6, 'Salted Caramel Sauce', 'ml', 500.00, 0.50),
(7, 'Matcha Ceremonial Powder', 'g', 400.00, 2.50),
(8, 'Butter Croissant Dough', 'pcs', 20.00, 35.00)
ON CONFLICT (ingredient_id) DO NOTHING;

-- 5. Stock Batches
INSERT INTO stock_batch (batch_id, ingredient_id, branch_id, expiry_date, qty_on_hand, batch_code) VALUES
(1, 1, 1, '2026-12-15', 3500.00, 'BATCH-ARA-MKT-01'),
(2, 2, 1, '2026-12-10', 2000.00, 'BATCH-BAR-MKT-01'),
(3, 3, 1, '2026-11-28', 8500.00, 'BATCH-MLK-MKT-01'),
(4, 4, 1, '2026-12-05', 4000.00, 'BATCH-OAT-MKT-01'),
(5, 5, 1, '2027-04-01', 1200.00, 'BATCH-VAN-MKT-01'),
(6, 6, 1, '2027-03-15', 900.00,  'BATCH-CRM-MKT-01'),
(7, 7, 1, '2027-02-28', 650.00,  'BATCH-MTC-MKT-01'),
(8, 8, 1, '2026-11-25', 45.00,   'BATCH-CRS-MKT-01'),
-- Batches for Branch 2 (BGC)
(9, 1, 2, '2026-12-20', 4200.00, 'BATCH-ARA-BGC-01'),
(10, 3, 2, '2026-11-30', 9200.00, 'BATCH-MLK-BGC-01'),
(11, 4, 2, '2026-12-08', 3100.00, 'BATCH-OAT-BGC-01')
ON CONFLICT (batch_id) DO NOTHING;

-- 6. Menu Items
INSERT INTO menu_item (menu_item_id, name, category, price, available) VALUES
(1, 'Highland Espresso Double Shot', 'Espresso', 120.00, TRUE),
(2, 'Spanish Latte (Benguet Arabica)', 'Espresso', 165.00, TRUE),
(3, 'Barista Oat Milk Cappuccino', 'Espresso', 185.00, TRUE),
(4, 'Batangas Barako Cold Brew', 'Cold Brew', 140.00, TRUE),
(5, 'Salted Caramel Oat Macchiato', 'Cold Brew', 195.00, TRUE),
(6, 'Kyoto Ceremonial Iced Matcha', 'Non-Coffee', 175.00, TRUE),
(7, 'Golden Butter Croissant', 'Pastry', 95.00, TRUE)
ON CONFLICT (menu_item_id) DO NOTHING;

-- 7. Recipe Lines (Recipe BOM - Bill of Materials)
INSERT INTO recipe_line (menu_item_id, ingredient_id, qty_required) VALUES
(1, 1, 18.00), -- Highland Espresso: 18g Arabica
(2, 1, 18.00), -- Spanish Latte: 18g Arabica
(2, 3, 200.00), -- Spanish Latte: 200ml Fresh Milk
(2, 5, 20.00), -- Spanish Latte: 20ml Vanilla Syrup
(3, 1, 18.00), -- Oat Milk Cappuccino: 18g Arabica
(3, 4, 180.00), -- Oat Milk Cappuccino: 180ml Oat Milk
(4, 2, 25.00), -- Barako Cold Brew: 25g Barako Coffee
(5, 1, 18.00), -- Caramel Oat Macchiato: 18g Arabica
(5, 4, 180.00), -- Caramel Oat Macchiato: 180ml Oat Milk
(5, 6, 25.00), -- Caramel Oat Macchiato: 25ml Salted Caramel
(6, 7, 6.00),  -- Matcha Latte: 6g Matcha Powder
(6, 3, 180.00), -- Matcha Latte: 180ml Fresh Milk
(7, 8, 1.00)   -- Croissant: 1 piece
ON CONFLICT (menu_item_id, ingredient_id) DO NOTHING;

-- 8. Transfers
INSERT INTO transfer (transfer_id, from_branch, to_branch, status) VALUES
(1, 1, 2, 'transferred'),
(2, 2, 3, 'pending')
ON CONFLICT (transfer_id) DO NOTHING;

-- 9. Stock Movements
INSERT INTO stock_movement (movement_id, batch_id, transfer_id, type, qty) VALUES
(1, 1, NULL, 'fast', 500.00),
(2, 4, 1, 'transfer_out', 1000.00),
(3, 11, 1, 'transfer_in', 1000.00),
(4, 3, NULL, 'slow', 200.00)
ON CONFLICT (movement_id) DO NOTHING;

-- 10. Sale Orders
INSERT INTO sale_order (order_id, branch_id, channel, status, total_amount) VALUES
(1001, 1, 'in-store', 'completed', 330.00),
(1002, 1, 'grab', 'completed', 380.00),
(1003, 2, 'foodpanda', 'completed', 195.00),
(1004, 1, 'in-store', 'completed', 185.00)
ON CONFLICT (order_id) DO NOTHING;

-- 11. Sale Lines
INSERT INTO sale_line (order_id, menu_item_id, qty, unit_price) VALUES
(1001, 2, 2, 165.00),
(1002, 3, 1, 185.00),
(1002, 5, 1, 195.00),
(1003, 5, 1, 195.00),
(1004, 3, 1, 185.00)
ON CONFLICT (order_id, menu_item_id) DO NOTHING;

-- 12. Purchase Orders
INSERT INTO purchase_order (po_id, supplier_id, approved_by, status) VALUES
(501, 1, 101, 'complete'),
(502, 4, 101, 'partial'),
(503, 3, 104, 'pending')
ON CONFLICT (po_id) DO NOTHING;

-- 13. PO Lines
INSERT INTO po_line (po_id, ingredient_id, qty_ordered) VALUES
(501, 1, 15000.00), -- 15 kg Arabica
(502, 4, 12000.00), -- 12 L Oat Milk
(503, 3, 25000.00)  -- 25 L Fresh Milk
ON CONFLICT (po_id, ingredient_id) DO NOTHING;

-- 14. Goods Receipts
INSERT INTO goods_receipt (receipt_id, po_id, received_on, notes) VALUES
(301, 501, '2026-11-15', 'Full shipment delivered with quality seal inspected by BM Bonete.')
ON CONFLICT (receipt_id) DO NOTHING;

-- 15. Invoices
INSERT INTO invoice (invoice_id, po_id, due_date, pay_status, total_due) VALUES
(801, 501, '2026-12-15', 'completed', 18000.00),
(802, 502, '2026-12-20', 'pending', 2640.00)
ON CONFLICT (invoice_id) DO NOTHING;

-- 16. Waste Logs
INSERT INTO waste_log (waste_id, batch_id, reason, qty) VALUES
(1, 3, 'expired', 500.00),
(2, 8, 'wrong order', 2.00)
ON CONFLICT (waste_id) DO NOTHING;

-- 17. Equipment
INSERT INTO equipment (equipment_id, name, branch_id, warranty_end, serial_number) VALUES
(1, 'La Marzocco Linea PB 2-Group Espresso Machine', 1, '2028-06-30', 'LM-PB-2024-098'),
(2, 'Mahlkönig EK43 Commercial Coffee Grinder', 1, '2027-11-15', 'MK-EK43-8821'),
(3, 'Nuova Simonelli Aurelia Wave', 2, '2027-08-20', 'NS-AW-2023-412'),
(4, 'Bunn Commercial Cold Brew Dispenser', 3, '2026-12-31', 'BN-CB-9001')
ON CONFLICT (equipment_id) DO NOTHING;

-- 18. Maintenance Tickets
INSERT INTO maintenance_ticket (ticket_id, equipment_id, vendor, cost, issue_description, status) VALUES
(201, 1, 'Caffetech Solutions Phils', 4500.00, 'Quarterly group head gasket replacement and pressure calibration.', 'completed'),
(202, 4, 'Bunn Metro Service', 1200.00, 'Tap seal replacement and flow sensor check.', 'open')
ON CONFLICT (ticket_id) DO NOTHING;

-- 19. Audit Logs
INSERT INTO audit_log (audit_id, staff_id, action) VALUES
(1, 101, 'BM Bonete approved PO-501 for Benguet Highland Roasters.'),
(2, 103, 'Cashier Caraig processed SALE-1001 via In-Store POS.'),
(3, 102, 'Barista Molde logged waste of 500ml milk due to expiration check.')
ON CONFLICT (audit_id) DO NOTHING;
