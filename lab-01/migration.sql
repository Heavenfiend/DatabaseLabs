-- Добавление таблицы проблем, если её ещё нет.
-- В stock уже должен быть первичный ключ serial_number.
BEGIN;

CREATE TABLE stock_problems (
    problem_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    serial_number INTEGER NOT NULL,
    problem_text TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (serial_number)
        REFERENCES stock(serial_number)
        ON DELETE RESTRICT,

    CHECK (length(trim(problem_text)) > 0)
);

COMMIT;
