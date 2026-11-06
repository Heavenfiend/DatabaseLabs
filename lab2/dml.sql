BEGIN;

-- Добавляем учебный товар.
INSERT INTO products (name, article, category_id)
SELECT 'Учебный прибор', 'LAB2-DEMO', category_id
FROM categories
WHERE name = 'Инструменты';

-- Размещаем его экземпляр в первой ячейке.
INSERT INTO stock (product_id, location_id)
SELECT
    product_id,
    (
        SELECT location_id
        FROM storage_locations
        ORDER BY location_id
        LIMIT 1
    )
FROM products
WHERE article = 'LAB2-DEMO';

-- Записываем проблему экземпляра.
INSERT INTO stock_problems (serial_number, problem_text)
SELECT s.serial_number, 'Повреждена упаковка'
FROM stock AS s
JOIN products AS p
    ON s.product_id = p.product_id
WHERE p.article = 'LAB2-DEMO';

-- Проверяем добавленные записи.
SELECT
    p.name,
    s.serial_number,
    sp.problem_text,
    sp.status
FROM products AS p
JOIN stock AS s
    ON p.product_id = s.product_id
JOIN stock_problems AS sp
    ON s.serial_number = sp.serial_number
WHERE p.article = 'LAB2-DEMO';

-- Закрываем одну открытую проблему.
UPDATE stock_problems
SET status = 'resolved',
    resolved_at = created_at + INTERVAL '2 days'
WHERE problem_id = (
    SELECT MIN(problem_id)
    FROM stock_problems
    WHERE status = 'open'
);

-- Передаём в работу открытые проблемы, зарегистрированные до ноября.
UPDATE stock_problems
SET status = 'in_progress'
WHERE status = 'open'
  AND created_at < TIMESTAMP '2026-11-01 00:00:00';

-- Проверяем состояния проблем.
SELECT status, COUNT(*) AS problem_count
FROM stock_problems
GROUP BY status
ORDER BY status;

-- Удаляем проблему учебного экземпляра.
DELETE FROM stock_problems
WHERE serial_number IN (
    SELECT s.serial_number
    FROM stock AS s
    JOIN products AS p
        ON s.product_id = p.product_id
    WHERE p.article = 'LAB2-DEMO'
);

-- Отменяем все изменения.
ROLLBACK;

-- Проверяем, что состояния вернулись к исходным.
SELECT status, COUNT(*) AS problem_count
FROM stock_problems
GROUP BY status
ORDER BY status;

-- Учебного товара после отката быть не должно.
SELECT *
FROM products
WHERE article = 'LAB2-DEMO';
