-- 1.1. Какие экземпляры одного товара чаще всего требуют внимания?
with instance_counts as (
    select s.serial_number, s.product_id, count(sp.problem_id) as problem_count
    from stock as s
    left join stock_problems as sp on sp.serial_number = s.serial_number
    group by s.serial_number, s.product_id
)
select
    ic.serial_number,
    p.name as product_name,
    ic.problem_count,
    dense_rank() over (
        partition by ic.product_id
        order by ic.problem_count desc
    ) as problem_rank
from instance_counts as ic
join products as p on p.product_id = ic.product_id
order by ic.product_id, problem_rank, ic.serial_number;

-- 1.2. Через сколько времени у экземпляра появилась следующая проблема?
select
    serial_number,
    problem_id,
    problem_text,
    created_at,
    status,
    row_number() over (
        partition by serial_number order by created_at, problem_id
    ) as problem_number,
    lag(created_at) over (
        partition by serial_number order by created_at, problem_id
    ) as previous_created_at,
    created_at - lag(created_at) over (
        partition by serial_number order by created_at, problem_id
    ) as time_since_previous
from stock_problems
order by serial_number, created_at, problem_id;

-- 1.3. Какую долю времени решения по виду товара заняла каждая проблема?
with resolution_times as (
    select
        sp.problem_id,
        sp.serial_number,
        s.product_id,
        sp.problem_text,
        extract(epoch from (sp.resolved_at - sp.created_at)) / 3600 as resolution_hours
    from stock_problems as sp
    join stock as s on s.serial_number = sp.serial_number
    where sp.status = 'resolved'
), totals as (
    select
        resolution_times.*,
        sum(resolution_hours) over (partition by product_id) as product_total_hours
    from resolution_times
)
select
    t.problem_id,
    t.serial_number,
    p.name as product_name,
    t.problem_text,
    round(t.resolution_hours, 2) as resolution_hours,
    round(t.product_total_hours, 2) as product_total_hours,
    round(100 * t.resolution_hours / nullif(t.product_total_hours, 0), 2) as share_pct
from totals as t
join products as p on p.product_id = t.product_id
order by t.product_id, t.resolution_hours desc, t.problem_id;
