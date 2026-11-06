-- Структура базы после второй лабораторной. Запускать в пустой схеме.
BEGIN;

CREATE TABLE categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    article VARCHAR(50) NOT NULL UNIQUE,
    category_id INTEGER NOT NULL,

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON DELETE RESTRICT
);

CREATE TABLE warehouses (
    warehouse_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,

    CHECK (length(trim(address)) > 0)
);

CREATE TABLE storage_locations (
    location_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    warehouse_id INTEGER NOT NULL,
    code VARCHAR(30) NOT NULL,

    FOREIGN KEY (warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE RESTRICT,

    UNIQUE (warehouse_id, code),
    CHECK (length(trim(code)) > 0)
);

-- Каждый экземпляр товара имеет свой серийный номер.
CREATE TABLE stock (
    product_id INTEGER NOT NULL,
    location_id INTEGER NOT NULL,
    serial_number INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (location_id)
        REFERENCES storage_locations(location_id)
        ON DELETE RESTRICT
);

-- У одного экземпляра может быть несколько проблем.
CREATE TABLE stock_problems (
    problem_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    serial_number INTEGER NOT NULL,
    problem_text TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'in_progress', 'resolved')),
    resolved_at TIMESTAMP,

    FOREIGN KEY (serial_number)
        REFERENCES stock(serial_number)
        ON DELETE RESTRICT,

    CHECK (length(trim(problem_text)) > 0),
    CONSTRAINT chk_problem_resolution CHECK (
        (status = 'resolved' AND resolved_at IS NOT NULL AND resolved_at >= created_at)
        OR
        (status IN ('open', 'in_progress') AND resolved_at IS NULL)
    )
);

COMMIT;
