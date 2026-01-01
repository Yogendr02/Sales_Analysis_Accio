-- select * from tables.categories;
-- ALTER TABLE tables.employees ADD COLUMN ReportsTo INTEGER;
-- ALTER TABLE tables.employees DROP COLUMN ReportsTo ;
-- SELECT * from tables.employees;
-- ALTER TABLE tables.order_details DROP CONSTRAINT order_details_pkey;
set search_path to tables;
-- Q1 - What is the average number of orders per customer?
select customerid,count(*) as  from orders group by customerid;
select ROUND(AVG(total_orders),3) from 
(select customerid,count(*) as total_orders from orders group by customerid) as s;

-- Q1b - Are there high-value repeat customers?
-- let us set threshold of 10 orders and more than 10000 rs amount
select * from tables.orders;
select o.customerid,count(*) as total_orders,sum(od.unitprice*od.quantity) as total_amount from orders as o join order_details as od on od.orderid=o.orderid group by o.customerid having COUNT(*)>=10 and sum(od.unitprice*od.quantity)>=10000 order by total_amount desc,total_orders desc;

-- Q2 - How do customer order patterns vary by city or country?

select * from orders;
select shipcity , count(*) from orders group by shipcity;
select shipcountry , count(*) as total_orders from orders group by shipcountry;
select o.shipcountry , SUM(od.unitprice*od.quantity) as total_amount from orders o join order_details od on o.orderid=od.orderid group by o.shipcountry;
select o.shipcountry,o.shipcity , SUM(od.unitprice*od.quantity) total_amount from orders o join order_details od on o.orderid=od.orderid group by o.shipcountry,o.shipcity order by o.shipcountry,o.shipcity;

-- Q3 - Can we cluster customers based on total spend, order count, and preferred categories?

select * from orders;
select * from order_details;
with cte as (
select o.customerid,od.productid,COUNT(*) as order_count,sum((1-od.discount)*(od.unitprice*od.quantity)) as total_spend from orders o join tables.order_details od on od.orderid=o.orderid group by o.customerid,od.productid
) select distinct c.customerid,sum(c.order_count) over(partition by c.customerid) as total_orders,sum(c.total_spend) over(partition by c.customerid) as total_spend,first_value(cg.categoryname) over(partition by c.customerid order by c.total_spend desc) as preffered_category from cte c join products p on p.productid=c.productid join categories cg on cg.categoryid=p.categoryid;

-- Q4 - Which product categories or products contribute most to order revenue? 
select * from categories;
select c.categoryname,c.categoryid,SUM((1-od.discount)*(od.quantity*od.unitprice)) total_gain from tables.order_details od join tables.categories c on c.categoryid=od.productid group by c.categoryname,c.categoryid;
select p.productname,p.productid,SUM((1-od.discount)*(od.quantity*od.unitprice)) total_gain from tables.order_details od join tables.products p on p.productid=od.productid group by p.productname,p.productid order by p.productid;


-- 5 .Are there any correlations between orders and customer location or product category?

select c.city,count(*) as total_orders from tables.customers c join tables.orders o on o.customerid=c.customerid group by c.city;
select p.productname,count(distinct o.orderid) as number_of_orders from tables.order_details o join tables.products p on o.productid=p.productid group by p.productname;
 
-- 6 - How frequently do different customer segments place orders?
select * from orders;
select customerid,ROUND(AVG(diff),3) as average_days_frequency from (select customerid,orderdate-lag(orderdate) over(partition by customerid order by orderdate) as diff from orders) group by customerid;

-- 7 - What is the geographic and title-wise distribution of employees?
select * from tables.employees;
select country,title,count(*) as number_of_employees from employees GROUP BY country,title;

-- 8 - What trends can we observe in hire dates across employee titles?

select title,count(*) number_of_employees from employees group by title;
select hiredate,count(*) number_of_hirings from employees group by hiredate;

select title,hiredate,count(*) total_hired from employees group by title,hiredate

select * from tables.employees  ;
-- 9- What patterns exist in employee title and courtesy title distributions?
select titleofcourtesy,count(*) as total_employees from employees group by titleofcourtesy;

-- 10 - Are there correlations between product pricing, stock levels, and sales performance?
select p.productid,p.unitprice,p.unitsinstock,round(((sum(od.quantity)*30.45)/(max(o.orderdate)-min(o.orderdate))),3) as units_consumed_per_month from products p join tables.order_details od on p.productid=od.productid join tables.orders o on o.orderid=od.orderid GROUP BY p.productid,p.unitprice,p.unitsinstock;
select productid,ROUND(AVG(quantity),3) as avg_units_per_order from order_details group by productid;

-- 11 - How does product demand change over months or seasons?
select extract(year from orderdate) as order_year,EXTRACT(month from orderdate) as order_month,count(*) from tables.orders group by order_year,order_month order by order_year,order_month;
select extract(year from o.orderdate) as order_year,EXTRACT(month from o.orderdate) as order_month,od.productid,count(*) total_order from tables.orders o join tables.order_details od on od.orderid=o.orderid group by order_year,order_month,od.productid order by order_year,order_month,od.productid;

-- 12 - Can we identify anomalies in product sales or revenue performance?
set search_path to tables;
select p.productid,p.productname,c.categoryname,p.unitprice,SUM(od.quantity) total_quantity from order_details od join tables.products p on p.productid=od.productid join categories c on c.categoryid=p.categoryid group by p.unitprice,p.productid,p.productname,c.categoryname ORDER BY p.productid;


-- 13 - Are there any regional trends in supplier distribution and pricing?
select cg.categoryname,s.country,count(*) number_of_suppliers from tables.suppliers s join tables.products p on p.supplierid = s.supplierid join tables.categories cg on cg.categoryid = p.categoryid group by cg.categoryname,s.country;

-- 14 - How are suppliers distributed across different product categories?
select * from tables.order_details ;
select cg.categoryid,cg.categoryname,count(*) total_suppliers from products p join tables.suppliers s on s.supplierid=p.supplierid join tables.categories cg on cg.categoryid=p.categoryid group by cg.categoryid,cg.categoryname;

-- 15 - How do supplier pricing and categories relate across different regions?

select o.shipcountry,cg.categoryname,s.supplierid,ROUND(AVG((1-od.discount)*(od.unitprice)),3) as average_unit_price,round(AVG(od.discount)*100,2) as "average_discount_%" from tables.orders o join tables.order_details od on od.orderid = o.orderid join tables.products p on od.productid=p.productid join tables.suppliers s on s.supplierid = p.supplierid join tables.categories cg on cg.categoryid = p.categoryid group by o.shipcountry,cg.categoryname,s.supplierid order by s.supplierid,o.shipcountry;


