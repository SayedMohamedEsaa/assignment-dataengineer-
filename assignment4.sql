USE Northwind;
GO

/* =========================================================
   Task 1 - Logical Views
   ========================================================= */

CREATE VIEW vw_UnshippedOrders
AS
SELECT
    o.OrderID,
    c.CompanyName,
    s.CompanyName AS ShippingCompany,
    o.OrderDate
FROM [Orders] AS o
INNER JOIN [Customers] AS c ON o.CustomerID = c.CustomerID
INNER JOIN [Shippers]  AS s ON o.ShipVia    = s.ShipperID
WHERE o.ShippedDate IS NULL;
GO

SELECT *
FROM vw_UnshippedOrders
ORDER BY OrderDate DESC;
GO

/* =========================================================
   Task 2 - User-Defined Functions
   ========================================================= */

CREATE FUNCTION fn_CalculateNetLineTotal
(
    @Quantity  SMALLINT,
    @UnitPrice MONEY,
    @Discount  REAL
)
RETURNS MONEY
AS
BEGIN
    RETURN (@Quantity * @UnitPrice * (1 - @Discount));
END;
GO

-- 2.2 Use the function against [Order Details]
SELECT
    OrderID,
    ProductID,
    dbo.fn_CalculateNetLineTotal(Quantity, UnitPrice, Discount) AS NetLineTotal
FROM [Order Details];
GO

/* =========================================================
   Task 3 - Parameterized Stored Procedure (ETL)
   ========================================================= */

CREATE PROCEDURE sp_InsertNewEmployee
    @FirstName NVARCHAR(10),
    @LastName  NVARCHAR(20),
    @Title     NVARCHAR(30),
    @BirthDate DATETIME
AS
BEGIN
    -- 3.2 Validation
    IF @BirthDate >= GETDATE()
    BEGIN
        PRINT 'Invalid Birth Date: Cannot be in the future';
        RETURN;
    END

    -- 3.3 Insert
    INSERT INTO [Employees] (FirstName, LastName, Title, BirthDate)
    VALUES (@FirstName, @LastName, @Title, @BirthDate);
END;
GO

-- 3.4 Tests
-- A) Valid data
EXEC sp_InsertNewEmployee
    @FirstName = 'John',
    @LastName  = 'Doe',
    @Title     = 'Sales Representative',
    @BirthDate = '1990-01-01';
GO

-- B) Invalid data (triggers the validation message)
EXEC sp_InsertNewEmployee
    @FirstName = 'Future',
    @LastName  = 'Person',
    @Title     = 'Sales Representative',
    @BirthDate = '2050-01-01';
GO