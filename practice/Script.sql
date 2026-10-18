select o.id, sum(oi.quantity * oi.price_at_purchase) as order_revenue
from orders o
join order_items oi
on o.id = oi.order_id
where o.status = 'paid'
group by  o.id
order by order_revenue desc;


select country, count(*) as active_users_count
from users
where is_active = true
group by country
having count(*) >= 2 
order by active_users_count desc;

select p.name, sum(o.quantity) as total_quantity_sold
from products p
join order_items o
on p.id = o.product_id
group by p.id, p.name
order by total_quantity_sold desc
limit 3;

select order_id, sum(quantity * price_at_purchase) as order_revenue
from order_items
group by order_id
having sum(quantity * price_at_purchase) < 100
order by order_revenue asc;
