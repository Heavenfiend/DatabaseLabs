begin;

-- 2.1. Журнал проблем с товаром и текущим местом хранения экземпляра.
create or replace view v_stock_problem_details as
select
    sp.problem_id,
    sp.serial_number,
    p.name as product_name,
    w.name as warehouse_name,
    l.code as location_code,
    sp.problem_text,
    sp.status,
    sp.created_at,
    sp.resolved_at
from stock_problems as sp
join stock as s on s.serial_number = sp.serial_number
join products as p on p.product_id = s.product_id
join storage_locations as l on l.location_id = s.location_id
join warehouses as w on w.warehouse_id = l.warehouse_id;

-- 2.2. Развиваем месячную статистику из ЛР № 2.
-- Месяц берём по дате регистрации проблемы.
-- Дата устранения есть только у закрытых проблем. Агрегаты пропускают null.
create or replace view v_monthly_problem_stats as
select
    date_trunc('month', created_at)::date as month,
    count(*) as problem_count,
    count(resolved_at) as resolved_count,
    avg(resolved_at - created_at) as avg_resolution_time
from stock_problems
group by date_trunc('month', created_at)::date;

-- 2.3. Через это представление можно редактировать только активные проблемы.
create or replace view v_active_stock_problems as
select problem_id, serial_number, problem_text, created_at, status, resolved_at
from stock_problems
where status in ('open', 'in_progress')
with check option;

-- 3. Снимок месячного отчёта для регулярных сводок.
create materialized view if not exists mv_monthly_problem_stats as
select month, problem_count, resolved_count, avg_resolution_time
from v_monthly_problem_stats;

commit;

-- Первое чтение сохранённого отчёта.
select *
from mv_monthly_problem_stats
order by month;
