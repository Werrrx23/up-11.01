-- Создание пользовательской схемы и таблиц в 3НФ
CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

-- 1. Клиенты
CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Устройства клиентов (связь 1:N с clients)
CREATE TABLE devices (
    device_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    device_type VARCHAR(50) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) NOT NULL UNIQUE,
    CONSTRAINT chk_serial_not_empty CHECK (LENGTH(TRIM(serial_number)) > 0)
);

-- 3. Сотрудники сервисного центра
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 4. Каталог услуг
CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    service_name VARCHAR(200) NOT NULL UNIQUE,
    current_price NUMERIC(10, 2) NOT NULL,
    CONSTRAINT chk_service_price_non_negative CHECK (current_price >= 0)
);

-- 5. Заказы на ремонт (связи 1:N с devices и employees)
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    device_id INT NOT NULL REFERENCES devices(device_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    employee_id INT NOT NULL REFERENCES employees(employee_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    accepted_date DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_end_date DATE,
    actual_end_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'accepted',
    problem_description TEXT NOT NULL,
    
    CONSTRAINT chk_order_status CHECK (status IN ('accepted', 'in_progress', 'completed', 'cancelled')),
    CONSTRAINT chk_planned_date CHECK (planned_end_date IS NULL OR planned_end_date >= accepted_date),
    CONSTRAINT chk_actual_date_and_status CHECK (
        (status = 'completed' AND actual_end_date IS NOT NULL AND actual_end_date >= accepted_date)
        OR 
        (status <> 'completed' AND actual_end_date IS NULL)
    )
);

-- 6. Позиции заказа (связь M:N между orders и services)
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    service_id INT NOT NULL REFERENCES services(service_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    quantity INT NOT NULL DEFAULT 1,
    unit_price NUMERIC(10, 2) NOT NULL,
    
    CONSTRAINT uq_order_service UNIQUE (order_id, service_id),
    CONSTRAINT chk_item_quantity_positive CHECK (quantity > 0),
    CONSTRAINT chk_item_price_non_negative CHECK (unit_price >= 0)
);
