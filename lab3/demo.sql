-- 2.2. Доля устранённых проблем за месяцы, в которых были устранения.
select
    month,
    problem_count,
    resolved_count,
    avg_resolution_time,
    round(100.0 * resolved_count / problem_count, 2) as resolved_pct
from v_monthly_problem_stats
where resolved_count > 0
order by month;

-- Нужна хотя бы одна открытая проблема. Все изменения откатываются в конце.
begin;

-- 2.1. Смотрим описание первой открытой проблемы в журнале.
select problem_id, problem_text
from v_stock_problem_details
where problem_id = (select min(problem_id) from stock_problems where status = 'open');

-- Меняем описание в таблице и снова читаем журнал.
update stock_problems
set problem_text = problem_text || ' (нужен осмотр)'
where problem_id = (select min(problem_id) from stock_problems where status = 'open');

select problem_id, problem_text
from v_stock_problem_details
where problem_id = (select min(problem_id) from stock_problems where status = 'open');

-- 2.3. Меняем описание через представление и читаем исходную таблицу.
-- Запрещённое обновление запускается отдельно (см. README).
update v_active_stock_problems
set problem_text = problem_text || ' (проверено)'
where problem_id = (select min(problem_id) from stock_problems where status = 'open');

select problem_id, problem_text
from stock_problems
where problem_id = (select min(problem_id) from stock_problems where status = 'open');

-- 3–4. Сначала приводим снимок к текущим данным, затем закрываем проблему.
refresh materialized view mv_monthly_problem_stats;

update stock_problems
set status = 'resolved', resolved_at = greatest(localtimestamp, created_at)
where problem_id = (select min(problem_id) from stock_problems where status = 'open');

-- В обычном отчёте на одну устранённую проблему больше, чем в снимке.
select
    'до refresh' as stage,
    v.month,
    v.resolved_count as current_resolved_count,
    mv.resolved_count as saved_resolved_count
from v_monthly_problem_stats as v
join mv_monthly_problem_stats as mv on mv.month = v.month
order by v.month;

refresh materialized view mv_monthly_problem_stats;

-- После refresh отчёты совпадают.
select
    'после refresh' as stage,
    v.month,
    v.resolved_count as current_resolved_count,
    mv.resolved_count as saved_resolved_count
from v_monthly_problem_stats as v
join mv_monthly_problem_stats as mv on mv.month = v.month
order by v.month;

rollback;
