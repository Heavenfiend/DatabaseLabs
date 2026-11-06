# Исходные заметки из schema.sql

Старые рабочие запросы. Некоторые команды относятся к прежней структуре и содержат ошибки. Не запускать целиком; актуальная структура находится в schema.sql.

```sql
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

CREATE TABLE stock (
    product_id INTEGER NOT NULL,
    location_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity >= 0),

    PRIMARY KEY (product_id, location_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (location_id)
        REFERENCES storage_locations(location_id)
        ON DELETE RESTRICT
);


alter table stock
drop constraint stock_pkey;

alter table stock
drop column quantity;

alter table stock
add column serial_number integer
generated always as identity primary key

create table stock_problems (
    problem_id integer generated always as identity primary key,
    instance_id integer not null,
    problem_text text not null,
    created_at timestamp not null default(current_timestamp),

    foreign key (instance_id)
        references stock(instance_id)
        on delete restrict
 )



















-- добавить столбец
alter table products
add column weight numeric(10, 2)
-- удалить
alter table products
drop column weight
-- изменить тип
alter table products
alter column weight type integer
-- Добавить проверку с заданным именем.
alter table products
add constraint chk_prdkst_weight
check (weight >= 0)
-- Сделать поле обязательным.
alter table products
alter column weight set not null
-- убираем ограничение
alter table products
alter column weight drop not null
-- переименовать
alter table products
rename column weight to product_weight
-- добавить уникальность
alter table products
add conconstraint uq_warehouses_name
unique (name)
-- убрать ограничение по имени
alter table products
drop cconstraint uq_warehouses_name
--
alter table products
add column min_quality integer not null default 0
check (min_quality >= 0)
-- меняем данные в столбце
UPDATE stock
SET quantity = 15
WHERE product_id = 1 AND location_id = 1;
-- первичный ключ
ALTER TABLE warehouse_lab.stock
ADD COLUMN instance_id INTEGER
GENERATED ALWAYS AS IDENTITY PRIMARY KEY;

-- Комментарий к экземпляру.
ALTER TABLE warehouse_lab.stock
ADD COLUMN comment TEXT;
UPDATE products
SET supplier_id = 1
WHERE product_id = 1;
-- Удалить конкретную запись остатков
DELETE FROM stock
WHERE product_id = 1 AND location_id = 1;
-- добавить строку
insert into categories (name)
values ('Электроника')
-- удалить строку
delete from products
where category_id = 3
```
