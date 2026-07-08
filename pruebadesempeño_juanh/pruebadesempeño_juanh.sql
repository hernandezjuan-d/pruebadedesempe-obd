create database juan_hernandez_viana;
use juan_hernandez_viana;

-- 1. Tabla Ciudades (Independiente)
CREATE TABLE riwi_city (
    city_id INT AUTO_INCREMENT ,
    city_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (city_id)
);

-- 2. Tabla Categorías (Independiente)
CREATE TABLE riwi_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);  

-- 3. Tabla Proveedores (Depende de Ciudad)
CREATE TABLE riwi_supplier (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES riwi_city(city_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 4. Tabla Bodegas / Almacenes (Depende de Ciudad)
CREATE TABLE riwi_warehouse (
	warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
	warehouse_name VARCHAR(150) NOT NULL,
	city_id INT,
	FOREIGN KEY (city_id) REFERENCES riwi_city(city_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 5. Tabla Productos (Depende de Categoría)
CREATE TABLE riwi_product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES riwi_category(category_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 6. Tabla Órdenes de Compra (Depende de Proveedor)
CREATE TABLE riwi_purchase (
	purchase_id INT AUTO_INCREMENT PRIMARY KEY,
	po_number VARCHAR(50) NOT NULL UNIQUE,
	supplier_id INT,
	purchase_date DATE NOT NULL,
	FOREIGN KEY (supplier_id) REFERENCES riwi_supplier(supplier_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 7. Tabla Movimientos de Inventario (Depende de Compra, Producto y Bodega)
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

-- Inserts para Ciudades
INSERT INTO riwi_city (city_id, city_name) VALUES
(1, 'Barranquilla'),
(2, 'Cartagena'),
(3, 'Santa Marta');

-- Inserts para Categorías
INSERT INTO riwi_category (category_id, category_name) VALUES
(1, 'Consumibles'),
(2, 'EPP'),
(3, 'Herramientas');

-- Inserts para Proveedores
INSERT INTO riwi_supplier (supplier_id, supplier_name, city_id) VALUES
(1, 'Aceros del Norte S.A.S', 2),
(2, 'Industriales S.A.S', 1),
(3, 'Suministros Global S.A.S', 3);

-- Inserts para Bodegas
INSERT INTO riwi_warehouse (warehouse_id, warehouse_name, city_id) VALUES
(1, 'Bodega Central', 1),
(2, 'Bodega Costa', 3),
(3, 'Centro Logístico Norte', 2);

-- Inserts para Productos
INSERT INTO riwi_product (product_id, product_name, category_id) VALUES
(1, 'Casco Industrial', 2),
(2, 'Disco de Corte 4.5', 3),
(3, 'Electrodo E6013', 1),
(4, 'Guante Nitrilo', 2);

-- Inserts para Órdenes de Compra
INSERT INTO riwi_purchase (purchase_id, po_number, supplier_id, purchase_date) VALUES
(1, 'PO-1009', 3, '2026-02-02'),
(2, 'PO-1022', 2, '2026-01-01'),
(3, 'PO-1023', 1, '2026-03-19'),
(4, 'PO-1029', 2, '2026-01-25');

-- Inserts para Movimientos de Inventario
INSERT INTO riwi_movement (movement_id, purchase_id, product_id, warehouse_id, movement_date, movement_type, quantity, unit_price) VALUES
(1, 4, 2, 2, '2026-04-01', 'OUT', 148, 115388.00),
(2, 2, 3, 2, '2026-02-14', 'IN', 27, 35506.00),
(3, 2, 4, 2, '2026-01-01', 'IN', 70, 14290.00),
(4, 3, 4, 3, '2026-02-16', 'IN', 160, 117524.00);

-- Agregar un nuevo producto a la categoría 3 (Herramientas)
INSERT INTO riwi_product (product_name, category_id) 
VALUES ('Taladro Percutor 1/2', 3);
-- Leer todos los productos con el nombre de su categoría
SELECT p.product_id, p.product_name, c.category_name 
FROM riwi_product p
INNER JOIN riwi_category c ON p.category_id = c.category_id;

-- Leer el historial completo de movimientos de inventario detallado
SELECT m.movement_id, pur.po_number, prod.product_name, w.warehouse_name, m.movement_date, m.movement_type, m.quantity, m.unit_price
FROM riwi_movement m
LEFT JOIN riwi_purchase pur ON m.purchase_id = pur.purchase_id
INNER JOIN riwi_product prod ON m.product_id = prod.product_id
INNER JOIN riwi_warehouse w ON m.warehouse_id = w.warehouse_id;
-- Actualizar el nombre de un producto específico
UPDATE riwi_product 
SET product_name = 'Casco Industrial con Visor Evo' 
WHERE product_id = 1;
-- Eliminar un producto por su ID (Cuidado: si tiene movimientos asociados, el ON DELETE CASCADE los borrará también en esta estructura)
DELETE FROM riwi_product 
WHERE product_id = 4;