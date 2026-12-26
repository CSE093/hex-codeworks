
-- RETAIL SALES REPORTING
create database retail_sales;
use retail_sales;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50),
    email VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    payment_method VARCHAR(50),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);
INSERT INTO customers
(customer_id, customer_name, city, email)
VALUES
(1, 'Arun', 'Chennai', 'arun@gmail.com'),
(2, 'Priya', 'Coimbatore', 'priya@gmail.com');
INSERT INTO products
(product_id, product_name, category, price)
VALUES
(101, 'Laptop', 'Electronics', 50000),
(102, 'Mobile', 'Electronics', 20000),
(103, 'Chair', 'Furniture', 3000),
(104, 'Table', 'Furniture', 5000),
(105, 'Headphones', 'Accessories', 2000);
INSERT INTO orders
(order_id, customer_id, order_date)
VALUES
(1001, 1, '2026-01-05'),
(1002, 1, '2026-01-10'),
(1003, 1, '2026-02-15'),
(1004, 1, '2026-03-12');
INSERT INTO order_items
(order_item_id, order_id, product_id, quantity, unit_price)
VALUES
(1, 1001, 101, 1, 50000),
(2, 1001, 105, 2, 2000),
(3, 1002, 102, 1, 20000),
(4, 1003, 103, 2, 3000),
(5, 1004, 104, 1, 5000);
INSERT INTO payments
(payment_id, order_id, amount, payment_date, payment_method)
VALUES
(1, 1001, 54000, '2026-01-05', 'UPI'),
(2, 1002, NULL, '2026-01-10', 'Card'),
(3, 1003, 6000, '2026-02-15', 'Cash');

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 5;

-- 2. MONTH-WISE SALES
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY sales_month
ORDER BY sales_month;

-- 3. CUSTOMERS WITH MORE THAN THREE ORDERS
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3;

-- 4. AVERAGE BASKET VALUE PER CITY
SELECT
    c.city,
    AVG(x.order_total) AS average_basket_value
FROM
(
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi
    ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id
) x
JOIN customers c
ON x.customer_id = c.customer_id
GROUP BY c.city;

-- 5. ORDERS WITHOUT PAYMENT
SELECT o.*
FROM orders o
LEFT JOIN payments p
ON o.order_id = p.order_id
WHERE p.order_id IS NULL;

-- 6. CUSTOMERS WITH NO ORDERS
SELECT c.*
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 7. PRODUCT-CATEGORY REVENUE SHARE
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) * 100 /
        (SELECT SUM(quantity * unit_price)
         FROM order_items),
        2
    ) AS revenue_percentage
FROM products p
JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.category;

-- 8. DAY-WISE HIGHEST SALES
SELECT
    DATE(o.order_date) AS sales_date,
    SUM(oi.quantity * oi.unit_price) AS daily_sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY DATE(o.order_date)
ORDER BY daily_sales DESC;


-- UPPER: Converts customer name to uppercase.
-- CONCAT: Combines customer ID with text.
-- DATEDIFF: Calculates days since the order.
-- DATE_FORMAT: Formats the order date.
-- ROUND: Rounds amount to 2 decimal places.

SELECT
    UPPER(c.customer_name) AS customer_name,

    CONCAT('Customer ID: ', c.customer_id)
    AS customer_details,

    DATEDIFF(CURDATE(), o.order_date)
    AS days_since_order,

    DATE_FORMAT(o.order_date, '%d-%m-%Y')
    AS formatted_date,

    ROUND(
        SUM(oi.quantity * oi.unit_price), 2
    ) AS total_amount

FROM customers c

JOIN orders o
ON c.customer_id = o.customer_id

JOIN order_items oi
ON o.order_id = oi.order_id

GROUP BY
    c.customer_id,
    c.customer_name,
    o.order_id,
    o.order_date;


-- COUNT(*) counts all rows.
-- COUNT(payment_id) counts only non-NULL values.
-- SUM(amount) calculates total amount.
-- AVG(amount) calculates average amount.
-- SUM and AVG ignore NULL values.

SELECT
    COUNT(*) AS total_rows,

    COUNT(payment_id) AS non_null_payments,

    SUM(amount) AS total_amount,

    AVG(amount) AS average_amount

FROM payments;


-- WHERE filters rows before grouping.
-- GROUP BY groups records customer-wise.
-- HAVING filters groups after aggregation.
-- Displays customers having more than 3 orders.

SELECT
    customer_id,
    COUNT(order_id) AS total_orders

FROM orders

WHERE order_date >= '2026-01-01'

GROUP BY customer_id

HAVING COUNT(order_id) > 3;

-- INSURANCE POLICY REPORTING
create database if not exists insurance_db;

use insurance_db;

-- creating tables
create table customers (
    customer_id int primary key,
    customer_name varchar(100),
    date_of_birth date
);

create table products (
    product_id int primary key,
    product_name varchar(100)
);

create table agents (
    agent_id int primary key,
    agent_name varchar(100)
);

create table policies (
    policy_id int primary key,
    customer_id int,
    product_id int,
    agent_id int,
    start_date date,
    end_date date,
    status varchar(20),
    foreign key (customer_id) references customers(customer_id),
    foreign key (product_id) references products(product_id),
    foreign key (agent_id) references agents(agent_id)
);

create table premiums (
    premium_id int primary key,
    policy_id int,
    premium_amount decimal(10,2),
    payment_date date,
    foreign key (policy_id) references policies(policy_id)
);

create table claims (
    claim_id int primary key,
    policy_id int,
    claim_amount decimal(10,2),
    claim_date date,
    foreign key (policy_id) references policies(policy_id)
);


-- inserting records

insert into customers values
(1, 'arun', '1990-05-10'),
(2, 'priya', '1985-08-15'),
(3, 'kumar', '1975-02-20'),
(4, 'divya', '2000-11-25');


insert into products values
(101, 'health insurance'),
(102, 'life insurance'),
(103, 'vehicle insurance');


insert into agents values
(201, 'ravi'),
(202, 'meena'),
(203, 'suresh'),
(204, 'anitha'),
(205, 'karthik');


insert into policies values
(1001, 1, 101, 201,
 curdate() - interval 1 year,
 curdate() + interval 10 day, 'active'),

(1002, 1, 102, 202,
 curdate() - interval 6 month,
 curdate() + interval 20 day, 'active'),

(1003, 2, 101, 201,
 curdate() - interval 2 year,
 curdate() + interval 60 day, 'active'),

(1004, 3, 103, 203,
 curdate() - interval 1 year,
 curdate() + interval 5 day, 'active'),

(1005, 4, 102, 204,
 curdate() - interval 3 month,
 curdate() + interval 90 day, 'active'),

(1006, 2, 103, 205,
 curdate() - interval 2 year,
 curdate() - interval 10 day, 'expired');


insert into premiums values
(1, 1001, 10000, curdate() - interval 2 month),
(2, 1002, 15000, curdate() - interval 1 month),
(3, 1003, 12000, curdate() - interval 3 month),
(4, 1004, 8000, curdate() - interval 2 month),
(5, 1005, 20000, curdate() - interval 1 month),
(6, 1006, 9000, curdate() - interval 5 month);


insert into claims values
(1, 1001, 7000, curdate() - interval 1 month),
(2, 1003, 9000, curdate() - interval 2 month),
(3, 1004, 2000, curdate() - interval 1 month),
(4, 1005, 15000, curdate() - interval 1 month);


-- task 1


-- query 1: policies expiring within 30 days

select
    policy_id,
    customer_id,
    end_date
from policies
where end_date between curdate()
and date_add(curdate(), interval 30 day)
and status = 'active';


-- query 2: total premium for each product

select
    pr.product_name,
    sum(pm.premium_amount) as total_premium
from products pr
inner join policies p
    on pr.product_id = p.product_id
inner join premiums pm
    on p.policy_id = pm.policy_id
group by pr.product_id, pr.product_name
order by total_premium desc;


-- query 3: customers with more than one active policy

select
    c.customer_name,
    count(p.policy_id) as active_policy_count
from customers c
inner join policies p
    on c.customer_id = p.customer_id
where p.status = 'active'
group by c.customer_id, c.customer_name
having count(p.policy_id) > 1;


-- query 4: claim ratio for each product

select
    pr.product_name,
    sum(coalesce(cl.claim_amount, 0)) as total_claims,
    sum(pm.premium_amount) as total_premium,
    round(
        sum(coalesce(cl.claim_amount, 0))
        / nullif(sum(pm.premium_amount), 0) * 100,
        2
    ) as claim_ratio_percentage
from products pr
inner join policies p
    on pr.product_id = p.product_id
inner join premiums pm
    on p.policy_id = pm.policy_id
left join claims cl
    on p.policy_id = cl.policy_id
group by pr.product_id, pr.product_name;


-- query 5: policies without claims

select
    p.policy_id,
    p.customer_id,
    p.status
from policies p
left join claims cl
    on p.policy_id = cl.policy_id
where cl.claim_id is null;


-- query 6: average premium by customer age group

select
    case
        when timestampdiff(year, c.date_of_birth, curdate()) < 30
            then '20-29'
        when timestampdiff(year, c.date_of_birth, curdate()) < 40
            then '30-39'
        when timestampdiff(year, c.date_of_birth, curdate()) < 50
            then '40-49'
        else '50+'
    end as age_band,
    round(avg(pm.premium_amount), 2) as average_premium
from customers c
inner join policies p
    on c.customer_id = p.customer_id
inner join premiums pm
    on p.policy_id = pm.policy_id
group by age_band
order by age_band;


-- query 7: monthly new policies

select
    date_format(start_date, '%y-%m') as policy_month,
    count(*) as new_policy_count
from policies
group by date_format(start_date, '%y-%m')
order by policy_month;


-- query 8: top five agents by premium

select
    a.agent_name,
    sum(pm.premium_amount) as total_premium
from agents a
inner join policies p
    on a.agent_id = p.agent_id
inner join premiums pm
    on p.policy_id = pm.policy_id
group by a.agent_id, a.agent_name
order by total_premium desc
limit 5;


-- task 2: date and string functions

select
    concat(
        'pol-****',
        substring(cast(policy_id as char), 3, 2)
    ) as masked_policy_number,

    date_format(start_date, '%d-%m-%y')
        as policy_start_date,

    date_format(
        date_add(start_date, interval 1 year),
        '%d-%m-%y'
    ) as one_year_from_start,

    datediff(end_date, curdate())
        as days_until_expiry,

    case
        when end_date < curdate()
            then 'expired'
        when end_date <= date_add(curdate(), interval 30 day)
            then 'expiring soon'
        else 'active'
    end as expiry_message

from policies;


-- task 3: products with claim ratio above 60%

select
    pr.product_name,
    sum(coalesce(cl.claim_amount, 0)) as total_claims,
    sum(pm.premium_amount) as total_premium,
    round(
        sum(coalesce(cl.claim_amount, 0))
        / nullif(sum(pm.premium_amount), 0) * 100,
        2
    ) as claim_ratio_percentage
from products pr
inner join policies p
    on pr.product_id = p.product_id
inner join premiums pm
    on p.policy_id = pm.policy_id
left join claims cl
    on p.policy_id = cl.policy_id
group by pr.product_id, pr.product_name
having
    sum(coalesce(cl.claim_amount, 0))
    / nullif(sum(pm.premium_amount), 0) * 100 > 60;


-- task 4: inner join

select
    c.customer_name,
    p.policy_id,
    p.status
from customers c
inner join policies p
    on c.customer_id = p.customer_id;


-- task 4: left join

select
    p.policy_id,
    cl.claim_id,
    cl.claim_amount
from policies p
left join claims cl
    on p.policy_id = cl.policy_id;


-- task 4: cross join

select
    pr.product_name,
    a.agent_name
from products pr
cross join agents a;

-- TELECOM USAGE AND BILLING
create database telecom_billing;

use telecom_billing;

-- create plans table

create table plans (
    plan_id int primary key auto_increment,
    plan_name varchar(50),
    data_limit_mb int,
    monthly_fee decimal(10,2)
);

-- create subscribers table

create table subscribers (
    subscriber_id int primary key auto_increment,
    subscriber_name varchar(100),
    phone varchar(15),
    circle varchar(50),
    plan_id int,
    foreign key (plan_id) references plans(plan_id)
);

-- create call_records table

create table call_records (
    call_id int primary key auto_increment,
    subscriber_id int,
    call_date date,
    call_minutes int,
    data_used_mb int,
    foreign key (subscriber_id) references subscribers(subscriber_id)
);

-- create invoices table

create table invoices (
    invoice_id int primary key auto_increment,
    subscriber_id int,
    invoice_number varchar(30),
    invoice_date date,
    due_date date,
    amount decimal(10,2),
    payment_status varchar(20),
    foreign key (subscriber_id) references subscribers(subscriber_id)
);
-- insert plan details

insert into plans (plan_name, data_limit_mb, monthly_fee)
values
('basic', 5000, 199),
('standard', 10000, 399),
('premium', 20000, 599);

-- insert subscriber details

insert into subscribers (subscriber_name, phone, circle, plan_id)
values
('arun', '9876543210', 'chennai', 1),
('kavya', '9876543211', 'coimbatore', 2),
('rahul', '9876543212', 'chennai', 3),
('priya', '9876543213', 'madurai', 1),
('mohan', '9876543214', 'coimbatore', 2),
('divya', '9876543215', 'madurai', 3);

-- insert call records

insert into call_records
(subscriber_id, call_date, call_minutes, data_used_mb)
values
(1, curdate(), 120, 2000),
(1, curdate(), 80, 1500),
(2, curdate(), 200, 6000),
(2, curdate(), 100, 5000),
(3, curdate(), 250, 8000),
(4, curdate(), 90, 3000),
(5, curdate(), 60, null);

-- insert invoice details

insert into invoices
(subscriber_id, invoice_number, invoice_date, due_date, amount, payment_status)
values
(1, '1001', curdate(), date_sub(curdate(), interval 20 day), 199, 'unpaid'),
(2, '1002', curdate(), date_sub(curdate(), interval 18 day), 399, 'unpaid'),
(3, '1003', curdate(), date_sub(curdate(), interval 5 day), 599, 'unpaid'),
(4, '1004', curdate(), date_add(curdate(), interval 10 day), 199, 'unpaid'),
(5, '1005', curdate(), date_sub(curdate(), interval 25 day), 399, 'paid'),
(6, '1006', curdate(), date_add(curdate(), interval 15 day), 599, 'unpaid');

-- 1. total call minutes per plan

select p.plan_name,
       sum(c.call_minutes) as total_call_minutes
from plans p
join subscribers s on p.plan_id = s.plan_id
join call_records c on s.subscriber_id = c.subscriber_id
group by p.plan_name;


-- 2. subscribers exceeding their data limit

select s.subscriber_id,
       s.subscriber_name,
       p.plan_name,
       p.data_limit_mb,
       sum(c.data_used_mb) as total_data_used
from subscribers s
join plans p on s.plan_id = p.plan_id
join call_records c on s.subscriber_id = c.subscriber_id
group by s.subscriber_id, s.subscriber_name,
         p.plan_name, p.data_limit_mb
having sum(c.data_used_mb) > p.data_limit_mb;


-- 3. month-wise revenue

select date_format(i.invoice_date, '%Y-%m') as bill_month,
       sum(i.amount) as total_revenue
from invoices i
group by date_format(i.invoice_date, '%Y-%m');


-- 4. invoices overdue by more than 15 days

select invoice_id,
       concat('INV-', invoice_number) as invoice_number,
       subscriber_id,
       datediff(curdate(), due_date) as overdue_days
from invoices
where payment_status = 'unpaid'
and datediff(curdate(), due_date) > 15;


-- 5. subscribers with no usage

select s.subscriber_id,
       s.subscriber_name
from subscribers s
left join call_records c
on s.subscriber_id = c.subscriber_id
where c.call_id is null;


-- 6. ARPU by circle

select s.circle,
       sum(i.amount) / count(distinct s.subscriber_id) as arpu
from subscribers s
join invoices i
on s.subscriber_id = i.subscriber_id
group by s.circle;


-- 7. plan popularity

select p.plan_name,
       count(s.subscriber_id) as total_subscribers
from plans p
left join subscribers s
on p.plan_id = s.plan_id
group by p.plan_name
order by total_subscribers desc;


-- 8. top 10 data consumers

select s.subscriber_id,
       s.subscriber_name,
       sum(c.data_used_mb) as total_data_used
from subscribers s
join call_records c
on s.subscriber_id = c.subscriber_id
group by s.subscriber_id, s.subscriber_name
order by total_data_used desc
limit 10;


-- 9. demonstrate NULL effect on SUM and AVG

select s.subscriber_name,
       sum(c.data_used_mb) as total_usage,
       avg(c.data_used_mb) as average_usage
from subscribers s
left join call_records c
on s.subscriber_id = c.subscriber_id
group by s.subscriber_id, s.subscriber_name;


-- 10. fix NULL using IFNULL

select s.subscriber_name,
       ifnull(sum(c.data_used_mb), 0) as total_usage,
       ifnull(avg(c.data_used_mb), 0) as average_usage
from subscribers s
left join call_records c
on s.subscriber_id = c.subscriber_id
group by s.subscriber_id, s.subscriber_name;


-- 11. revenue per plan and circle using JOIN and GROUP BY

select p.plan_name,
       s.circle,
       sum(i.amount) as total_revenue
from plans p
join subscribers s
on p.plan_id = s.plan_id
join invoices i
on s.subscriber_id = i.subscriber_id
group by p.plan_name, s.circle;

-- Logistics Shipment Analysis
create database logistics_db;

use logistics_db;

-- create hubs table

create table hubs (
    hub_id int primary key auto_increment,
    hub_name varchar(50),
    city varchar(50)
);

-- create carriers table

create table carriers (
    carrier_id int primary key auto_increment,
    carrier_name varchar(50)
);

-- create customers table

create table customers (
    customer_id int primary key auto_increment,
    customer_name varchar(100)
);

-- create employees table

create table employees (
    employee_id int primary key auto_increment,
    employee_name varchar(100),
    hub_id int,
    supervisor_id int,
    foreign key (hub_id) references hubs(hub_id),
    foreign key (supervisor_id) references employees(employee_id)
);

-- create shipments table

create table shipments (
    shipment_id int primary key auto_increment,
    customer_id int,
    hub_id int,
    carrier_id int,
    employee_id int,
    shipping_cost decimal(10,2),
    shipped_date date,
    expected_delivery date,
    actual_delivery date,
    foreign key (customer_id) references customers(customer_id),
    foreign key (hub_id) references hubs(hub_id),
    foreign key (carrier_id) references carriers(carrier_id),
    foreign key (employee_id) references employees(employee_id)
);

-- create delivery events table

create table delivery_events (
    event_id int primary key auto_increment,
    shipment_id int,
    event_date date,
    event_status varchar(50),
    foreign key (shipment_id) references shipments(shipment_id)
);


-- insert hub details

insert into hubs (hub_name, city)
values
('chennai hub', 'chennai'),
('coimbatore hub', 'coimbatore'),
('madurai hub', 'madurai'),
('salem hub', 'salem');


-- insert carrier details

insert into carriers (carrier_name)
values
('blue dart'),
('dhl'),
('fedex'),
('delhivery');


-- insert customer details

insert into customers (customer_name)
values
('arun'),
('priya'),
('kavya'),
('rahul'),
('divya');


-- insert employee details

insert into employees (employee_name, hub_id, supervisor_id)
values
('raja', 1, null),
('kumar', 1, 1),
('suresh', 2, 1),
('mani', 3, 2);


-- insert shipment details

insert into shipments
(customer_id, hub_id, carrier_id, employee_id,
 shipping_cost, shipped_date, expected_delivery, actual_delivery)
values
(1, 1, 1, 1, 500, date_sub(curdate(), interval 10 day),
 date_sub(curdate(), interval 5 day), date_sub(curdate(), interval 1 day)),

(2, 1, 2, 2, 700, date_sub(curdate(), interval 9 day),
 date_sub(curdate(), interval 4 day), date_sub(curdate(), interval 1 day)),

(3, 2, 1, 3, 600, date_sub(curdate(), interval 8 day),
 date_sub(curdate(), interval 3 day), date_sub(curdate(), interval 2 day)),

(1, 2, 3, 3, 900, date_sub(curdate(), interval 7 day),
 date_sub(curdate(), interval 3 day), date_sub(curdate(), interval 1 day)),

(4, 3, 2, 4, 800, date_sub(curdate(), interval 6 day),
 date_sub(curdate(), interval 2 day), date_sub(curdate(), interval 1 day)),

(5, 1, 3, 2, 1000, date_sub(curdate(), interval 5 day),
 date_sub(curdate(), interval 2 day), date_sub(curdate(), interval 1 day)),

(2, 3, 1, 4, 400, date_sub(curdate(), interval 4 day),
 date_sub(curdate(), interval 2 day), date_sub(curdate(), interval 1 day));


-- insert delivery events

insert into delivery_events (shipment_id, event_date, event_status)
values
(1, curdate(), 'delivered'),
(2, curdate(), 'delivered'),
(3, curdate(), 'delivered'),
(4, curdate(), 'delivered'),
(5, curdate(), 'delivered'),
(6, curdate(), 'delivered'),
(7, curdate(), 'delivered');



-- 1. display shipment details with customer, carrier and hub names

select s.shipment_id,
       c.customer_name,
       ca.carrier_name,
       h.hub_name,
       s.shipping_cost
from shipments s
inner join customers c on s.customer_id = c.customer_id
inner join carriers ca on s.carrier_id = ca.carrier_id
inner join hubs h on s.hub_id = h.hub_id;


-- 2. find shipments delayed by more than two days

select s.shipment_id,
       ca.carrier_name,
       h.hub_name,
       datediff(s.actual_delivery, s.expected_delivery) as delay_days
from shipments s
inner join carriers ca on s.carrier_id = ca.carrier_id
inner join hubs h on s.hub_id = h.hub_id
where datediff(s.actual_delivery, s.expected_delivery) > 2;


-- 3. find hubs with no outbound shipments

select h.hub_id,
       h.hub_name
from hubs h
left join shipments s on h.hub_id = s.hub_id
where s.shipment_id is null;


-- 4. display employees with their supervisors (self join)

select e.employee_name as employee,
       m.employee_name as supervisor
from employees e
left join employees m
on e.supervisor_id = m.employee_id;


-- 5. display all carriers and their shipments (right join)

select ca.carrier_name,
       s.shipment_id,
       s.shipping_cost
from shipments s
right join carriers ca
on s.carrier_id = ca.carrier_id;


-- 6. find customers who shipped to every hub (exists)

select c.customer_id,
       c.customer_name
from customers c
where not exists (
    select h.hub_id
    from hubs h
    where not exists (
        select s.shipment_id
        from shipments s
        where s.customer_id = c.customer_id
        and s.hub_id = h.hub_id
    )
);


-- 7. find customers who have shipped through at least one hub (in)

select customer_id,
       customer_name
from customers
where customer_id in (
    select customer_id
    from shipments
);


-- 8. find carriers whose average delay is above the overall average delay

select ca.carrier_id,
       ca.carrier_name,
       avg(datediff(s.actual_delivery, s.expected_delivery)) as average_delay
from carriers ca
join shipments s on ca.carrier_id = s.carrier_id
group by ca.carrier_id, ca.carrier_name
having avg(datediff(s.actual_delivery, s.expected_delivery)) >
(
    select avg(datediff(actual_delivery, expected_delivery))
    from shipments
);


-- 9. find carriers whose average delay is greater than the overall average using ANY

select ca.carrier_name,
       avg(datediff(s.actual_delivery, s.expected_delivery)) as average_delay
from carriers ca
join shipments s on ca.carrier_id = s.carrier_id
group by ca.carrier_id, ca.carrier_name
having avg(datediff(s.actual_delivery, s.expected_delivery)) >
any (
    select avg(datediff(actual_delivery, expected_delivery))
    from shipments
);


-- 10. find carriers whose average delay is greater than the overall average using ALL

select ca.carrier_name,
       avg(datediff(s.actual_delivery, s.expected_delivery)) as average_delay
from carriers ca
join shipments s on ca.carrier_id = s.carrier_id
group by ca.carrier_id, ca.carrier_name
having avg(datediff(s.actual_delivery, s.expected_delivery)) >
all (
    select avg(datediff(actual_delivery, expected_delivery))
    from shipments
);


-- 11. find the second highest shipping cost in each hub

select h.hub_name,
       (
           select max(s1.shipping_cost)
           from shipments s1
           where s1.hub_id = h.hub_id
           and s1.shipping_cost < (
               select max(s2.shipping_cost)
               from shipments s2
               where s2.hub_id = h.hub_id
           )
       ) as second_highest_cost
from hubs h;

-- Bank Loan Portfolio
create database bank_loan_db;

use bank_loan_db;

-- create branches table

create table branches (
    branch_id int primary key auto_increment,
    branch_name varchar(100),
    city varchar(50)
);

-- create customers table

create table customers (
    customer_id int primary key auto_increment,
    customer_name varchar(100),
    phone varchar(15)
);

-- create loans table

create table loans (
    loan_id int primary key auto_increment,
    customer_id int,
    branch_id int,
    loan_amount decimal(12,2),
    loan_date date,
    installments_due int,
    installments_paid int,
    foreign key (customer_id) references customers(customer_id),
    foreign key (branch_id) references branches(branch_id)
);

-- create repayments table

create table repayments (
    repayment_id int primary key auto_increment,
    loan_id int,
    repayment_date date,
    amount decimal(10,2),
    foreign key (loan_id) references loans(loan_id)
);

-- create guarantors table

create table guarantors (
    guarantor_id int primary key auto_increment,
    loan_id int,
    customer_id int,
    foreign key (loan_id) references loans(loan_id),
    foreign key (customer_id) references customers(customer_id)
);


-- insert branch details

insert into branches (branch_name, city)
values
('main branch', 'chennai'),
('city branch', 'coimbatore'),
('north branch', 'madurai'),
('west branch', 'salem');


-- insert customer details

insert into customers (customer_name, phone)
values
('arun', '9876543210'),
('priya', '9876543211'),
('kavya', '9876543212'),
('rahul', '9876543213'),
('divya', '9876543214'),
('mohan', '9876543215');


-- insert loan details

insert into loans
(customer_id, branch_id, loan_amount, loan_date,
 installments_due, installments_paid)
values
(1, 1, 500000, curdate(), 12, 5),
(2, 1, 300000, curdate(), 10, 8),
(3, 2, 700000, curdate(), 15, 10),
(1, 2, 200000, curdate(), 8, 6),
(4, 3, 900000, curdate(), 12, 5),
(5, 3, 400000, curdate(), 10, 10);


-- insert repayment details

insert into repayments (loan_id, repayment_date, amount)
values
(1, date_sub(curdate(), interval 90 day), 10000),
(1, date_sub(curdate(), interval 75 day), 10000),
(2, date_sub(curdate(), interval 20 day), 15000),
(3, date_sub(curdate(), interval 100 day), 20000),
(4, date_sub(curdate(), interval 10 day), 10000),
(5, date_sub(curdate(), interval 80 day), 25000),
(6, date_sub(curdate(), interval 15 day), 15000);


-- insert guarantor details

insert into guarantors (loan_id, customer_id)
values
(1, 2),
(2, 1),
(3, 4),
(4, 3),
(5, 6);
-- 1. find loans overdue by more than three installments

select loan_id,
       customer_id,
       loan_amount,
       installments_due,
       installments_paid,
       (installments_due - installments_paid) as overdue_installments
from loans
where (installments_due - installments_paid) > 3;


-- 2. find customers having loans in more than one branch

select c.customer_id,
       c.customer_name,
       count(distinct l.branch_id) as total_branches
from customers c
join loans l on c.customer_id = l.customer_id
group by c.customer_id, c.customer_name
having count(distinct l.branch_id) > 1;


-- 3. find guarantors who are also borrowers (self join)

select distinct c.customer_name
from guarantors g
join loans l
on g.customer_id = l.customer_id
join customers c
on g.customer_id = c.customer_id;


-- 4. find branches with no loans

select b.branch_id,
       b.branch_name
from branches b
left join loans l
on b.branch_id = l.branch_id
where l.loan_id is null;


-- 5. find branches whose total loan amount is greater than average branch loan amount (uncorrelated subquery)

select b.branch_name,
       sum(l.loan_amount) as total_loan
from branches b
join loans l
on b.branch_id = l.branch_id
group by b.branch_id, b.branch_name
having sum(l.loan_amount) > (
    select avg(branch_total)
    from (
        select sum(loan_amount) as branch_total
        from loans
        group by branch_id
    ) as branch_data
);


-- 6. find branches whose total loan amount is greater than the average of other branches (correlated subquery)

select b.branch_name,
       (
           select sum(l1.loan_amount)
           from loans l1
           where l1.branch_id = b.branch_id
       ) as total_loan
from branches b
where (
    select sum(l1.loan_amount)
    from loans l1
    where l1.branch_id = b.branch_id
) > (
    select avg(branch_total)
    from (
        select sum(l2.loan_amount) as branch_total
        from loans l2
        where l2.branch_id <> b.branch_id
        group by l2.branch_id
    ) as other_branches
);


-- 7. find customers who have a loan but no repayment in the last 60 days

select distinct c.customer_id,
       c.customer_name
from customers c
join loans l
on c.customer_id = l.customer_id
where not exists (
    select r.repayment_id
    from repayments r
    where r.loan_id = l.loan_id
    and r.repayment_date >= date_sub(curdate(), interval 60 day)
);


-- 8. find branches whose highest loan is greater than the average of all branch maximum loans

select b.branch_name,
       max(l.loan_amount) as highest_loan
from branches b
join loans l
on b.branch_id = l.branch_id
group by b.branch_id, b.branch_name
having max(l.loan_amount) > (
    select avg(max_loan)
    from (
        select max(loan_amount) as max_loan
        from loans
        group by branch_id
    ) as branch_maximums
);


-- 9. display loan details with customer and branch names

select l.loan_id,
       c.customer_name,
       b.branch_name,
       l.loan_amount
from loans l
join customers c
on l.customer_id = c.customer_id
join branches b
on l.branch_id = b.branch_id;


-- 10. display each loan and its total repayment amount

select l.loan_id,
       c.customer_name,
       l.loan_amount,
       ifnull(sum(r.amount), 0) as total_repaid
from loans l
join customers c
on l.customer_id = c.customer_id
left join repayments r
on l.loan_id = r.loan_id
group by l.loan_id, c.customer_name, l.loan_amount;

-- Retail Returns and Refunds
create database retail_returns;

use retail_returns;

-- create stores table

create table stores (
    store_id int primary key auto_increment,
    store_name varchar(50),
    region varchar(50)
);

-- create customers table

create table customers (
    customer_id int primary key auto_increment,
    customer_name varchar(100)
);

-- create products table

create table products (
    product_id int primary key auto_increment,
    product_name varchar(100),
    price decimal(10,2)
);

-- create employees table

create table employees (
    employee_id int primary key auto_increment,
    employee_name varchar(100),
    store_id int,
    manager_id int,
    foreign key (store_id) references stores(store_id),
    foreign key (manager_id) references employees(employee_id)
);

-- create orders table

create table orders (
    order_id int primary key auto_increment,
    customer_id int,
    store_id int,
    order_date date,
    foreign key (customer_id) references customers(customer_id),
    foreign key (store_id) references stores(store_id)
);

-- create order_items table

create table order_items (
    item_id int primary key auto_increment,
    order_id int,
    product_id int,
    quantity int,
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

-- create returns table

create table returns (
    return_id int primary key auto_increment,
    item_id int,
    return_qty int,
    return_date date,
    reason varchar(100),
    foreign key (item_id) references order_items(item_id)
);

-- create refunds table

create table refunds (
    refund_id int primary key auto_increment,
    return_id int,
    refund_amount decimal(10,2),
    refund_date date,
    foreign key (return_id) references returns(return_id)
);
-- insert store details

insert into stores (store_name, region)
values
('chennai store', 'south'),
('coimbatore store', 'south'),
('madurai store', 'south'),
('bangalore store', 'west'),
('mysore store', 'west');

-- insert customer details

insert into customers (customer_name)
values
('arun'),
('priya'),
('kavya'),
('rahul'),
('divya'),
('mohan');

-- insert product details

insert into products (product_name, price)
values
('laptop', 50000),
('mobile', 20000),
('headphones', 2000),
('keyboard', 1500),
('mouse', 1000);

-- insert employee details

insert into employees (employee_name, store_id, manager_id)
values
('raja', 1, null);

insert into employees (employee_name, store_id, manager_id)
values
('kumar', 1, 1),
('suresh', 2, 1),
('mani', 3, 1),
('ravi', 4, 1),
('kiran', 5, 1);

-- insert order details

insert into orders (customer_id, store_id, order_date)
values
(1, 1, curdate()),
(2, 1, curdate()),
(3, 2, curdate()),
(4, 2, curdate()),
(5, 3, curdate()),
(6, 4, curdate()),
(1, 5, curdate()),
(2, 3, curdate());

-- insert order items

insert into order_items (order_id, product_id, quantity)
values
(1, 1, 10),
(2, 2, 20),
(3, 1, 5),
(4, 3, 10),
(5, 2, 10),
(6, 3, 20),
(7, 4, 10),
(8, 5, 20);

-- insert return details

insert into returns (item_id, return_qty, return_date, reason)
values
(1, 2, curdate(), 'damaged'),
(2, 3, curdate(), 'defective'),
(3, 1, curdate(), 'wrong product'),
(4, 2, curdate(), 'damaged'),
(5, 1, curdate(), 'not satisfied'),
(6, 4, curdate(), 'defective'),
(7, 1, curdate(), 'damaged');

-- insert refund details

insert into refunds (return_id, refund_amount, refund_date)
values
(1, 100000, curdate()),
(2, 60000, curdate()),
(4, 4000, curdate()),
(5, 20000, curdate()),
(6, 8000, curdate());



-- 1. products with return rate above 10 percent

select p.product_name,
       sum(oi.quantity) as total_sold,
       ifnull(sum(r.return_qty), 0) as total_returned,
       (ifnull(sum(r.return_qty), 0) / sum(oi.quantity)) * 100 as return_rate
from products p
join order_items oi on p.product_id = oi.product_id
left join returns r on oi.item_id = r.item_id
group by p.product_id, p.product_name
having return_rate > 10;


-- 2. customers with returns but no refund

select distinct c.customer_id,
       c.customer_name
from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join returns r on oi.item_id = r.item_id
left join refunds rf on r.return_id = rf.return_id
where rf.refund_id is null;


-- 3. store with the highest refund value

select s.store_name,
       sum(rf.refund_amount) as total_refund
from stores s
join orders o on s.store_id = o.store_id
join order_items oi on o.order_id = oi.order_id
join returns r on oi.item_id = r.item_id
join refunds rf on r.return_id = rf.return_id
group by s.store_id, s.store_name
having sum(rf.refund_amount) = (
    select max(store_total)
    from (
        select sum(rf2.refund_amount) as store_total
        from orders o2
        join order_items oi2 on o2.order_id = oi2.order_id
        join returns r2 on oi2.item_id = r2.item_id
        join refunds rf2 on r2.return_id = rf2.return_id
        group by o2.store_id
    ) as store_values
);


-- 4. display employees and their managers

select e.employee_name as employee,
       m.employee_name as manager
from employees e
left join employees m
on e.manager_id = m.employee_id;


-- 5. find customers who have the highest number of returns
-- nested subquery 1

select c.customer_name,
       count(r.return_id) as total_returns
from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join returns r on oi.item_id = r.item_id
group by c.customer_id, c.customer_name
having count(r.return_id) = (
    select max(return_count)
    from (
        select count(r2.return_id) as return_count
        from orders o2
        join order_items oi2 on o2.order_id = oi2.order_id
        join returns r2 on oi2.item_id = r2.item_id
        group by o2.customer_id
    ) as customer_returns
);


-- 6. find the product with the highest returned quantity
-- nested subquery 2

select p.product_name,
       sum(r.return_qty) as total_returned
from products p
join order_items oi on p.product_id = oi.product_id
join returns r on oi.item_id = r.item_id
group by p.product_id, p.product_name
having sum(r.return_qty) = (
    select max(return_qty)
    from (
        select sum(r2.return_qty) as return_qty
        from order_items oi2
        join returns r2 on oi2.item_id = r2.item_id
        group by oi2.product_id
    ) as product_returns
);


-- 7. demonstrate NOT IN null problem

-- this query does not give the correct result
-- because manager_id contains NULL

select employee_name
from employees
where employee_id not in (
    select manager_id
    from employees
);


-- correct query using NOT EXISTS

select e.employee_name
from employees e
where not exists (
    select 1
    from employees m
    where m.manager_id = e.employee_id
);


-- 8. total refund value for each store

select s.store_name,
       s.region,
       ifnull(sum(rf.refund_amount), 0) as total_refund
from stores s
left join orders o on s.store_id = o.store_id
left join order_items oi on o.order_id = oi.order_id
left join returns r on oi.item_id = r.item_id
left join refunds rf on r.return_id = rf.return_id
group by s.store_id, s.store_name, s.region;


-- 9. compare each store refund with other stores in its region using ANY

select s.store_name,
       s.region,
       sum(rf.refund_amount) as total_refund
from stores s
join orders o on s.store_id = o.store_id
join order_items oi on o.order_id = oi.order_id
join returns r on oi.item_id = r.item_id
join refunds rf on r.return_id = rf.return_id
group by s.store_id, s.store_name, s.region
having sum(rf.refund_amount) > any (
    select sum(rf2.refund_amount)
    from stores s2
    join orders o2 on s2.store_id = o2.store_id
    join order_items oi2 on o2.order_id = oi2.order_id
    join returns r2 on oi2.item_id = r2.item_id
    join refunds rf2 on r2.return_id = rf2.return_id
    where s2.region = s.region
    and s2.store_id <> s.store_id
    group by s2.store_id
);


-- 10. compare each store refund with other stores in its region using ALL

select s.store_name,
       s.region,
       sum(rf.refund_amount) as total_refund
from stores s
join orders o on s.store_id = o.store_id
join order_items oi on o.order_id = oi.order_id
join returns r on oi.item_id = r.item_id
join refunds rf on r.return_id = rf.return_id
group by s.store_id, s.store_name, s.region
having sum(rf.refund_amount) > all (
    select sum(rf2.refund_amount)
    from stores s2
    join orders o2 on s2.store_id = o2.store_id
    join order_items oi2 on o2.order_id = oi2.order_id
    join returns r2 on oi2.item_id = r2.item_id
    join refunds rf2 on r2.return_id = rf2.return_id
    where s2.region = s.region
    and s2.store_id <> s.store_id
    group by s2.store_id
);
-- Retail Order Fulfilment

-- set 1: retail order fulfilment

-- 1. create database

create database retail_order;

use retail_order;


-- 2. create tables

-- create suppliers table

create table suppliers (
    supplier_id int primary key auto_increment,
    supplier_name varchar(100)
);

-- create customers table

create table customers (
    customer_id int primary key auto_increment,
    customer_name varchar(100)
);

-- create products table

create table products (
    product_id int primary key auto_increment,
    product_name varchar(100),
    selling_price decimal(10,2),
    cost_price decimal(10,2),
    stock_quantity int,
    reorder_level int,
    supplier_id int,
    foreign key (supplier_id) references suppliers(supplier_id)
);

-- create orders table

create table orders (
    order_id int primary key auto_increment,
    order_number varchar(30) unique,
    customer_id int,
    order_date date,
    status varchar(30),
    foreign key (customer_id) references customers(customer_id)
);

-- create order_items table

create table order_items (
    item_id int primary key auto_increment,
    order_id int,
    product_id int,
    quantity int,
    unit_price decimal(10,2),
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

-- create order_followups table

create table order_followups (
    followup_id int primary key auto_increment,
    order_id int,
    followup_date date,
    remarks varchar(200),
    unique (order_id),
    foreign key (order_id) references orders(order_id)
);


-- 3. insert sample records

-- insert supplier details

insert into suppliers (supplier_name)
values
('abc suppliers'),
('xyz traders'),
('prime distributors');

-- insert customer details

insert into customers (customer_name)
values
('arun'),
('priya'),
('kavya'),
('rahul');

-- insert product details

insert into products
(product_name, selling_price, cost_price, stock_quantity, reorder_level, supplier_id)
values
('laptop', 50000, 40000, 20, 5, 1),
('mobile', 20000, 15000, 4, 5, 2),
('keyboard', 1500, 1000, 30, 10, 1),
('mouse', 1000, 600, 3, 5, 3),
('headphones', 2000, 1200, 15, 5, 2);

-- insert sample orders

insert into orders (order_number, customer_id, order_date, status)
values
('ORD001', 1, date_sub(curdate(), interval 5 day), 'pending'),
('ORD002', 2, date_sub(curdate(), interval 4 day), 'pending'),
('ORD003', 3, curdate(), 'delivered');

-- insert order items

insert into order_items (order_id, product_id, quantity, unit_price)
values
(1, 1, 1, 50000),
(2, 2, 1, 20000),
(3, 3, 2, 1500);

-- check inserted records
-- 4. create first view
-- hide cost price and supplier columns

create view vw_order_summary as
select o.order_number,
       c.customer_name,
       p.product_name,
       oi.quantity,
       oi.unit_price,
       (oi.quantity * oi.unit_price) as total_amount,
       o.order_date,
       o.status
from orders o
join customers c on o.customer_id = c.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id;

-- check first view

select * from vw_order_summary;


-- 5. create second view
-- display products with low stock

create view vw_low_stock as
select product_id,
       product_name,
       stock_quantity,
       reorder_level
from products
where stock_quantity <= reorder_level
with check option;

-- check second view

select * from vw_low_stock;

-- demonstrate updatable view

update vw_low_stock
set stock_quantity = 2
where product_id = 2;

select * from vw_low_stock;


-- 6. create stored procedure
-- place order and update stock
-- rollback if any error occurs

delimiter $$

create procedure sp_place_order(
    in p_customer_id int,
    in p_product_id int,
    in p_quantity int,
    out p_order_number varchar(30)
)
begin
    declare v_stock int;
    declare v_price decimal(10,2);
    declare v_count int;
    declare v_order_id int;

    -- rollback if any sql error occurs

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    -- check customer id

    select count(*) into v_count
    from customers
    where customer_id = p_customer_id;

    if v_count = 0 then
        signal sqlstate '45000'
        set message_text = 'invalid customer id';
    end if;

    -- check product id

    select count(*) into v_count
    from products
    where product_id = p_product_id;

    if v_count = 0 then
        signal sqlstate '45000'
        set message_text = 'invalid product id';
    end if;

    -- get stock and price

    select stock_quantity, selling_price
    into v_stock, v_price
    from products
    where product_id = p_product_id
    for update;

    -- validate quantity

    if p_quantity <= 0 then
        signal sqlstate '45000'
        set message_text = 'quantity must be greater than zero';
    end if;

    -- check available stock

    if v_stock < p_quantity then
        signal sqlstate '45000'
        set message_text = 'insufficient stock';
    end if;

    -- insert order

    insert into orders (customer_id, order_date, status)
    values (p_customer_id, curdate(), 'pending');

    set v_order_id = last_insert_id();

    -- generate order number

    set p_order_number = concat('ORD', lpad(v_order_id, 4, '0'));

    update orders
    set order_number = p_order_number
    where order_id = v_order_id;

    -- insert order item

    insert into order_items
    (order_id, product_id, quantity, unit_price)
    values
    (v_order_id, p_product_id, p_quantity, v_price);

    -- reduce stock quantity

    update products
    set stock_quantity = stock_quantity - p_quantity
    where product_id = p_product_id;

    commit;

end $$

delimiter ;


-- execute stored procedure

set @order_no = '';

call sp_place_order(1, 3, 2, @order_no);

select @order_no;


-- 7. demonstrate business error using signal

-- this gives insufficient stock error

set @order_no = '';

call sp_place_order(1, 2, 100, @order_no);


-- 8. create stored function
-- calculate order total with 18 percent tax

delimiter $$

create function fn_order_total_with_tax(p_order_id int)
returns decimal(10,2)
deterministic
reads sql data
begin
    declare v_total decimal(10,2);

    select ifnull(sum(quantity * unit_price), 0)
    into v_total
    from order_items
    where order_id = p_order_id;

    return v_total + (v_total * 0.18);

end $$

delimiter ;


-- use function inside select

select order_id,
       order_number,
       fn_order_total_with_tax(order_id) as total_with_tax
from orders;


-- 9. create cursor procedure
-- find pending orders older than 3 days
-- insert follow-up records

delimiter $$

create procedure sp_order_followup()
begin
    declare v_order_id int;
    declare v_done int default 0;

    -- cursor to get pending orders

    declare cur_orders cursor for
        select order_id
        from orders
        where status = 'pending'
        and order_date < date_sub(curdate(), interval 3 day);

    -- handle when no more records are available

    declare continue handler for not found
    set v_done = 1;

    open cur_orders;

    read_loop: loop

        fetch cur_orders into v_order_id;

        if v_done = 1 then
            leave read_loop;
        end if;

        -- insert follow-up record

        insert ignore into order_followups
        (order_id, followup_date, remarks)
        values
        (v_order_id, curdate(), 'order pending for more than 3 days');

    end loop;

    close cur_orders;

end $$

delimiter ;


-- execute cursor procedure

call sp_order_followup();

-- check follow-up records

select * from order_followups;


-- 10. rewrite cursor using set-based statement
-- insert all pending orders older than 3 days at once

insert ignore into order_followups
(order_id, followup_date, remarks)
select order_id,
       curdate(),
       'order pending for more than 3 days'
from orders
where status = 'pending'
and order_date < date_sub(curdate(), interval 3 day);

-- check final follow-up records

select * from order_followups;

-- insurance premium processing 


create database insurance_set2;
use insurance_set2;


-- table creation

create table customers (
    customer_id int primary key,
    customer_name varchar(50),
    email varchar(50),
    phone varchar(15),
    aadhaar_no varchar(20),
    bank_account varchar(30)
);

create table policies (
    policy_id int primary key,
    customer_id int,
    premium decimal(10,2),
    due_date date,
    status varchar(20),
    no_claim_years int,
    foreign key (customer_id) references customers(customer_id)
);

create table claims (
    claim_id int primary key,
    policy_id int,
    claim_status varchar(20)
);

create table premium_audit (
    audit_id int auto_increment primary key,
    policy_id int,
    old_premium decimal(10,2),
    new_premium decimal(10,2),
    updated_date datetime
);


-- insertion of records

insert into customers values
(1, 'arun', 'arun@gmail.com', '9876543210', '123456789012', '123456789'),
(2, 'bala', 'bala@gmail.com', '9876543211', '123456789013', '123456780'),
(3, 'kumar', 'kumar@gmail.com', '9876543212', '123456789014', '123456781');

insert into policies values
(101, 1, 10000, date_add(curdate(), interval 10 day), 'ACTIVE', 3),
(102, 2, 15000, date_add(curdate(), interval 20 day), 'ACTIVE', 1),
(103, 3, 12000, date_sub(curdate(), interval 10 day), 'ACTIVE', 2);

insert into claims values
(1, 101, 'APPROVED'),
(2, 102, 'PENDING');


-- 1. create view vw_policy_due
-- display policies due within 30 days without sensitive columns

create view vw_policy_due as
select p.policy_id, c.customer_name,
c.email, c.phone, p.premium,
p.due_date, p.status
from policies p
join customers c
on p.customer_id = c.customer_id
where p.due_date between curdate()
and date_add(curdate(), interval 30 day);

select * from vw_policy_due;


-- 2. create function fn_premium_with_no_claim_discount
-- calculate premium after no-claim discount
-- assumption: 5% discount per year, maximum 25%

delimiter //

create function fn_premium_with_no_claim_discount(
    amt decimal(10,2),
    years int
)
returns decimal(10,2)
deterministic
begin
    return amt * (1 - least(years * 0.05, 0.25));
end //

delimiter ;


-- 3. create procedure sp_renew_policy
-- validate policy, check pending claim,
-- recalculate premium and insert audit record
-- use transaction and exit handler

delimiter //

create procedure sp_renew_policy(in pid int)
begin
    declare old_amt decimal(10,2);
    declare new_amt decimal(10,2);
    declare no_years int;
    declare p_status varchar(20);

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    if not exists (
        select 1 from policies
        where policy_id = pid
    ) then
        signal sqlstate '45000'
        set message_text = 'policy not found';
    end if;

    select premium, no_claim_years, status
    into old_amt, no_years, p_status
    from policies
    where policy_id = pid;

    if p_status <> 'ACTIVE' then
        signal sqlstate '45000'
        set message_text = 'policy is not active';
    end if;

    if exists (
        select 1 from claims
        where policy_id = pid
        and claim_status = 'PENDING'
    ) then
        signal sqlstate '45000'
        set message_text = 'pending claim exists';
    end if;

    set new_amt =
    fn_premium_with_no_claim_discount(old_amt, no_years);

    update policies
    set premium = new_amt
    where policy_id = pid;

    insert into premium_audit
    (policy_id, old_premium, new_premium, updated_date)
    values
    (pid, old_amt, new_amt, now());

    commit;
end //

delimiter ;

-- execute procedure

call sp_renew_policy(101);


-- 4. use function in a report

select policy_id, premium, no_claim_years,
fn_premium_with_no_claim_discount(
premium, no_claim_years
) as discounted_premium
from policies;


-- 5. cursor with not found handler
-- update expired policies to lapsed
-- insert audit record for every update

delimiter //

create procedure sp_lapse_policies(inout total int)
begin
    declare finished int default 0;
    declare pid int;
    declare old_amt decimal(10,2);

    declare cur cursor for
    select policy_id, premium
    from policies
    where due_date < curdate()
    and status <> 'LAPSED';

    declare continue handler for not found
    set finished = 1;

    open cur;

    read_loop: loop

        fetch cur into pid, old_amt;

        if finished = 1 then
            leave read_loop;
        end if;

        update policies
        set status = 'LAPSED'
        where policy_id = pid;

        insert into premium_audit
        (policy_id, old_premium, new_premium, updated_date)
        values
        (pid, old_amt, old_amt, now());

        set total = total + 1;

    end loop;

    close cur;
end //

delimiter ;


-- execute cursor using inout parameter

set @count = 0;

call sp_lapse_policies(@count);

select @count as processed_policies;


-- 6. set-based query
-- update all expired policies together
-- run this instead of the cursor when comparing methods

start transaction;

insert into premium_audit
(policy_id, old_premium, new_premium, updated_date)
select policy_id, premium, premium, now()
from policies
where due_date < curdate()
and status <> 'LAPSED';

update policies
set status = 'LAPSED'
where due_date < curdate()
and status <> 'LAPSED';

commit;


-- 7. comparison note
-- cursor-based processing updates one row at a time.
-- set-based processing updates all matching rows together.
-- set-based processing is generally faster than cursor processing.


-- set 3: telecom low-balance follow-up
-- database creation

create database telecom_db;
use telecom_db;


-- table creation

create table subscribers (
    subscriber_id int primary key,
    subscriber_name varchar(50),
    phone varchar(15),
    plan_type varchar(20),
    balance decimal(10,2),
    validity_date date,
    address varchar(100)
);

create table recharge_history (
    recharge_id int auto_increment primary key,
    subscriber_id int,
    amount decimal(10,2),
    recharge_date datetime,
    foreign key (subscriber_id) references subscribers(subscriber_id)
);

create table notifications (
    notification_id int auto_increment primary key,
    subscriber_id int,
    message varchar(100),
    notification_date datetime
);


-- insertion of records

insert into subscribers values
(1, 'arun', '9876543210', 'PREPAID', 30, date_add(curdate(), interval 20 day), 'pollachi'),
(2, 'bala', '9876543211', 'PREPAID', 100, date_add(curdate(), interval 30 day), 'coimbatore'),
(3, 'kumar', '9876543212', 'PREPAID', 40, date_add(curdate(), interval 15 day), 'chennai'),
(4, 'raja', '9876543213', 'POSTPAID', 200, date_add(curdate(), interval 25 day), 'salem');

insert into recharge_history
(subscriber_id, amount, recharge_date)
values
(1, 100, now()),
(2, 200, now()),
(3, 150, now());


-- 1. create view vw_prepaid_subscribers
-- display only prepaid subscribers and hide sensitive columns

create view vw_prepaid_subscribers as
select subscriber_id, subscriber_name,
phone, plan_type, balance, validity_date
from subscribers
where plan_type = 'PREPAID';


-- create view vw_recharge_summary
-- display recharge summary

create view vw_recharge_summary as
select subscriber_id,
count(*) as total_recharges,
sum(amount) as total_amount
from recharge_history
group by subscriber_id;

-- display views

select * from vw_prepaid_subscribers;

select * from vw_recharge_summary;


-- 2. create procedure sp_recharge
-- validate amount and plan
-- update balance and insert recharge history
-- return new balance using out parameter

delimiter //

create procedure sp_recharge(
    in sid int,
    in amt decimal(10,2),
    out new_balance decimal(10,2)
)
begin
    declare p_plan varchar(20);

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    if amt <= 0 then
        signal sqlstate '45000'
        set message_text = 'invalid recharge amount';
    end if;

    if not exists (
        select 1 from subscribers
        where subscriber_id = sid
    ) then
        signal sqlstate '45000'
        set message_text = 'subscriber not found';
    end if;

    select plan_type into p_plan
    from subscribers
    where subscriber_id = sid;

    if p_plan <> 'PREPAID' then
        signal sqlstate '45000'
        set message_text = 'only prepaid users allowed';
    end if;

    update subscribers
    set balance = balance + amt
    where subscriber_id = sid;

    select balance into new_balance
    from subscribers
    where subscriber_id = sid;

    insert into recharge_history
    (subscriber_id, amount, recharge_date)
    values (sid, amt, now());

    commit;
end //

delimiter ;


-- execute procedure

call sp_recharge(1, 100, @bal);

select @bal as new_balance;


-- 3. create function fn_validity_days_left
-- calculate remaining validity days

delimiter //

create function fn_validity_days_left(vdate date)
returns int
not deterministic
begin
    return datediff(vdate, curdate());
end //

delimiter ;


-- use function in a query

select subscriber_id, subscriber_name,
fn_validity_days_left(validity_date) as days_left
from subscribers;


-- 4. cursor with not found handler
-- insert notification for every prepaid subscriber
-- whose balance is below 50

delimiter //

create procedure sp_low_balance_cursor()
begin
    declare finished int default 0;
    declare sid int;

    declare cur cursor for
    select subscriber_id
    from subscribers
    where plan_type = 'PREPAID'
    and balance < 50;

    declare continue handler for not found
    set finished = 1;

    open cur;

    read_loop: loop

        fetch cur into sid;

        if finished = 1 then
            leave read_loop;
        end if;

        insert into notifications
        (subscriber_id, message, notification_date)
        values
        (sid, 'low balance please recharge', now());

    end loop;

    close cur;
end //

delimiter ;


-- execute cursor

call sp_low_balance_cursor();

select * from notifications;


-- 5. set-based method using insert select
-- insert notification for all subscribers below 50

insert into notifications
(subscriber_id, message, notification_date)
select subscriber_id,
'low balance please recharge',
now()
from subscribers
where plan_type = 'PREPAID'
and balance < 50;


-- 6. timing comparison
-- cursor-based execution time

delete from notifications;

set @start = now(6);

call sp_low_balance_cursor();

set @cursor_time =
timestampdiff(microsecond, @start, now(6));


-- set-based execution time

delete from notifications;

set @start = now(6);

insert into notifications
(subscriber_id, message, notification_date)
select subscriber_id,
'low balance please recharge',
now()
from subscribers
where plan_type = 'PREPAID'
and balance < 50;

set @set_time =
timestampdiff(microsecond, @start, now(6));


-- compare execution times

select @cursor_time as cursor_time,
@set_time as set_based_time;


-- 7. error handling using declare handler and signal

delimiter //

create procedure sp_check_amount(in amt decimal(10,2))
begin
    declare exit handler for sqlexception
    begin
        select 'error handled successfully' as message;
    end;

    if amt <= 0 then
        signal sqlstate '45000'
        set message_text = 'amount must be greater than zero';
    end if;

    select 'valid amount' as message;
end //

delimiter ;


-- execute error handling procedure

call sp_check_amount(0);

call sp_check_amount(100);


-- 8. comparison note
-- cursor executes one subscriber at a time.
-- insert select processes all matching subscribers together.
-- set-based execution is generally faster than cursor execution.

