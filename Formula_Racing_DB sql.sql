--> Formula Racing Car & Team Management System

CREATE DATABASE IF NOT EXISTS Formula_Racing_DB;
USE Formula_Racing_DB;

--> PHASE 2/3: TABLES (16 TABLES)

CREATE TABLE Racing_Team (
    Team_ID INT PRIMARY KEY AUTO_INCREMENT,
    Team_Name VARCHAR(100) NOT NULL UNIQUE,
    Base_Location VARCHAR(100) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CHECK (Status IN ('Active','Inactive'))
);

CREATE TABLE Driver (
    Driver_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Nationality VARCHAR(50) NOT NULL,
    License_Status VARCHAR(20) NOT NULL,
    Experience INT NOT NULL DEFAULT 0,
    Team_ID INT NOT NULL,
    CHECK (Experience >= 0),
    CHECK (License_Status IN ('Valid','Suspended','Expired')),
    FOREIGN KEY (Team_ID) REFERENCES Racing_Team(Team_ID)
);

CREATE TABLE Race_Car (
    Car_ID INT PRIMARY KEY AUTO_INCREMENT,
    Model VARCHAR(100) NOT NULL,
    Chassis_No VARCHAR(50) NOT NULL UNIQUE,
    Engine_Type VARCHAR(50) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    Team_ID INT NOT NULL,
    Driver_ID INT NULL,
    CHECK (Status IN ('Active','Inactive','Maintenance')),
    FOREIGN KEY (Team_ID) REFERENCES Racing_Team(Team_ID),
    FOREIGN KEY (Driver_ID) REFERENCES Driver(Driver_ID)
);

CREATE TABLE Circuit (
    Circuit_ID INT PRIMARY KEY AUTO_INCREMENT,
    Circuit_Name VARCHAR(100) NOT NULL,
    Location VARCHAR(100) NOT NULL,
    Length DECIMAL(7,3) NOT NULL,
    Laps INT NOT NULL,
    CHECK (Length > 0),
    CHECK (Laps > 0)
);

CREATE TABLE Race (
    Race_ID INT PRIMARY KEY AUTO_INCREMENT,
    Race_Name VARCHAR(100) NOT NULL,
    Race_Date DATE NOT NULL,
    Season YEAR NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    Circuit_ID INT NOT NULL,
    CHECK (Status IN ('Scheduled','Completed','Cancelled')),
    FOREIGN KEY (Circuit_ID) REFERENCES Circuit(Circuit_ID)
);

CREATE TABLE Engineer (
    Engineer_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Specialization VARCHAR(100) NOT NULL,
    Experience INT NOT NULL DEFAULT 0,
    Team_ID INT NOT NULL,
    CHECK (Experience >= 0),
    FOREIGN KEY (Team_ID) REFERENCES Racing_Team(Team_ID)
);

CREATE TABLE Pit_Crew (
    Crew_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Experience INT NOT NULL DEFAULT 0,
    Team_ID INT NOT NULL,
    CHECK (Experience >= 0),
    FOREIGN KEY (Team_ID) REFERENCES Racing_Team(Team_ID)
);

CREATE TABLE Sponsor (
    Sponsor_ID INT PRIMARY KEY AUTO_INCREMENT,
    Sponsor_Name VARCHAR(100) NOT NULL,
    Industry VARCHAR(100) NOT NULL,
    Contact VARCHAR(100) NOT NULL
);

CREATE TABLE Car_Component (
    Component_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Type VARCHAR(50) NOT NULL,
    Manufacturer VARCHAR(100) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    CHECK (Status IN ('Available','Installed','Damaged','Retired'))
);

CREATE TABLE Tyre (
    Tyre_ID INT PRIMARY KEY AUTO_INCREMENT,
    Compound VARCHAR(30) NOT NULL,
    Manufacturer VARCHAR(100) NOT NULL,
    `Condition` VARCHAR(30) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    CHECK (`Condition` IN ('New','Good','Worn','Damaged')),
    CHECK (Status IN ('Available','In Use','Retired'))
);

CREATE TABLE Maintenance_Record (
    Maintenance_ID INT PRIMARY KEY AUTO_INCREMENT,
    `Date` DATE NOT NULL,
    Description VARCHAR(500) NOT NULL,
    Cost DECIMAL(12,2) NOT NULL DEFAULT 0,
    Status VARCHAR(30) NOT NULL,
    Car_ID INT NOT NULL,
    CHECK (Cost >= 0),
    FOREIGN KEY (Car_ID) REFERENCES Race_Car(Car_ID)
);

CREATE TABLE Race_Result (
    Result_ID INT PRIMARY KEY AUTO_INCREMENT,
    Position INT NULL,
    Points DECIMAL(6,2) NOT NULL DEFAULT 0,
    Fastest_Lap BOOLEAN NOT NULL DEFAULT FALSE,
    Finish_Status VARCHAR(30) NOT NULL,
    Race_ID INT NOT NULL,
    Driver_ID INT NOT NULL,
    UNIQUE (Race_ID, Driver_ID),
    CHECK (Position IS NULL OR Position > 0),
    CHECK (Points >= 0),
    FOREIGN KEY (Race_ID) REFERENCES Race(Race_ID),
    FOREIGN KEY (Driver_ID) REFERENCES Driver(Driver_ID)
);

CREATE TABLE Driver_Race (
    Driver_ID INT NOT NULL,
    Race_ID INT NOT NULL,
    Entry_Status VARCHAR(30) NOT NULL DEFAULT 'Entered',
    Starting_Position INT NULL,
    Participation_Date DATE NULL,
    PRIMARY KEY (Driver_ID, Race_ID),
    CHECK (Starting_Position IS NULL OR Starting_Position > 0),
    FOREIGN KEY (Driver_ID) REFERENCES Driver(Driver_ID),
    FOREIGN KEY (Race_ID) REFERENCES Race(Race_ID)
);

CREATE TABLE Component_Assignment (
    Car_ID INT NOT NULL,
    Component_ID INT NOT NULL,
    Installation_Date DATE NOT NULL,
    Removal_Date DATE NULL,
    Quantity INT NOT NULL DEFAULT 1,
    PRIMARY KEY (Car_ID, Component_ID, Installation_Date),
    CHECK (Quantity > 0),
    CHECK (Removal_Date IS NULL OR Removal_Date >= Installation_Date),
    FOREIGN KEY (Car_ID) REFERENCES Race_Car(Car_ID),
    FOREIGN KEY (Component_ID) REFERENCES Car_Component(Component_ID)
);

CREATE TABLE Car_Tyre (
    Car_ID INT NOT NULL,
    Tyre_ID INT NOT NULL,
    Installation_Date DATE NOT NULL,
    Removal_Date DATE NULL,
    Tyre_Position VARCHAR(20) NULL,
    PRIMARY KEY (Car_ID, Tyre_ID, Installation_Date),
    CHECK (Removal_Date IS NULL OR Removal_Date >= Installation_Date),
    FOREIGN KEY (Car_ID) REFERENCES Race_Car(Car_ID),
    FOREIGN KEY (Tyre_ID) REFERENCES Tyre(Tyre_ID)
);

CREATE TABLE Sponsorship (
    Sponsorship_ID INT PRIMARY KEY AUTO_INCREMENT,
    Team_ID INT NOT NULL,
    Sponsor_ID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CHECK (Amount >= 0),
    CHECK (End_Date IS NULL OR End_Date >= Start_Date),
    CHECK (Status IN ('Active','Expired','Cancelled')),
    FOREIGN KEY (Team_ID) REFERENCES Racing_Team(Team_ID),
    FOREIGN KEY (Sponsor_ID) REFERENCES Sponsor(Sponsor_ID)
);


-->> PHASE 3: SAMPLE DATA

INSERT INTO Racing_Team (Team_Name, Base_Location, Status) VALUES
('Apex Racing','London','Active'),
('Velocity Motorsport','Milan','Active');

INSERT INTO Driver (Name, Nationality, License_Status, Experience, Team_ID) VALUES
('Arjun Mehta','Indian','Valid',6,1),
('Liam Carter','British','Valid',8,1),
('Marco Rossi','Italian','Valid',5,2);

INSERT INTO Circuit (Circuit_Name, Location, Length, Laps) VALUES
('Silverstone Circuit','United Kingdom',5.891,52),
('Monza Circuit','Italy',5.793,53);

INSERT INTO Race (Race_Name, Race_Date, Season, Status, Circuit_ID) VALUES
('British Grand Prix','2026-07-12',2026,'Completed',1),
('Italian Grand Prix','2026-09-06',2026,'Completed',2);

INSERT INTO Race_Car (Model, Chassis_No, Engine_Type, Status, Team_ID, Driver_ID) VALUES
('AR-26','APX001','V6 Hybrid','Active',1,1),
('AR-26B','APX002','V6 Hybrid','Active',1,2),
('VM-26','VEL001','V6 Hybrid','Active',2,3);

INSERT INTO Engineer (Name, Specialization, Experience, Team_ID) VALUES
('Neeraj Kapoor','Aerodynamics',7,1),
('Sofia Bianchi','Power Unit',9,2);

INSERT INTO Pit_Crew (Name, Role, Experience, Team_ID) VALUES
('Kabir Singh','Tyre Specialist',4,1),
('Daniel Smith','Front Jack',6,1),
('Luca Ferri','Rear Jack',5,2);

INSERT INTO Sponsor (Sponsor_Name, Industry, Contact) VALUES
('SpeedTech','Technology','speedtech@example.com'),
('FuelMax','Energy','fuelmax@example.com');

INSERT INTO Car_Component (Name, Type, Manufacturer, Status) VALUES
('Front Wing','Aerodynamic','AeroWorks','Available'),
('Brake System','Braking','BrakePro','Available');

INSERT INTO Tyre (Compound, Manufacturer, `Condition`, Status) VALUES
('Soft','Pirelli','New','Available'),
('Medium','Pirelli','Good','Available');

INSERT INTO Maintenance_Record (`Date`, Description, Cost, Status, Car_ID) VALUES
('2026-06-20','Brake inspection and replacement',12500.00,'Completed',1),
('2026-08-15','Engine cooling system service',9800.00,'Completed',2);

INSERT INTO Driver_Race (Driver_ID, Race_ID, Entry_Status, Starting_Position, Participation_Date) VALUES
(1,1,'Entered',3,'2026-07-12'),
(2,1,'Entered',7,'2026-07-12'),
(3,2,'Entered',4,'2026-09-06');

INSERT INTO Race_Result (Position, Points, Fastest_Lap, Finish_Status, Race_ID, Driver_ID) VALUES
(2,18,TRUE,'Finished',1,1),
(6,8,FALSE,'Finished',1,2),
(3,15,FALSE,'Finished',2,3);

INSERT INTO Component_Assignment (Car_ID, Component_ID, Installation_Date, Removal_Date, Quantity) VALUES
(1,1,'2026-06-15',NULL,1),
(1,2,'2026-06-18',NULL,1);

INSERT INTO Car_Tyre (Car_ID, Tyre_ID, Installation_Date, Removal_Date, Tyre_Position) VALUES
(1,1,'2026-07-12','2026-07-12','Front'),
(1,2,'2026-07-12','2026-07-12','Rear');

INSERT INTO Sponsorship (Team_ID, Sponsor_ID, Amount, Start_Date, End_Date, Status) VALUES
(1,1,2500000.00,'2026-01-01','2026-12-31','Active'),
(2,2,1800000.00,'2026-01-01','2026-12-31','Active');


--> PHASE 3: BASIC VERIFICATION / JOIN QUERIES


SHOW TABLES;

SELECT d.Name AS Driver, t.Team_Name AS Team
FROM Driver d JOIN Racing_Team t ON d.Team_ID=t.Team_ID;

SELECT r.Race_Name, c.Circuit_Name, c.Location
FROM Race r JOIN Circuit c ON r.Circuit_ID=c.Circuit_ID;

SELECT rr.Result_ID, d.Name AS Driver, r.Race_Name, rr.Position, rr.Points
FROM Race_Result rr
JOIN Driver d ON rr.Driver_ID=d.Driver_ID
JOIN Race r ON rr.Race_ID=r.Race_ID;

SELECT rc.Car_ID, rc.Model, t.Team_Name, d.Name AS Driver
FROM Race_Car rc
JOIN Racing_Team t ON rc.Team_ID=t.Team_ID
LEFT JOIN Driver d ON rc.Driver_ID=d.Driver_ID;

SELECT t.Team_Name, s.Sponsor_Name, sp.Amount
FROM Sponsorship sp
JOIN Racing_Team t ON sp.Team_ID=t.Team_ID
JOIN Sponsor s ON sp.Sponsor_ID=s.Sponsor_ID;


--> PHASE 4: CURSORS, PROCEDURES, FUNCTIONS AND TRIGGERS


DROP PROCEDURE IF EXISTS sp_driver_points_cursor;
DROP PROCEDURE IF EXISTS sp_car_maintenance_cursor;
DROP PROCEDURE IF EXISTS sp_add_race_result;
DROP PROCEDURE IF EXISTS sp_update_sponsorship_status;
DROP FUNCTION IF EXISTS fn_driver_total_points;
DROP FUNCTION IF EXISTS fn_car_maintenance_cost;
DROP TRIGGER IF EXISTS trg_check_race_result;
DROP TRIGGER IF EXISTS trg_car_status_audit;

DELIMITER //

CREATE PROCEDURE sp_driver_points_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_driver_id INT;
    DECLARE v_driver_name VARCHAR(100);
    DECLARE v_points DECIMAL(10,2);

    DECLARE driver_cursor CURSOR FOR
        SELECT d.Driver_ID, d.Name, COALESCE(SUM(rr.Points), 0)
        FROM Driver d
        LEFT JOIN Race_Result rr ON d.Driver_ID = rr.Driver_ID
        GROUP BY d.Driver_ID, d.Name
        ORDER BY d.Driver_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS Driver_Points_Report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS Driver_Points_Report;
    CREATE TEMPORARY TABLE Driver_Points_Report (
        Driver_ID INT,
        Driver_Name VARCHAR(100),
        Total_Points DECIMAL(10,2)
    );

    OPEN driver_cursor;
    read_loop: LOOP
        FETCH driver_cursor INTO v_driver_id, v_driver_name, v_points;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO Driver_Points_Report
        VALUES (v_driver_id, v_driver_name, v_points);
    END LOOP;
    CLOSE driver_cursor;

    SELECT * FROM Driver_Points_Report ORDER BY Driver_ID;
END//

CREATE PROCEDURE sp_car_maintenance_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_car_id INT;
    DECLARE v_model VARCHAR(100);
    DECLARE v_records INT;
    DECLARE v_total_cost DECIMAL(12,2);

    DECLARE car_cursor CURSOR FOR
        SELECT rc.Car_ID, rc.Model,
               COUNT(m.Maintenance_ID),
               COALESCE(SUM(m.Cost), 0)
        FROM Race_Car rc
        LEFT JOIN Maintenance_Record m ON rc.Car_ID = m.Car_ID
        GROUP BY rc.Car_ID, rc.Model
        ORDER BY rc.Car_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS Car_Maintenance_Report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS Car_Maintenance_Report;
    CREATE TEMPORARY TABLE Car_Maintenance_Report (
        Car_ID INT,
        Car_Model VARCHAR(100),
        Maintenance_Records INT,
        Total_Cost DECIMAL(12,2)
    );

    OPEN car_cursor;
    read_loop: LOOP
        FETCH car_cursor INTO v_car_id, v_model, v_records, v_total_cost;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO Car_Maintenance_Report
        VALUES (v_car_id, v_model, v_records, v_total_cost);
    END LOOP;
    CLOSE car_cursor;

    SELECT * FROM Car_Maintenance_Report ORDER BY Car_ID;
END//

CREATE PROCEDURE sp_add_race_result(
    IN p_position INT,
    IN p_points DECIMAL(6,2),
    IN p_fastest_lap BOOLEAN,
    IN p_finish_status VARCHAR(30),
    IN p_race_id INT,
    IN p_driver_id INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_entry_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Race result could not be added';
    END;

    IF p_position IS NOT NULL AND p_position <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Position must be greater than zero';
    END IF;

    IF p_points < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Points cannot be negative';
    END IF;

    SELECT COUNT(*) INTO v_entry_count
    FROM Driver_Race
    WHERE Driver_ID = p_driver_id AND Race_ID = p_race_id;

    IF v_entry_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Driver is not entered in this race';
    END IF;

    START TRANSACTION;
    INSERT INTO Race_Result
        (Position, Points, Fastest_Lap, Finish_Status, Race_ID, Driver_ID)
    VALUES
        (p_position, p_points, p_fastest_lap,
         p_finish_status, p_race_id, p_driver_id);
    COMMIT;

    SET p_message = 'Race result added successfully';
END//

CREATE PROCEDURE sp_update_sponsorship_status(
    IN p_team_id INT,
    OUT p_updated_count INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_updated_count = -1;
    END;

    IF p_team_id IS NULL OR p_team_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Enter a valid team ID';
    END IF;

    UPDATE Sponsorship
    SET Status = 'Expired'
    WHERE Team_ID = p_team_id
      AND End_Date IS NOT NULL
      AND End_Date < CURDATE()
      AND Status = 'Active';

    SET p_updated_count = ROW_COUNT();
END//

CREATE FUNCTION fn_driver_total_points(p_driver_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0;

    IF p_driver_id IS NULL OR p_driver_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Enter a valid driver ID';
    END IF;

    SELECT COALESCE(SUM(Points), 0)
    INTO v_total
    FROM Race_Result
    WHERE Driver_ID = p_driver_id;

    RETURN v_total;
END//

CREATE FUNCTION fn_car_maintenance_cost(p_car_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_cost DECIMAL(12,2) DEFAULT 0;

    IF p_car_id IS NULL OR p_car_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Enter a valid car ID';
    END IF;

    SELECT COALESCE(SUM(Cost), 0)
    INTO v_cost
    FROM Maintenance_Record
    WHERE Car_ID = p_car_id;

    RETURN v_cost;
END//

CREATE TRIGGER trg_check_race_result
BEFORE INSERT ON Race_Result
FOR EACH ROW
BEGIN
    IF NEW.Points < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Points cannot be negative';
    END IF;

    IF NEW.Position IS NOT NULL AND NEW.Position <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Position must be greater than zero';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM Driver_Race
        WHERE Driver_ID = NEW.Driver_ID
          AND Race_ID = NEW.Race_ID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Driver is not entered in this race';
    END IF;
END//

CREATE TABLE IF NOT EXISTS Car_Status_Audit (
    Audit_ID INT PRIMARY KEY AUTO_INCREMENT,
    Car_ID INT NOT NULL,
    Old_Status VARCHAR(20),
    New_Status VARCHAR(20),
    Changed_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Car_ID) REFERENCES Race_Car(Car_ID)
)//

CREATE TRIGGER trg_car_status_audit
AFTER UPDATE ON Race_Car
FOR EACH ROW
BEGIN
    IF OLD.Status <> NEW.Status THEN
        INSERT INTO Car_Status_Audit (Car_ID, Old_Status, New_Status)
        VALUES (OLD.Car_ID, OLD.Status, NEW.Status);
    END IF;
END//

DELIMITER ;


-- PHASE 4: SAFE TEST COMMANDS

CALL sp_driver_points_cursor();
CALL sp_car_maintenance_cursor();

CALL sp_update_sponsorship_status(1, @updated);
SELECT @updated AS Updated_Records;

SELECT fn_driver_total_points(1) AS Driver_1_Total_Points;
SELECT Name, fn_driver_total_points(Driver_ID) AS Total_Points
FROM Driver;

SELECT fn_car_maintenance_cost(1) AS Car_1_Maintenance_Cost;
SELECT Car_ID, Model, fn_car_maintenance_cost(Car_ID) AS Maintenance_Cost
FROM Race_Car;

-- Audit trigger test: updates Car 1 to Maintenance, then back to Active.
UPDATE Race_Car SET Status = 'Maintenance' WHERE Car_ID = 1;
SELECT Audit_ID, Car_ID, Old_Status, New_Status, Changed_On
FROM Car_Status_Audit WHERE Car_ID = 1;
UPDATE Race_Car SET Status = 'Active' WHERE Car_ID = 1;
