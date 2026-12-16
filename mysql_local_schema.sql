-- mysql_local_schema.sql
-- Local MySQL database schema for CoffeeFlow (Coffee Order Management)
-- Optimized for fast transactions via WebSocket/Polling and inventory calculations.

CREATE DATABASE IF NOT EXISTS coffeeflow_local;
USE coffeeflow_local;

-- 1. Users / Roles (Customer, Waiter, Cook, Purchasing)
CREATE TABLE IF NOT EXISTS users ( -- usuarios
    id INT AUTO_INCREMENT PRIMARY KEY, -- id
    name VARCHAR(100) NOT NULL, -- nombre
    role ENUM('customer', 'waiter', 'cook', 'purchasing') NOT NULL, -- rol: consumidor, camarero, cocinero, compras
    access_pin VARCHAR(6) NULL, -- pin_acceso; Allows staff to switch screens quickly
    is_active BOOLEAN DEFAULT TRUE, -- activo
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- creado_en
) ENGINE=InnoDB;

-- 2. Product Categories
CREATE TABLE IF NOT EXISTS categories ( -- categorias
    id INT AUTO_INCREMENT PRIMARY KEY, -- id
    name VARCHAR(50) NOT NULL UNIQUE, -- nombre
    icon VARCHAR(50) NULL, -- icono; Flutter icon name (e.g. 'coffee_maker')
    is_active BOOLEAN DEFAULT TRUE -- activo
) ENGINE=InnoDB;

-- 3. Products (Menu)
CREATE TABLE IF NOT EXISTS products ( -- productos
    id INT AUTO_INCREMENT PRIMARY KEY, -- id
    category_id INT, -- categoria_id
    name VARCHAR(100) NOT NULL, -- nombre
    description TEXT NULL, -- descripcion
    price DECIMAL(10,2) NOT NULL, -- precio
    is_available BOOLEAN DEFAULT TRUE, -- disponible
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 4. Supplies / Raw Materials (For the Purchasing Center)
CREATE TABLE IF NOT EXISTS supplies ( -- insumos
    id INT AUTO_INCREMENT PRIMARY KEY, -- id
    name VARCHAR(100) NOT NULL UNIQUE, -- nombre
    current_stock DECIMAL(10,2) NOT NULL DEFAULT 0.00, -- stock_actual
    unit_of_measure VARCHAR(20) NOT NULL, -- unidad_medida; 'grams', 'milliliters', 'units'
    minimum_stock DECIMAL(10,2) NOT NULL DEFAULT 5.00 -- stock_minimo
) ENGINE=InnoDB;

-- 5. Recipe / Breakdown (Product -> Supply relationship)
-- Allows the Purchasing Center to track raw material consumed per product sold.
CREATE TABLE IF NOT EXISTS recipes ( -- recetas
    product_id INT, -- producto_id
    supply_id INT, -- insumo_id
    quantity_used DECIMAL(10,2) NOT NULL, -- cantidad_usada; Exact quantity per product unit
    PRIMARY KEY (product_id, supply_id),
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (supply_id) REFERENCES supplies(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. Orders (Header)
CREATE TABLE IF NOT EXISTS orders ( -- pedidos
    id INT AUTO_INCREMENT PRIMARY KEY, -- id
    user_id INT, -- usuario_id; Waiter who took the order or customer ID (Kiosk)
    order_type ENUM('takeaway', 'dine_in') NOT NULL DEFAULT 'dine_in', -- tipo_pedido: llevar, mesa
    fulfillment_identifier VARCHAR(50) NOT NULL, -- identificador_entrega; Table number or takeaway ticket number
    status ENUM('pending', 'in_preparation', 'ready', 'delivered', 'cancelled') NOT NULL DEFAULT 'pending', -- estado: pendiente, en_preparacion, listo, entregado, cancelado
    payment_status ENUM('pending', 'paid') NOT NULL DEFAULT 'pending', -- estado_pago: pendiente, pagado
    total DECIMAL(10,2) NOT NULL DEFAULT 0.00, -- total
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- creado_en
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- actualizado_en
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 7. Order Items (Order Lines)
CREATE TABLE IF NOT EXISTS order_items ( -- pedido_detalles
    id INT AUTO_INCREMENT PRIMARY KEY, -- id
    order_id INT, -- pedido_id
    product_id INT, -- producto_id
    quantity INT NOT NULL DEFAULT 1, -- cantidad
    unit_price DECIMAL(10,2) NOT NULL, -- precio_unitario
    customization_notes VARCHAR(255) NULL, -- notas_personalizacion; E.g. "Oat milk, no sugar"
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Indexes for fast queries from the KDS (Kitchen) and Dispatch Screen
CREATE INDEX idx_orders_status ON orders(status); -- idx_pedidos_estado
CREATE INDEX idx_orders_payment_status ON orders(payment_status); -- idx_pedidos_pago
