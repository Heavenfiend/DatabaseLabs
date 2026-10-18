INSERT INTO categories (name)
VALUES
    ('Инструменты'),
    ('Расходные материалы');


INSERT INTO products (name, article, category_id)
VALUES
    ('Дрель', 'DR-001', 1),
    ('Молоток', 'ML-001', 1),
    ('Саморез', 'SM-001', 2),
    ('Гвоздь', 'GV-001', 2);

INSERT INTO warehouses (name, address)
VALUES
    ('Основной склад', 'Москва, Складская улица, 10'),
    ('Резервный склад', 'Москва, Складская улица, 20');

INSERT INTO storage_locations (warehouse_id, code)
VALUES
    (1, 'A-01'),
    (1, 'A-02'),
    (2, 'A-01'),
    (2, 'B-01');

INSERT INTO stock (product_id, location_id, quantity)
VALUES
    (1, 1, 10),
    (2, 1, 25),
    (3, 2, 500),
    (4, 2, 300),
    (1, 3, 5),
    (3, 4, 200),
    (2, 4, 0);
