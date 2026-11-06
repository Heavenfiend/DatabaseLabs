-- 1. Количество проблем в каждом состоянии.
SELECT status, COUNT(*) AS problem_count
FROM stock_problems
GROUP BY status
ORDER BY status;

-- 2. Проблемы экземпляров с названиями товаров.
SELECT
    sp.problem_id,
    sp.serial_number,
    p.name AS product_name,
    sp.problem_text,
    sp.status
FROM stock_problems AS sp
JOIN stock AS s
    ON sp.serial_number = s.serial_number
JOIN products AS p
    ON s.product_id = p.product_id
ORDER BY sp.problem_id;

-- 3. Экземпляры без зарегистрированных проблем.
SELECT
    s.serial_number,
    p.name AS product_name,
    p.article
FROM stock AS s
JOIN products AS p
    ON s.product_id = p.product_id
LEFT JOIN stock_problems AS sp
    ON s.serial_number = sp.serial_number
WHERE sp.problem_id IS NULL
ORDER BY s.serial_number;

-- 4. Открытые проблемы инструментов на основном складе.
SELECT
    sp.problem_id,
    p.name AS product_name,
    s.serial_number,
    sp.problem_text,
    l.code AS location_code,
    w.name AS warehouse_name
FROM stock_problems AS sp
JOIN stock AS s
    ON sp.serial_number = s.serial_number
JOIN products AS p
    ON s.product_id = p.product_id
JOIN categories AS c
    ON p.category_id = c.category_id
JOIN storage_locations AS l
    ON s.location_id = l.location_id
JOIN warehouses AS w
    ON l.warehouse_id = w.warehouse_id
WHERE sp.status = 'open'
    AND c.name = 'Инструменты'
    AND w.name = 'Основной склад'
ORDER BY sp.problem_id;

-- 5. Средний и максимальный срок устранения по складам.
SELECT
    w.name AS warehouse_name,
    COUNT(*) AS resolved_count,
    AVG(sp.resolved_at - sp.created_at) AS avg_resolution_time,
    MAX(sp.resolved_at - sp.created_at) AS max_resolution_time
FROM stock_problems AS sp
JOIN stock AS s
    ON sp.serial_number = s.serial_number
JOIN storage_locations AS l
    ON s.location_id = l.location_id
JOIN warehouses AS w
    ON l.warehouse_id = w.warehouse_id
WHERE sp.status = 'resolved'
GROUP BY w.warehouse_id
HAVING COUNT(*) >= 3
ORDER BY avg_resolution_time DESC;

-- 6. Сравнение количества зарегистрированных проблем по месяцам.
SELECT
    DATE_TRUNC('month', created_at)::date AS month,
    COUNT(*) AS problem_count
FROM stock_problems
GROUP BY DATE_TRUNC('month', created_at)::date
ORDER BY month;

-- 7. Срок устранения выше среднего за тот же месяц регистрации.
SELECT problem_id, resolved_at - created_at AS duration
FROM stock_problems AS sp
WHERE status = 'resolved'
  AND resolved_at - created_at > (
      SELECT AVG(resolved_at - created_at)
      FROM stock_problems
      WHERE status = 'resolved'
        AND DATE_TRUNC('month', created_at)
            = DATE_TRUNC('month', sp.created_at)
  );

-- 8. Экземпляры, у которых есть открытые проблемы.
SELECT s.serial_number, s.product_id
FROM stock AS s
WHERE EXISTS (
    SELECT 1
    FROM stock_problems AS sp
    WHERE sp.serial_number = s.serial_number
      AND sp.status = 'open'
);

-- 9. Экземпляры без зарегистрированных проблем.
SELECT s.serial_number, s.product_id
FROM stock AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM stock_problems AS sp
    WHERE sp.serial_number = s.serial_number
);

-- 10. Количество проблем каждого экземпляра.
SELECT
    s.serial_number,
    s.product_id,
    (
        SELECT COUNT(*)
        FROM stock_problems AS sp
        WHERE sp.serial_number = s.serial_number
    ) AS problem_count
FROM stock AS s
ORDER BY problem_count DESC, s.serial_number;

-- 11. Виды товаров по количеству неустранённых проблем.
-- Сначала считаем проблемы по товарам, затем добавляем названия.
WITH problem_stats AS (
    SELECT s.product_id, COUNT(*) AS problem_count
    FROM stock_problems AS sp
    JOIN stock AS s
        ON sp.serial_number = s.serial_number
    WHERE sp.status <> 'resolved'
    GROUP BY s.product_id
)
SELECT p.name, ps.problem_count
FROM problem_stats AS ps
JOIN products AS p
    ON ps.product_id = p.product_id
ORDER BY ps.problem_count DESC, p.product_id;
