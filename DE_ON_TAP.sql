CREATE DATABASE final_review;
USE final_review;

CREATE TABLE teams (
	team_id INT PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(100) NOT NULL,
    hq_country VARCHAR(50) NOT NULL,
    budget_cap DECIMAL(15,2) NOT NULL,
    current_rank INT DEFAULT 0
);

CREATE TABLE drivers (
	driver_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    driver_number INT NOT NULL UNIQUE,
    nationality VARCHAR(50) NOT NULL,
    annual_salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    CONSTRAINT FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

CREATE TABLE constructors_championship (
	championship_id INT PRIMARY KEY AUTO_INCREMENT,
    seasoon_year YEAR NOT NULL,
    team_id INT,
    total_points DECIMAL(5,1) DEFAULT 0.0,
    CONSTRAINT FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

CREATE TABLE races (
	race_id INT PRIMARY KEY AUTO_INCREMENT,
    race_name VARCHAR(100) NOT NULL,
    circuit_name VARCHAR(100) NOT NULL,
    race_date DATETIME NOT NULL,
    race_status VARCHAR(30) DEFAULT 'Scheduled'
);

CREATE TABLE race_results (
	result_id INT PRIMARY KEY AUTO_INCREMENT,
    driver_id INT,
    race_id INT,
    grid_position INT NOT NULL,
    finish_position INT NOT NULL,
    points_earned DECIMAL(4,1) DEFAULT 0.0,
    fastest_lap_speed DECIMAL(5,2) DEFAULT 0.00,
    
    CONSTRAINT FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    CONSTRAINT FOREIGN KEY (race_id) REFERENCES races(race_id)
);

-- câu 1:
INSERT INTO teams (team_id,team_name,hq_country,budget_cap,current_rank) VALUES
(NULL, 'Red Bull Racing', 'Áo', 860000000, 1),
(NULL, 'Mercedes', 'Đức', 250000000, 5),
(NULL, 'Ferrari', 'Ý', 360000000, 3),
(NULL, 'McLaren', 'Anh', 96000000, DEFAULT),
(NULL, 'Aston Martin', 'Anh', 159000000, 12);

INSERT INTO drivers (driver_id,full_name,driver_number,nationality,annual_salary,team_id) VALUES
(NULL, 'Max Verstappen', 1,'Hà Lan',  8700000000, 1),
(NULL, 'Lewis Hamilton', 44,'Anh',  2480000000, 3),
(NULL, 'Charles Leclerc', 16,'Monaco',  5750000000, 2),
(NULL, ' Lando Norris', 4,'Anh',  1790000000, 1),
(NULL, 'Fernando Alonso', 14,'Tây Ban Nha',  8200000000, 5);

INSERT INTO constructors_championship (championship_id,seasoon_year,team_id,total_points) VALUES
(NULL, 2026, 1, 9924.4),
(NULL, 2026, 2, 7026.4),
(NULL, 2026, 3, 8944.4),
(NULL, 2026, 5, 6958.4),
(NULL, 2026, 1, 5924.4);

INSERT INTO races (race_id, race_name, circuit_name, race_date, race_status) VALUES
(NULL, 'Bahrain GP', 'Bahrain International Circuit', '2026-03-10 15:00:00', 'Completed'),
(NULL, 'Monaco GP', 'Circuit de Monaco', '2026-05-24 14:00:00', 'Completed'),
(NULL, 'Silverstone GP', 'Silverstone Circuit', '2026-07-12 14:00:00', 'Completed'),
(NULL, 'Suzuka GP', 'Suzuka International Racing Course', '2026-10-04 13:00:00', 'Completed'),
(NULL, 'Monza GP', 'Autodromo Nazionale Monza', '2026-09-06 14:00:00', 'Completed');

INSERT INTO race_results (result_id, driver_id, race_id, grid_position, finish_position, points_earned, fastest_lap_speed) VALUES
-- Bahrain GP
(NULL, 1, 1, 1, 1, 25.0, 241.35),   -- Max Verstappen thắng, fastest lap > 240 km/h
(NULL, 2, 1, 3, 2, 18.0, 238.20),
(NULL, 3, 1, 5, 5, 10.0, 235.00),
(NULL, 4, 1, 7, 0, 0.0, 0.00),      -- Lando Norris bỏ cuộc
(NULL, 5, 1, 2, 3, 15.0, 239.80),

-- Monaco GP
(NULL, 1, 2, 2, 1, 25.0, 240.50),
(NULL, 2, 2, 1, 4, 12.0, 237.00),
(NULL, 3, 2, 3, 2, 18.0, 239.00),
(NULL, 4, 2, 4, 5, 10.0, 236.50),
(NULL, 5, 2, 5, 0, 0.0, 0.00),      -- Alonso bị phạt, không có điểm

-- Silverstone GP
(NULL, 1, 3, 1, 1, 26.0, 242.10),   -- fastest lap > 240 km/h
(NULL, 2, 3, 2, 3, 15.0, 239.00),
(NULL, 3, 3, 4, 2, 18.0, 240.00),
(NULL, 4, 3, 5, 4, 12.0, 238.00),
(NULL, 5, 3, 3, 0, 0.0, 0.00);      -- Alonso bỏ cuộc


-- CÂU 2 (UPDATE & DELETE):
SET SQL_SAFE_UPDATES = 0;

UPDATE drivers d
JOIN (
    SELECT driver_id 
    FROM race_results 
    GROUP BY driver_id 
    HAVING AVG(points_earned) > 15.0
) r ON d.driver_id = r.driver_id
SET d.annual_salary = d.annual_salary * 1.1
WHERE d.nationality = 'Anh';

DELETE FROM race_results 
WHERE finish_position > 20;

-- PHẦN 3: CÂU 1:
SELECT full_name, driver_number, nationality 
FROM drivers 
WHERE annual_salary > 20000000 OR nationality = 'Hà Lan';

-- PHẦN 3: CÂU 2:
SELECT team_name, hq_country 
FROM teams 
WHERE current_rank BETWEEN 1 AND 3 
  AND (hq_country LIKE 'M%' OR hq_country LIKE 'G%');

-- PHẦN 3: CÂU 3:
SELECT race_id, race_name, race_date 
FROM races 
ORDER BY race_date DESC 
LIMIT 2 OFFSET 2;

-- PHẦN 4: CÂU 1:
SELECT 
    d.full_name, 
    t.team_name, 
    SUM(r.points_earned) AS total_points, 
    MAX(r.fastest_lap_speed) AS max_fastest_lap_speed
FROM drivers d
JOIN teams t ON d.team_id = t.team_id
LEFT JOIN race_results r ON d.driver_id = r.driver_id
GROUP BY d.driver_id, d.full_name, t.team_name;

-- PHẦN 4: CÂU 2:
SELECT 
    t.team_name, 
    SUM(r.points_earned) AS total_team_points
FROM teams t
JOIN drivers d ON t.team_id = d.team_id
JOIN race_results r ON d.driver_id = r.driver_id
GROUP BY t.team_id, t.team_name
HAVING SUM(r.points_earned) > 50;

-- PHẦN 4: CÂU 3:
SELECT driver_id, full_name, annual_salary 
FROM drivers 
WHERE annual_salary = (SELECT MAX(annual_salary) FROM drivers);

-- PHẦN 5: CÂU 1:
CREATE INDEX idx_driver_perf ON race_results (finish_position, points_earned);

-- PHẦN 5: CÂU 2:
CREATE VIEW view_team_financials AS
SELECT 
    t.team_name, 
    COUNT(d.driver_id) AS total_drivers, 
    SUM(d.annual_salary) AS total_salary_budget
FROM teams t
JOIN drivers d ON t.team_id = d.team_id
WHERE d.annual_salary > 0
GROUP BY t.team_id, t.team_name;

-- PHẦN 6: CÂU 1:
DELIMITER //
CREATE TRIGGER tg_reward_driver_salary
AFTER INSERT ON race_results
FOR EACH ROW
BEGIN
    IF NEW.points_earned > 25 THEN
        UPDATE drivers 
        SET annual_salary = annual_salary + 50000 
        WHERE driver_id = NEW.driver_id;
    END IF;
END //
DELIMITER ;

-- PHẦN 6: CÂU 2:
DELIMITER //
CREATE TRIGGER tg_update_constructors_points
AFTER UPDATE ON races
FOR EACH ROW
BEGIN
    DECLARE v_winner_team_id INT;
    
    IF NEW.race_status = 'Finished' AND OLD.race_status <> 'Finished' THEN
        SELECT d.team_id INTO v_winner_team_id
        FROM race_results rr
        JOIN drivers d ON rr.driver_id = d.driver_id
        WHERE rr.race_id = NEW.race_id AND rr.finish_position = 1
        LIMIT 1;
        
        IF v_winner_team_id IS NOT NULL THEN
            UPDATE constructors_championship 
            SET total_points = total_points + 10.0 
            WHERE team_id = v_winner_team_id AND seasoon_year = YEAR(NEW.race_date);
        END IF;
    END IF;
END //
DELIMITER ;

-- PHẦN 7: CÂU 1:
DELIMITER //
CREATE PROCEDURE proc_evaluate_driver(
    IN p_driver_id INT
)
BEGIN
    DECLARE v_total_points DECIMAL(5,1) DEFAULT 0.0;
    
    SELECT COALESCE(SUM(points_earned), 0) INTO v_total_points 
    FROM race_results 
    WHERE driver_id = p_driver_id;
    
    IF v_total_points > 100 THEN
        SELECT 'World Champion Class' AS driver_evaluation;
    ELSEIF v_total_points BETWEEN 50 AND 100 THEN
        SELECT 'Podium Contender' AS driver_evaluation;
    ELSE
        SELECT 'Midfield Driver' AS driver_evaluation;
    END IF;
END //
DELIMITER ;

-- PHẦN 7: CÂU 2:
DELIMITER //
CREATE PROCEDURE proc_transfer_driver(
    IN p_driver_id INT,
    IN p_new_team_id INT
)
BEGIN
    DECLARE v_old_team_id INT;
    DECLARE v_driver_salary DECIMAL(12,2);
    DECLARE v_new_team_budget_cap DECIMAL(15,2);
    DECLARE v_new_team_current_salary DECIMAL(15,2);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;
        
        CREATE TABLE IF NOT EXISTS driver_transfer_history (
            history_id INT PRIMARY KEY AUTO_INCREMENT,
            driver_id INT,
            old_team_id INT,
            new_team_id INT,
            transfer_date DATETIME DEFAULT CURRENT_TIMESTAMP
        );

        SELECT team_id, annual_salary INTO v_old_team_id, v_driver_salary 
        FROM drivers 
        WHERE driver_id = p_driver_id;

        SELECT budget_cap INTO v_new_team_budget_cap 
        FROM teams 
        WHERE team_id = p_new_team_id;

        SELECT COALESCE(SUM(annual_salary), 0) INTO v_new_team_current_salary 
        FROM drivers 
        WHERE team_id = p_new_team_id;

        IF (v_new_team_current_salary + v_driver_salary) > v_new_team_budget_cap THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Vượt quá giới hạn quỹ lương của đội đua mới!';
        ELSE
            UPDATE drivers 
            SET team_id = p_new_team_id 
            WHERE driver_id = p_driver_id;

            INSERT INTO driver_transfer_history (driver_id, old_team_id, new_team_id) 
            VALUES (p_driver_id, v_old_team_id, p_new_team_id);
            
            COMMIT;
        END IF;

END //
DELIMITER ;



