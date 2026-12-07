CREATE DATABASE Restaurant;
GO

USE Restaurant;
GO

CREATE TABLE Employees(
	Employee_ID INT PRIMARY KEY,
	FirstName VARCHAR(60),
	LastName VARCHAR(60),
	JobName VARCHAR(100),
	Salary DECIMAL(10,2)
);

CREATE TABLE Customers(
	Customer_ID INT PRIMARY KEY,
	FirstName VARCHAR(60),
	LastName VARCHAR(60)
);

CREATE TABLE Categories(
	Category_ID INT PRIMARY KEY,
	CategoryName VARCHAR(100),
	CategoryDescription VARCHAR(300)
);

CREATE TABLE MenuItems(
	Item_ID INT PRIMARY KEY,
	ItemName VARCHAR(100),
	ItemDescription VARCHAR(300),
	ItemPrice DECIMAL(10,2),
	Category_ID INT FOREIGN KEY REFERENCES Categories(Category_ID)
);


CREATE TABLE RestaurantTables(
	Table_ID INT PRIMARY KEY,
	TableNumber INT,
	TableCapacity INT,
	TableStatus VARCHAR(50)
);

CREATE TABLE Orders(
	Order_ID INT PRIMARY KEY,
	Customer_ID INT FOREIGN KEY REFERENCES Customers(Customer_ID),
	Employee_ID INT FOREIGN KEY REFERENCES Employees(Employee_ID),
	Table_ID INT FOREIGN KEY REFERENCES RestaurantTables(Table_ID),
	OrderDate DATE,
	OrderStatus VARCHAR(50)
);



CREATE TABLE Reservations(
	Reservation_ID INT PRIMARY KEY,
	Customer_ID INT FOREIGN KEY REFERENCES Customers(Customer_ID),
	Table_ID INT FOREIGN KEY REFERENCES RestaurantTables(Table_ID),
	ReservationDate DATE,
	PeopleNumber INT,
	ReservationStatus VARCHAR(50)
);

CREATE TABLE Payments(
	Payment_ID INT PRIMARY KEY,
	Order_ID INT FOREIGN KEY REFERENCES Orders(Order_ID),
	PaymentAmount DECIMAL(10,2),
	PaymentMethod VARCHAR(100),
	PaymentDate DATE
);

CREATE TABLE Suppliers(
	Supplier_ID INT PRIMARY KEY,
	SupplierName VARCHAR(150),
	SupplierPhone VARCHAR(20),
	SupplierAddress VARCHAR(100)
);

CREATE TABLE OrderItems(
	Order_ID INT FOREIGN KEY REFERENCES Orders(Order_ID),
	Item_ID INT FOREIGN KEY REFERENCES MenuItems(Item_ID),
	Quantity INT,
	PRIMARY KEY (Order_ID, Item_ID)
);

CREATE TABLE Ingredients(
	Ingredient_ID INT PRIMARY KEY,
	Ingredient_Name Varchar(100),
	Supplier_ID INT FOREIGN KEY REFERENCES Suppliers(Supplier_ID)
);

CREATE TABLE MenuItemIngredients(
	Item_ID INT FOREIGN KEY REFERENCES MenuItems(Item_ID),
	Ingredient_ID INT FOREIGN KEY REFERENCES Ingredients(Ingredient_ID),
	PRIMARY KEY (Item_ID, Ingredient_ID)
);

CREATE TABLE SupplierItems(
	Supplier_ID INT FOREIGN KEY REFERENCES Suppliers(Supplier_ID),
	Item_ID INT FOREIGN KEY REFERENCES MenuItems(Item_ID),
	PRIMARY KEY (Supplier_ID,Item_ID)
);


INSERT INTO Categories (Category_ID, CategoryName, CategoryDescription) VALUES
(1, 'Appetizers', 'Light dishes'),
(2, 'Main Courses', 'Hearty dishes'),
(3, 'Desserts', NULL), 
(4, 'Specials', NULL);

INSERT INTO MenuItems (Item_ID, ItemName, ItemDescription, ItemPrice, Category_ID) VALUES
(1, 'Bruschetta', 'Toasted bread with tomatoes', 18, 1),
(2, 'Garlic Soup', 'Soup served in bread', 16, 1),
(3, 'Grilled Salmon', 'Salmon with lemon butter', 54, 2),
(4, 'Beef Burger', 'Burger with fries', 42, 2),
(5, 'Papanasi', 'Doughnuts with sour cream', 24, 3),
(6, 'Tiramisu', NULL, 22, 3);

INSERT INTO Customers (Customer_ID, FirstName, LastName) VALUES
(1, 'Ana', 'Marin'), 
(2, 'Radu', 'Matei'), 
(3, 'Cristina', 'Pop'),
(4, 'Bogdan', 'Lazar');

INSERT INTO Employees (Employee_ID, FirstName, LastName, JobName, Salary) VALUES
(1, 'Andrei', 'Popescu', 'Manager', 9500), 
(2, 'Maria', 'Ionescu', 'Waiter', 4200),
(3, 'Elena', 'Dumitru', 'Waiter', 4000), 
(4, 'Mihai', 'Stan', 'Chef', 7800);

INSERT INTO RestaurantTables (Table_ID, TableNumber, TableCapacity, TableStatus) VALUES
(1, 1, 2, 'Available'), 
(2, 2, 4, 'Occupied'), 
(3, 3, 4, 'Available'), 
(4, 4, 6, 'Reserved');

INSERT INTO Orders (Order_ID, Customer_ID, Employee_ID, Table_ID, OrderDate, OrderStatus) VALUES
(1, 1, 2, 1, '2026-10-01', 'Paid'),
(2, 2, 3, 2, '2026-10-05', 'Paid'),
(3, 1, 2, 3, '2026-10-12', 'Paid'),
(4, 3, 3, 1, '2026-10-20', 'Pending'),
(5, NULL, 2, 2, '2026-11-01', 'Cancelled');

INSERT INTO OrderItems (Order_ID, Item_ID, Quantity) VALUES
(1, 1, 2), (1, 3, 2), (2, 4, 1), (2, 5, 1), (3, 3, 2),
(3, 4, 2), (3, 5, 4), (4, 1, 1), (4, 2, 1), (5, 4, 1);

INSERT INTO Suppliers (Supplier_ID, SupplierName, SupplierPhone, SupplierAddress) VALUES
(1, 'Fresh Farm SRL', '0264100200', 'Cluj-Napoca'), 
(2, 'Ocean Fish SRL', '0241300400', 'Constanta'),
(3, 'Dolce Dairy SRL', NULL, 'Targu Mures'), 
(4, 'Global Spices SRL', NULL, 'Brasov');

INSERT INTO SupplierItems (Supplier_ID, Item_ID) VALUES
(1, 1), (1, 2), (1, 4), (2, 3), (3, 2), (3, 5);

-- violates referential integrity
INSERT INTO Orders (Order_ID, Customer_ID, Employee_ID, Table_ID, OrderDate, OrderStatus) VALUES
(6, 99, 2, 1, '2026-11-02', 'Pending');



UPDATE Employees SET Salary = Salary + 300
WHERE JobName = 'Waiter' AND Salary < 4500;

UPDATE MenuItems SET ItemPrice = ItemPrice + 2
WHERE ItemPrice BETWEEN 15 AND 25 OR ItemName LIKE '%Salmon%';

UPDATE Categories SET CategoryDescription = 'Sweet dishes'
WHERE CategoryDescription IS NULL AND Category_ID <= 3;

DELETE FROM OrderItems
WHERE Order_ID IN (SELECT Order_ID FROM Orders WHERE OrderStatus <> 'Paid' AND OrderDate > '2026-10-31');

DELETE FROM Orders
WHERE NOT OrderStatus = 'Paid' AND OrderDate >= '2026-11-01';



SELECT FirstName, LastName FROM Customers
UNION ALL
SELECT FirstName, LastName FROM Employees
ORDER BY LastName;

SELECT ItemName, ItemPrice FROM MenuItems
WHERE (Category_ID = 1 OR ItemPrice > 50) AND NOT ItemName LIKE '%Soup%';

SELECT Item_ID FROM OrderItems
INTERSECT
SELECT Item_ID FROM SupplierItems WHERE Supplier_ID = 1;

SELECT DISTINCT Item_ID FROM OrderItems
WHERE Item_ID IN (SELECT Item_ID FROM SupplierItems WHERE Supplier_ID = 1);

SELECT Customer_ID FROM Customers
EXCEPT
SELECT Customer_ID FROM Orders;

SELECT ItemName, ItemPrice, ItemPrice * 0.8 AS DiscountedPrice FROM MenuItems
WHERE Item_ID NOT IN (SELECT Item_ID FROM OrderItems);


SELECT DISTINCT S.SupplierName, M.ItemName
FROM Orders O
INNER JOIN OrderItems OI ON O.Order_ID = OI.Order_ID
INNER JOIN MenuItems M ON OI.Item_ID = M.Item_ID
INNER JOIN SupplierItems SI ON M.Item_ID = SI.Item_ID
INNER JOIN Suppliers S ON SI.Supplier_ID = S.Supplier_ID
WHERE O.OrderStatus = 'Paid';

SELECT DISTINCT C.FirstName, C.LastName, E.FirstName AS ServedBy
FROM Customers C
LEFT JOIN Orders O ON C.Customer_ID = O.Customer_ID
LEFT JOIN Employees E ON O.Employee_ID = E.Employee_ID;

SELECT T.TableNumber, O.Order_ID, O.OrderDate
FROM Orders O
RIGHT JOIN RestaurantTables T ON O.Table_ID = T.Table_ID;

SELECT C.CategoryName, M.ItemName
FROM Categories C
FULL JOIN MenuItems M ON C.Category_ID = M.Category_ID;



SELECT FirstName, LastName FROM Customers
WHERE Customer_ID IN (SELECT Customer_ID FROM Orders
                      WHERE Order_ID IN (SELECT Order_ID FROM OrderItems WHERE Item_ID = 3));

SELECT FirstName, LastName, Salary, Salary * 1.10 AS SalaryWithBonus FROM Employees
WHERE Employee_ID IN (SELECT Employee_ID FROM Orders WHERE OrderStatus = 'Paid')
  AND (JobName = 'Waiter' OR JobName = 'Bartender') AND NOT Salary > 5000;

SELECT CategoryName FROM Categories C
WHERE EXISTS (SELECT * FROM MenuItems M WHERE M.Category_ID = C.Category_ID);

SELECT FirstName, LastName FROM Employees E
WHERE EXISTS (SELECT * FROM Orders O WHERE O.Employee_ID = E.Employee_ID);

SELECT TOP 2 FirstName, Salary
FROM (SELECT FirstName, Salary FROM Employees) AS X
ORDER BY Salary DESC;

SELECT ItemName, ItemPrice * 0.9 AS HappyHourPrice
FROM (SELECT * FROM MenuItems) AS X
WHERE (Category_ID = 1 OR Category_ID = 3) AND NOT ItemPrice > 25;



SELECT Category_ID, COUNT(*) AS NrItems, MIN(ItemPrice) AS Cheapest, MAX(ItemPrice) AS MostExpensive
FROM MenuItems
GROUP BY Category_ID;

SELECT Order_ID, SUM(Quantity) AS TotalItems
FROM OrderItems
GROUP BY Order_ID
HAVING SUM(Quantity) >= 3;

SELECT Category_ID, AVG(ItemPrice) AS AvgPrice
FROM MenuItems
GROUP BY Category_ID
HAVING AVG(ItemPrice) > (SELECT AVG(ItemPrice) FROM MenuItems);

SELECT TOP 2 Item_ID, SUM(Quantity) AS TotalSold
FROM OrderItems
GROUP BY Item_ID
HAVING SUM(Quantity) > (SELECT AVG(Quantity) FROM OrderItems)
ORDER BY TotalSold DESC;


SELECT ItemName FROM MenuItems
WHERE ItemPrice > ANY (SELECT ItemPrice FROM MenuItems WHERE Category_ID = 3);

SELECT ItemName FROM MenuItems
WHERE ItemPrice > (SELECT MIN(ItemPrice) FROM MenuItems WHERE Category_ID = 3);

SELECT FirstName FROM Employees
WHERE Salary > ALL (SELECT Salary FROM Employees WHERE JobName = 'Waiter');

SELECT FirstName FROM Employees
WHERE Salary > (SELECT MAX(Salary) FROM Employees WHERE JobName = 'Waiter');

SELECT FirstName FROM Customers
WHERE Customer_ID = ANY (SELECT Customer_ID FROM Orders);

SELECT FirstName FROM Customers
WHERE Customer_ID IN (SELECT Customer_ID FROM Orders);

SELECT TableNumber FROM RestaurantTables
WHERE Table_ID <> ALL (SELECT Table_ID FROM Orders);

SELECT TableNumber FROM RestaurantTables
WHERE Table_ID NOT IN (SELECT Table_ID FROM Orders);