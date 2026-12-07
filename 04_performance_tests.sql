USE Restaurant;
GO

CREATE OR ALTER VIEW vSuppliers AS
	SELECT Supplier_ID, SupplierName
	FROM Suppliers;
GO

CREATE OR ALTER VIEW vSupplierItems AS
	SELECT s.SupplierName, m.ItemName
	FROM Suppliers s
	JOIN SupplierItems si ON s.Supplier_ID = si.Supplier_ID
	JOIN MenuItems m ON si.Item_ID = m.Item_ID;
GO

CREATE OR ALTER VIEW vItemsPerSupplier AS
	SELECT s.SupplierName, COUNT(*) AS NoOfItems
	FROM Suppliers s
	JOIN SupplierItems si ON s.Supplier_ID = si.Supplier_ID
	GROUP BY s.SupplierName;
GO

CREATE OR ALTER PROCEDURE InsertRows @table NVARCHAR(50), @rows INT AS
BEGIN
	DECLARE @cols NVARCHAR(MAX), @vals NVARCHAR(MAX), @joins NVARCHAR(MAX), @sql NVARCHAR(MAX);

	SELECT
		@cols = STRING_AGG(CAST(QUOTENAME(c.name) AS NVARCHAR(MAX)), ', ') WITHIN GROUP (ORDER BY c.column_id),

		@vals = STRING_AGG(CAST(
			CASE
				WHEN fk.referenced_object_id IS NOT NULL THEN 'f' + CAST(c.column_id AS VARCHAR(10)) + '.v'
				WHEN t.name IN ('int', 'bigint', 'smallint', 'decimal', 'numeric', 'float', 'real', 'money') THEN 'n.i'
				WHEN t.name LIKE '%char' THEN 'LEFT(''T'' + CAST(n.i AS VARCHAR(10)), '
					+ CAST(IIF(c.max_length = -1, 100, c.max_length / IIF(t.name LIKE 'n%', 2, 1)) AS VARCHAR(10)) + ')'
				WHEN t.name LIKE '%date%' THEN 'DATEADD(DAY, n.i % 1000, ''2026-01-01'')'
				WHEN t.name = 'bit' THEN 'n.i % 2'
				ELSE 'NULL'
			END AS NVARCHAR(MAX)), ', ') WITHIN GROUP (ORDER BY c.column_id),

		@joins = STRING_AGG(CAST(
			' JOIN (SELECT ' + QUOTENAME(rc.name) + ' AS v, ROW_NUMBER() OVER (ORDER BY ' + QUOTENAME(rc.name) + ') AS rn FROM '
			+ QUOTENAME(OBJECT_NAME(fk.referenced_object_id)) + ') f' + CAST(c.column_id AS VARCHAR(10))
			+ ' ON f' + CAST(c.column_id AS VARCHAR(10)) + '.rn = (n.i - 1) % (SELECT COUNT(*) FROM '
			+ QUOTENAME(OBJECT_NAME(fk.referenced_object_id)) + ') + 1'
		AS NVARCHAR(MAX)), '')

	FROM sys.columns c
	JOIN sys.types t ON c.user_type_id = t.user_type_id
	LEFT JOIN sys.foreign_key_columns fk ON fk.parent_object_id = c.object_id AND fk.parent_column_id = c.column_id
	LEFT JOIN sys.columns rc ON rc.object_id = fk.referenced_object_id AND rc.column_id = fk.referenced_column_id
	WHERE c.object_id = OBJECT_ID(@table) AND c.is_identity = 0 AND c.is_computed = 0;

	SET @sql = 'WITH n AS (SELECT TOP (' + CAST(@rows AS VARCHAR(10)) + ') ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i '
		+ 'FROM sys.all_objects a CROSS JOIN sys.all_objects b) '
		+ 'INSERT INTO ' + QUOTENAME(@table) + ' (' + @cols + ') '
		+ 'SELECT ' + @vals + ' FROM n' + ISNULL(@joins, '');

	EXEC (@sql);
END
GO

CREATE OR ALTER PROCEDURE RunTest @testName NVARCHAR(50) AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @testID INT, @runID INT, @id INT, @name NVARCHAR(50), @rows INT, @start DATETIME;

	SELECT @testID = TestID FROM Tests WHERE Name = @testName;
	IF @testID IS NULL
	BEGIN
		PRINT 'There is no test called ' + @testName;
		RETURN;
	END

	INSERT INTO TestRuns (Description, StartAt) VALUES (@testName, GETDATE());
	SET @runID = SCOPE_IDENTITY();

	DECLARE cDel CURSOR LOCAL FOR
		SELECT t.Name
		FROM TestTables tt JOIN Tables t ON tt.TableID = t.TableID
		WHERE tt.TestID = @testID
		ORDER BY tt.Position;
	OPEN cDel;
	FETCH NEXT FROM cDel INTO @name;
	WHILE @@FETCH_STATUS = 0
	BEGIN
		EXEC ('DELETE FROM ' + @name);
		FETCH NEXT FROM cDel INTO @name;
	END
	CLOSE cDel;
	DEALLOCATE cDel;

	DECLARE cIns CURSOR LOCAL FOR
		SELECT t.TableID, t.Name, tt.NoOfRows
		FROM TestTables tt JOIN Tables t ON tt.TableID = t.TableID
		WHERE tt.TestID = @testID
		ORDER BY tt.Position DESC;
	OPEN cIns;
	FETCH NEXT FROM cIns INTO @id, @name, @rows;
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @start = GETDATE();
		EXEC InsertRows @name, @rows;
		INSERT INTO TestRunTables (TestRunID, TableID, StartAt, EndAt) VALUES (@runID, @id, @start, GETDATE());
		FETCH NEXT FROM cIns INTO @id, @name, @rows;
	END
	CLOSE cIns;
	DEALLOCATE cIns;

	DECLARE cView CURSOR LOCAL FOR
		SELECT v.ViewID, v.Name
		FROM TestViews tv JOIN Views v ON tv.ViewID = v.ViewID
		WHERE tv.TestID = @testID;
	OPEN cView;
	FETCH NEXT FROM cView INTO @id, @name;
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @start = GETDATE();
		EXEC ('SELECT * FROM ' + @name);
		INSERT INTO TestRunViews (TestRunID, ViewID, StartAt, EndAt) VALUES (@runID, @id, @start, GETDATE());
		FETCH NEXT FROM cView INTO @id, @name;
	END
	CLOSE cView;
	DEALLOCATE cView;

	UPDATE TestRuns SET EndAt = GETDATE() WHERE TestRunID = @runID;
END
GO

INSERT INTO Tables (Name) VALUES
('Suppliers'),
('Payments'),
('SupplierItems');

INSERT INTO Views (Name) VALUES
('vSuppliers'),
('vSupplierItems'),
('vItemsPerSupplier');

INSERT INTO Tests (Name) VALUES ('Test100'), ('Test10000');

INSERT INTO TestTables (TestID, TableID, NoOfRows, Position) VALUES
(1, 3, 100, 1), (1, 2, 100, 2), (1, 1, 100, 3),
(2, 3, 10000, 1), (2, 2, 10000, 2), (2, 1, 10000, 3);

INSERT INTO TestViews (TestID, ViewID) VALUES
(1, 1), (1, 2), (1, 3),
(2, 1), (2, 2), (2, 3);
GO

EXEC RunTest 'Test100';
EXEC RunTest 'Test10000';

SELECT * FROM TestRuns;

SELECT r.Description, t.Name AS TableName, DATEDIFF(MILLISECOND, rt.StartAt, rt.EndAt) AS InsertMs
FROM TestRunTables rt
JOIN TestRuns r ON rt.TestRunID = r.TestRunID
JOIN Tables t ON rt.TableID = t.TableID;

SELECT r.Description, v.Name AS ViewName, DATEDIFF(MILLISECOND, rv.StartAt, rv.EndAt) AS ViewMs
FROM TestRunViews rv
JOIN TestRuns r ON rv.TestRunID = r.TestRunID
JOIN Views v ON rv.ViewID = v.ViewID;