-- 1. Повторяющееся название категории: нарушение UNIQUE
INSERT INTO categories (name)
VALUES ('Инструменты');

-- 2. Отсутствующее название товара: нарушение NOT NULL
INSERT INTO products (name, article, category_id)
VALUES (NULL, 'TEST-001', 1);

-- 3. Несуществующая категория: нарушение FOREIGN KEY
INSERT INTO products (name, article, category_id)
VALUES ('Тестовый товар', 'TEST-002', -1);

-- 4. Пустой адрес склада: нарушение CHECK
INSERT INTO warehouses (name, address)
VALUES ('Тестовый склад', '   ');

-- 5. Пустой код места хранения: нарушение CHECK
INSERT INTO storage_locations (warehouse_id, code)
VALUES (1, '');

-- 6. Отрицательное количество: нарушение CHECK
UPDATE stock
SET quantity = -5
WHERE product_id = 1 AND location_id = 1;

-- 7. Повтор кода места в одном складе: нарушение составного UNIQUE
INSERT INTO storage_locations (warehouse_id, code)
VALUES (1, 'A-01');

-- 8. Повтор товара в том же месте: нарушение составного PRIMARY KEY
INSERT INTO stock (product_id, location_id, quantity)
VALUES (1, 1, 20);

