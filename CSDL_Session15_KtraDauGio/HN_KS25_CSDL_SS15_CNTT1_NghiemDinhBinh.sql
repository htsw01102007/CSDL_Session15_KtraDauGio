CREATE DATABASE IF NOT EXISTS StudentManagement;
USE StudentManagement;

CREATE TABLE students(
	student_id VARCHAR(5) PRIMARY KEY,
	full_name VARCHAR(50) NOT NULL,
	c DEFAULT 0
);

CREATE TABLE subjects(
	subject_id VARCHAR(5) PRIMARY KEY,
	subject_name VARCHAR(50) NOT NULL,
	credits INT CHECK (credits > 0)
);

CREATE TABLE grades(
	student_id VARCHAR(5), 
    FOREIGN KEY (student_id) REFERENCES students(student_id),
	subject_id VARCHAR(5), 
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    PRIMARY KEY (student_id, subject_id),
	score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10)
);

CREATE TABLE grade_log(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
	student_id VARCHAR(5),
	FOREIGN KEY (student_id) REFERENCES students(student_id),
	old_score DECIMAL(4,2),
	new_score DECIMAL(4,2),
	change_date DATETIME DEFAULT CURRENT_TIMESTAMP
)

DELIMITER //
CREATE TRIGGER tg_check_score 
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
	IF NEW.score < 0 THEN
		UPDATE grades SET score = 0;
	ELSEIF NEW.score > 10 THEN
		UPDATE grades SET score = 10;
	END IF;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE add_sv02()
BEGIN
	START TRANSACTION;
	
    INSERT INTO students VALUES ('SV02', 'Ha Bich Ngoc', 5000000);
    
    COMMIT;
END //
DELIMITER ;

DELIMITER // 
CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
	INSERT INTO grade_log(student_id, old_score, new_score, change_date) VALUES 
    (student_id, OLD.score, NEW.score, NOW());
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_pay_tuition()
BEGIN
	DECLARE v_total_debt DECIMAL(10,2) ;
    SELECT total_debt INTO v_total_debt FROM student
    WHERE student_id = 'SV01';
	START TRANSACTION;
    UPDATE students SET total_debt = total_debt - 2000000;
    IF (v_total_debt - 2000000) < 0 THEN
		ROLLBACK;
	ELSE 
		COMMIT;
	END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
	IF OLD.score >= 4.0 THEN
		SIGNAL SQLSTATE "45000"
        SET MESSAGE_TEXT = "Thế mà lại hay";
	END IF;
END //
DELIMITER ;