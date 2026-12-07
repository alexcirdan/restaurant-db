USE Restaurant;
GO

DROP TABLE IF EXISTS Shifts, DatabaseVersion, VersionProcedures;

CREATE TABLE DatabaseVersion (Version INT);
INSERT INTO DatabaseVersion VALUES (0);

CREATE TABLE VersionProcedures (Version INT, DoProcedure VARCHAR(100), UndoProcedure VARCHAR(100));
INSERT INTO VersionProcedures VALUES
(1, 'CreateTableShifts',     'DropTableShifts'),
(2, 'ModifyColumnShiftType', 'RevertColumnShiftType'),
(3, 'AddColumnHours',        'RemoveColumnHours'),
(4, 'AddDefaultHours',       'RemoveDefaultHours'),
(5, 'AddPrimaryKey',         'RemovePrimaryKey'),
(6, 'AddCandidateKey',       'RemoveCandidateKey'),
(7, 'AddForeignKey',         'RemoveForeignKey');
GO

CREATE OR ALTER PROCEDURE CreateTableShifts AS CREATE TABLE Shifts (Shift_ID INT NOT NULL, Employee_ID INT, 
ShiftDate DATE, ShiftType VARCHAR(20));
GO
CREATE OR ALTER PROCEDURE DropTableShifts AS DROP TABLE Shifts;
GO
CREATE OR ALTER PROCEDURE ModifyColumnShiftType AS ALTER TABLE Shifts ALTER COLUMN ShiftType VARCHAR(50);
GO
CREATE OR ALTER PROCEDURE RevertColumnShiftType @var

AS ALTER TABLE Shifts ALTER COLUMN ShiftType VARCHAR(20);
GO
CREATE OR ALTER PROCEDURE AddColumnHours AS ALTER TABLE Shifts ADD Hours INT;
GO
CREATE OR ALTER PROCEDURE RemoveColumnHours AS ALTER TABLE Shifts DROP COLUMN Hours;
GO
CREATE OR ALTER PROCEDURE AddDefaultHours AS ALTER TABLE Shifts ADD CONSTRAINT DF_Hours DEFAULT 8 FOR Hours;
GO
CREATE OR ALTER PROCEDURE RemoveDefaultHours AS ALTER TABLE Shifts DROP CONSTRAINT DF_Hours;
GO
CREATE OR ALTER PROCEDURE AddPrimaryKey AS ALTER TABLE Shifts ADD CONSTRAINT PK_Shifts PRIMARY KEY (Shift_ID);
GO
CREATE OR ALTER PROCEDURE RemovePrimaryKey AS ALTER TABLE Shifts DROP CONSTRAINT PK_Shifts;
GO
CREATE OR ALTER PROCEDURE AddCandidateKey AS ALTER TABLE Shifts ADD CONSTRAINT UQ_Shifts UNIQUE (Employee_ID, ShiftDate);
GO
CREATE OR ALTER PROCEDURE RemoveCandidateKey AS ALTER TABLE Shifts DROP CONSTRAINT UQ_Shifts;
GO
CREATE OR ALTER PROCEDURE AddForeignKey AS ALTER TABLE Shifts ADD CONSTRAINT FK_Shifts FOREIGN KEY (Employee_ID) REFERENCES Employees(Employee_ID);
GO
CREATE OR ALTER PROCEDURE RemoveForeignKey AS ALTER TABLE Shifts DROP CONSTRAINT FK_Shifts;
GO


CREATE OR ALTER PROCEDURE GoToVersion @version INT AS
BEGIN
	IF @version < 0 OR @version > (SELECT MAX(Version) FROM VersionProcedures)
		THROW 50000, 'Invalid version', 1;

	DECLARE @current INT = (SELECT Version FROM DatabaseVersion);
	DECLARE @proc VARCHAR(100);

	WHILE @current < @version
	BEGIN
		SET @current = @current + 1;
		SELECT @proc = DoProcedure FROM VersionProcedures WHERE Version = @current;
		EXEC @proc;
		UPDATE DatabaseVersion SET Version = @current;
	END

	WHILE @current > @version
	BEGIN
		SELECT @proc = UndoProcedure FROM VersionProcedures WHERE Version = @current;
		EXEC @proc;
		SET @current = @current - 1;
		UPDATE DatabaseVersion SET Version = @current;
	END
END
GO

EXEC GoToVersion 7;
EXEC GoToVersion 3;
EXEC GoToVersion 0;
EXEC GoToVersion 7;
SELECT * FROM DatabaseVersion;
