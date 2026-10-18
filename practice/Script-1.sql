select
	name,
	cast(created_at as date) as created_date,
	current_date as today,
	current_date - cast(created_at as date) as days_since_registration
from users
order by days_since_registration asc


select name, created_at as registration_date
from users
where created_at >= current_date - interval '1000 days'

select name,
	EXTRACT(year from created_at) as year_reg,
	EXTRACT(month from created_at) as month_reg
from users

select
	date_trunc('month', created_at)::date as month_start,
	COUNT(*) AS users_count
from users
group BY date_trunc('month', created_at);


select 
	name,
	to_char(created_at, 'DD/YYYY'),
	to_char(created_at, 'DD-MM-YYYY')
from users


select
	name,
	created_at::date as created_date,
	(current_date - created_at::date) as days_since_registration,
	case
		WHEN is_active = true
     AND current_date - created_at::date <= 30 then 'hot'
		else 'regular'
	end as status
from users
where is_active = true
  AND current_date - created_at::date <= 30
	
  
select 
	name,
	DATE '2024-03-15' - created_at::date as days_since_registration,
	case 
		when DATE '2024-03-15' - created_at::date between 0 and 7 then 'new'
		when DATE '2024-03-15' - created_at::date between 8 and 30 then 'middle'
		when DATE '2024-03-15' - created_at::date > 30 then 'old'
	end as tenure_group,
	is_active
from users
order by
	case
        WHEN DATE '2024-03-15' - created_at::date BETWEEN 0 AND 7 THEN 1
        WHEN DATE '2024-03-15' - created_at::date BETWEEN 8 AND 30 THEN 2
        WHEN DATE '2024-03-15' - created_at::date > 30 THEN 3
	end,
	days_since_registration
	
	