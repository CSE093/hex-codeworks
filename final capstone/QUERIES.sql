-- JOINS AND PROCEDURES
use QuickCommerce_inventory;

-- display customer details with their username

select c.customer_id, c.customer_name, c.phone, c.email, u.username
from Customer c
inner join User u on c.user_id = u.id;


-- display manager details with their assigned store

select m.manager_id, m.manager_name, m.phone, d.store_name, d.location
from DarkStoreManager m
inner join DarkStore d on m.store_id = d.store_id;


-- display available products in each dark store

select p.product_name, p.category, d.store_name,
       sb.quantity_available, sb.expiry_date
from Product p
inner join StockBatch sb on p.product_id = sb.product_id
inner join DarkStore d on sb.store_id = d.store_id
where sb.quantity_available > 0
and sb.expiry_date >= curdate();


-- display order details with customer information

select o.order_id, c.customer_name, c.address,
       o.order_date, o.total_amount, o.status
from CustomerOrder o
inner join Customer c on o.customer_id = c.customer_id;


-- display products included in each order

select o.order_id, p.product_name,
       oi.quantity, oi.unit_price
from CustomerOrder o
inner join OrderItem oi on o.order_id = oi.order_id
inner join StockBatch sb on oi.batch_id = sb.batch_id
inner join Product p on sb.product_id = p.product_id;


-- display all products including products with no stock

select p.product_name, sb.quantity_available
from Product p
left join StockBatch sb on p.product_id = sb.product_id;


-- display all customers including customers who have not placed orders

select c.customer_name, o.order_id, o.status
from Customer c
left join CustomerOrder o on c.customer_id = o.customer_id;


-- display all orders including orders without an assigned rider

select o.order_id, o.status, r.rider_name
from CustomerOrder o
left join Rider r on o.rider_id = r.rider_id;


-- display all riders including riders who have not received orders

select r.rider_name, r.availability_status, o.order_id
from Rider r
left join CustomerOrder o on r.rider_id = o.rider_id;


-- find total available stock for each product

select p.product_name,
       coalesce(sum(sb.quantity_available), 0) as total_stock
from Product p
left join StockBatch sb on p.product_id = sb.product_id
group by p.product_id, p.product_name;


-- count the number of orders placed by each customer

select c.customer_name, count(o.order_id) as total_orders
from Customer c
left join CustomerOrder o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name;


-- find products whose available stock is below reorder level

select p.product_name, p.reorder_level,
       coalesce(sum(sb.quantity_available), 0) as total_stock
from Product p
left join StockBatch sb on p.product_id = sb.product_id
group by p.product_id, p.product_name, p.reorder_level
having total_stock < p.reorder_level;


-- display products that are close to expiry

select p.product_name, d.store_name,
       sb.quantity_available, sb.expiry_date
from Product p
inner join StockBatch sb on p.product_id = sb.product_id
inner join DarkStore d on sb.store_id = d.store_id
where sb.expiry_date between curdate()
and date_add(curdate(), interval 30 day)
order by sb.expiry_date;


-- display the top five best-selling products

select p.product_name, sum(oi.quantity) as total_sold
from Product p
inner join StockBatch sb on p.product_id = sb.product_id
inner join OrderItem oi on sb.batch_id = oi.batch_id
inner join CustomerOrder o on oi.order_id = o.order_id
where o.status <> 'Cancelled'
group by p.product_id, p.product_name
order by total_sold desc
limit 5;

-- PROCEDURES 
-- create a login procedure for quick commerce
-- in: username, password
-- out: role

delimiter $$

create procedure login(
in p_username varchar(100),
in p_password varchar(255),
out p_role varchar(30)
)
begin
    declare v_password varchar(255);
    declare v_role varchar(30);
    declare v_is_active boolean;

    select password, role, is_active
    into v_password, v_role, v_is_active
    from User
    where username = p_username;

    -- check login details
    if v_password is null or p_password <> v_password then
        signal sqlstate '45000'
        set message_text = 'Invalid credentials';
    end if;

    if v_is_active = false then
        signal sqlstate '45000'
        set message_text = 'User is disabled';
    end if;

    set p_role = v_role;
end;
$$

delimiter ;

-- test login
call login('priya', 'priya123', @role);
select @role;

call login('manager1', 'manager123', @role);
select @role;

call login('wronguser', 'wrong123', @role);

-- signup for customer
-- ask for username, password and customer details
-- assign role as Customer and is_active as true
-- check whether username already exists
-- insert into User and Customer

delimiter $$
create procedure customer_signup(
in p_username varchar(100),
in p_password varchar(255),
in p_customer_name varchar(100),
in p_phone varchar(15),
in p_email varchar(100),
in p_address varchar(255)
)
begin
    declare v_user_id int;

    -- check username
    if exists (
        select 1 from User
        where username = p_username
    ) then
        signal sqlstate '45000'
        set message_text = 'Username already taken';
    end if;

    -- insert into user
    insert into User(username, password, role, is_active)
    values(p_username, p_password, 'Customer', true);

    set v_user_id = last_insert_id();

    -- insert into customer
    insert into Customer(
        customer_name, phone, email, address, user_id
    )
    values(
        p_customer_name, p_phone, p_email, p_address, v_user_id
    );
end;
$$

delimiter ;

-- test customer signup
call customer_signup(
'rohith', 'rohith123', 'rohith',
'9876543281', 'rohith@gmail.com', 'coimbatore'
);

select * from User;
select * from Customer;

-- test duplicate username
call customer_signup(
'rohith', 'rohith123', 'rohith',
'9876543281', 'rohith@gmail.com', 'coimbatore'
);

-- customer places an order
-- in: customer_id, batch_id, quantity, coupon_code
-- check customer id and batch id
-- check available stock
-- check coupon
-- calculate discount
-- insert into CustomerOrder and OrderItem
-- reduce available stock

delimiter $$

create procedure place_order(
in p_customer_id int,
in p_batch_id int,
in p_quantity int,
in p_coupon_code varchar(50)
)
begin
    declare v_stock int;
    declare v_expiry date;
    declare v_price double;
    declare v_total double;
    declare v_discount double default 0;
    declare v_coupon_id int default null;
    declare v_order_id int;

    -- validate customer id
    if not exists (
        select 1 from Customer
        where customer_id = p_customer_id
    ) then
        signal sqlstate '45000'
        set message_text = 'Customer id invalid';
    end if;

    -- validate batch id
    if not exists (
        select 1 from StockBatch
        where batch_id = p_batch_id
    ) then
        signal sqlstate '45000'
        set message_text = 'Batch id invalid';
    end if;

    -- validate quantity
    if p_quantity <= 0 then
        signal sqlstate '45000'
        set message_text = 'Invalid quantity';
    end if;

    -- get stock and expiry date
    select quantity_available, expiry_date
    into v_stock, v_expiry
    from StockBatch
    where batch_id = p_batch_id;

    if v_expiry < curdate() then
        signal sqlstate '45000'
        set message_text = 'Product batch expired';
    end if;

    if v_stock < p_quantity then
        signal sqlstate '45000'
        set message_text = 'Insufficient stock';
    end if;

    -- get product price
    select p.price into v_price
    from Product p
    join StockBatch sb on p.product_id = sb.product_id
    where sb.batch_id = p_batch_id;

    set v_total = v_price * p_quantity;

    -- validate coupon
    if p_coupon_code is not null then
        if not exists (
            select 1 from Coupon
            where coupon_code = p_coupon_code
            and is_active = true
            and expiry_date >= curdate()
        ) then
            signal sqlstate '45000'
            set message_text = 'Invalid coupon';
        end if;

        select coupon_id, discount_percentage
        into v_coupon_id, v_discount
        from Coupon
        where coupon_code = p_coupon_code
        and is_active = true
        and expiry_date >= curdate();
    end if;

    -- calculate final amount
    set v_total = v_total - (v_total * v_discount / 100);

    -- insert order
    insert into CustomerOrder(
        customer_id, coupon_id, total_amount, status
    )
    values(
        p_customer_id, v_coupon_id, v_total, 'Placed'
    );

    set v_order_id = last_insert_id();

    -- insert order item
    insert into OrderItem(
        order_id, batch_id, quantity, unit_price
    )
    values(
        v_order_id, p_batch_id, p_quantity, v_price
    );

    -- reduce available stock
    update StockBatch
    set quantity_available = quantity_available - p_quantity
    where batch_id = p_batch_id;

end;
$$

delimiter ;

select * from Customer;
select * from StockBatch;
select * from Coupon;
call place_order(1, 1, 2, null);
call place_order(1, 1, 2, 'SAVE10');
select * from CustomerOrder;

select * from OrderItem;

select * from StockBatch;

call place_order(100, 1, 2, null);
call place_order(1, 1, 10000, null);

