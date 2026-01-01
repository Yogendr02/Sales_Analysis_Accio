CREATE DATABASE capstone_project;

CREATE SCHEMA tables;

set search_path to tables;

CREATE TABLE categories(
  CategoryID INT PRIMARY KEY,
  CategoryName TEXT,
  Description TEXT
);
CREATE TABLE customers(
  CustomerID TEXT PRIMARY KEY,
  CompanyName TEXT,
  ContactName TEXT,
  ContactTitle TEXT,
  Address TEXT,
  City TEXT,
  PostalCode TEXT,
  Country TEXT,
  Phone TEXT
);
CREATE TABLE employees(
  EmployeeID INT PRIMARY KEY,
  Full_name TEXT,
  Title TEXT,
  TitleOfCourtesy TEXT,
  BirthDate DATE,
  HireDate DATE,
  Address TEXT,
  City TEXT,
  PostalCode TEXT,
  Country TEXT,
  HomePhone TEXT,
  Extension TEXT,
  Notes TEXT
);
CREATE TABLE order_details(
  OrderID INT PRIMARY KEY,
  ProductID INTEGER,
  UnitPrice DECIMAL,
  Quantity INTEGER,
  Discount DECIMAL
);
CREATE TABLE orders(
  OrderID INT PRIMARY KEY,
  CustomerID TEXT,
  EmployeeID INTEGER,
  OrderDate DATE,
  RequiredDate DATE,
  ShippedDate DATE,
  ShipVia INTEGER,
  Freight DECIMAL,
  ShipName TEXT,
  ShipAddress TEXT,
  ShipCity TEXT,
  ShipPostalCode TEXT,
  ShipCountry TEXT
);
CREATE TABLE products(
  ProductID INT PRIMARY KEY,
  ProductName TEXT,
  SupplierID INTEGER,
  CategoryID INTEGER,
  QuantityPerUnit TEXT,
  UnitPrice DECIMAL,
  UnitsInStock INTEGER,
  UnitsOnOrder INTEGER,
  ReorderLevel INTEGER,
  Discontinued INTEGER
);
CREATE TABLE shippers(
  ShipperID INT PRIMARY KEY,
  CompanyName TEXT,
  Phone TEXT
);
CREATE TABLE suppliers(
  SupplierID INT PRIMARY KEY,
  CompanyName TEXT,
  ContactName TEXT,
  ContactTitle TEXT,
  Address TEXT,
  City TEXT,
  PostalCode TEXT,
  Country TEXT,
  Phone TEXT
);