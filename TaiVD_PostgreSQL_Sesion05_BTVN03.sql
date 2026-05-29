CREATE DATABASE session05;


CREATE SCHEMA btvn03;


CREATE TABLE btvn03.customers
(
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city          VARCHAR(50)
);


CREATE TABLE btvn03.orders
(
    order_id    INT PRIMARY KEY,
    customer_id INT,
    order_date  DATE,
    total_price INT,
    FOREIGN KEY (customer_id) REFERENCES btvn03.customers (customer_id)
);


CREATE TABLE btvn03.order_items
(
    item_id    INT PRIMARY KEY,
    order_id   INT,
    product_id INT,
    quantity   INT,
    price      INT,
    FOREIGN KEY (order_id) REFERENCES btvn03.orders (order_id)
);


INSERT INTO btvn03.customers (customer_id, customer_name, city)
VALUES (1, 'Nguyễn Văn A', 'Hà Nội'),
       (2, 'Trần Thị B', 'Đà Nẵng'),
       (3, 'Lê Văn C', 'Hồ Chí Minh'),
       (4, 'Phạm Thị D', 'Hà Nội');

INSERT INTO btvn03.orders (order_id, customer_id, order_date, total_price)
VALUES (101, 1, '2024-12-20', 3000),
       (102, 2, '2025-01-05', 1500),
       (103, 1, '2025-02-10', 2500),
       (104, 3, '2025-02-15', 4000),
       (105, 4, '2025-03-01', 800);

INSERT INTO btvn03.order_items (item_id, order_id, product_id, quantity, price)
VALUES (1, 101, 1, 2, 1500),
       (2, 102, 2, 1, 1500),
       (3, 103, 3, 5, 500),
       (4, 104, 2, 4, 1000);

--1. Viết truy vấn hiển thị tổng doanh thu và tổng số đơn hàng của mỗi khách hàng:
--a. Chỉ hiển thị khách hàng có tổng doanh thu > 2000
--b. Dùng ALIAS: total_revenue và order_count
select c.customer_name,
       sum(o.total_price) as total_revenue,
       count(o.order_id)  as order_count
from customers c
         join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having sum(o.total_price) > 2000;

--2. Viết truy vấn con (Subquery) để tìm doanh thu trung bình của tất cả khách hàng
--a. Sau đó hiển thị những khách hàng có doanh thu lớn hơn mức trung bình đó
select c.customer_name,
       sum(o.total_price) as total_revenue
from customers c
         join orders o on o.customer_id = c.customer_id
group by c.customer_id, c.customer_name
having sum(o.total_price) > (select avg(revenue)
                             from (select sum(total_price) as revenue
                                   from orders
                                   group by c.customer_id) as avg_table);

--3. Dùng HAVING + GROUP BY để lọc ra thành phố có tổng doanh thu cao nhất
select c.city,
       sum(total_price) as total_revenue
from customers c
         join orders o on c.customer_id = o.customer_id
group by c.city
having sum(o.total_price) >= all (select sum(total_price)
                                  from customers c2
                                           join orders o2 on c2.customer_id = o2.customer_id
                                  group by c2.city);

--4. (Mở rộng) Hãy dùng INNER JOIN giữa customers, orders, order_items để hiển thị chi tiết:
--a. Tên khách hàng, tên thành phố, tổng sản phẩm đã mua, tổng chi tiêu
select c.customer_name,
       c.city,
       sum(oi.quantity)            as total_products,
       sum(oi.price * oi.quantity) as total_spent
from customers c
         join orders o on o.customer_id = c.customer_id
         join order_items oi on oi.order_id = o.order_id
group by c.customer_id, customer_name, c.city;
