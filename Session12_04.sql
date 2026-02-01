create table products (
	product_id serial primary key,
	name varchar(50),
	price numeric(12,2)
);

create table orders (
	order_id serial primary key,
	product_id int references products(product_id),
	quantity int,
	total_amount numeric(12,2)
);

-- Dữ liệu mẫu bảng products
insert into products (name, price) values
('Laptop', 15000000.00),
('Mouse', 300000.00);

-- Dữ liệu mẫu bảng orders
insert into orders (product_id, quantity, total_amount) values
(1, 2, 30000000.00),   -- 2 Laptop × 15,000,000
(2, 5, 1500000.00);    -- 5 Mouse × 300,000

select * from products;
select * from orders;

create or replace function f_trg_before_insert ()
returns trigger
language plpgsql
as $$
declare
	f_price numeric;
begin
	select price into f_price from products where product_id = new.product_id;
	if not found then raise exception 'Không tồn tại sản phẩm với id = %', new.product_id; end if;
	new.total_amount := new.quantity * f_price;
	return new;
end;
$$;

create trigger trg_before_insert_orders
before insert on orders
for each row
execute function f_trg_before_insert ();

insert into orders(product_id, quantity)
values (1, 3);

insert into orders(product_id, quantity)
values (2, 5);

select * from orders;
