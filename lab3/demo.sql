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

-- Выполняй демонстрацию целиком. В конце откатываем изменения и снимок отчёта.
begin;

-- Берём одну открытую проблему из данных ЛР № 2.
create temporary table lab3_demo_problem on commit drop as
select problem_id, date_trunc('month', created_at)::date as month
from stock_problems
where status = 'open'
order by problem_id
limit 1;

do $$
begin
    if not exists (select 1 from lab3_demo_problem) then
        raise exception 'Для демонстрации нужна хотя бы одна открытая проблема';
    end if;
end;
$$;

-- 2.1. Журнал показывает состояние перед обновлением.
select 'до обновления' as stage, d.problem_id, d.status
from v_stock_problem_details as d
join lab3_demo_problem as x using (problem_id);

-- Меняем исходную таблицу. Обычное представление сразу покажет новый статус.
update stock_problems
set status = 'in_progress'
where problem_id = (select problem_id from lab3_demo_problem);

select 'после обновления таблицы' as stage, d.problem_id, d.status
from v_stock_problem_details as d
join lab3_demo_problem as x using (problem_id);

-- 2.3. Уточняем описание через представление и проверяем исходную таблицу.
update v_active_stock_problems
set problem_text = problem_text || ' (проверено)'
where problem_id = (select problem_id from lab3_demo_problem);

select sp.problem_id, sp.problem_text
from stock_problems as sp
join lab3_demo_problem as x using (problem_id);

-- Эта запись удовлетворяла бы CHECK таблицы, но исчезла бы из списка активных.
-- Перехватываем только отказ WITH CHECK OPTION, чтобы продолжить демонстрацию.
do $$
begin
    update v_active_stock_problems
    set status = 'resolved', resolved_at = created_at + interval '2 days'
    where problem_id = (select problem_id from lab3_demo_problem);
    raise exception 'Ожидался отказ WITH CHECK OPTION';
exception
    when with_check_option_violation then
        raise notice 'WITH CHECK OPTION отклонил изменение: проблема ещё в работе';
end;
$$;

-- 3–4. Сначала приводим снимок к текущим данным, затем закрываем проблему.
refresh materialized view mv_monthly_problem_stats;

update stock_problems
set status = 'resolved', resolved_at = created_at + interval '2 days'
where problem_id = (select problem_id from lab3_demo_problem);

-- В обычном отчёте на одну устранённую проблему больше, чем в снимке.
select
    'до refresh' as stage,
    v.month,
    v.resolved_count as current_resolved_count,
    mv.resolved_count as saved_resolved_count
from lab3_demo_problem as x
join v_monthly_problem_stats as v using (month)
join mv_monthly_problem_stats as mv using (month);

refresh materialized view mv_monthly_problem_stats;

-- После refresh отчёты совпадают.
select
    'после refresh' as stage,
    v.month,
    v.resolved_count as current_resolved_count,
    mv.resolved_count as saved_resolved_count
from lab3_demo_problem as x
join v_monthly_problem_stats as v using (month)
join mv_monthly_problem_stats as mv using (month);

rollback;
