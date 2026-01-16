/*
 * DATABASE SETUP - SESSION 15 EXAM
 * Database: StudentManagement
 */

DROP DATABASE IF EXISTS StudentManagement;
CREATE DATABASE StudentManagement;
USE StudentManagement;

-- =============================================
-- 1. TABLE STRUCTURE
-- =============================================

-- Table: Students
CREATE TABLE Students (
    StudentID CHAR(5) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    TotalDebt DECIMAL(10,2) DEFAULT 0
);

-- Table: Subjects
CREATE TABLE Subjects (
    SubjectID CHAR(5) PRIMARY KEY,
    SubjectName VARCHAR(50) NOT NULL,
    Credits INT CHECK (Credits > 0)
);

-- Table: Grades
CREATE TABLE Grades (
    StudentID CHAR(5),
    SubjectID CHAR(5),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_Grades_Students FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID) REFERENCES Subjects(SubjectID)
);

-- Table: GradeLog
CREATE TABLE GradeLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID CHAR(5),
    OldScore DECIMAL(4,2),
    NewScore DECIMAL(4,2),
    ChangeDate DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- 2. SEED DATA
-- =============================================

-- Insert Students
INSERT INTO Students (StudentID, FullName, TotalDebt) VALUES 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

-- Insert Subjects
INSERT INTO Subjects (SubjectID, SubjectName, Credits) VALUES 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

-- Insert Grades
INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB01', 8.5), -- Passed
('SV03', 'SB02', 3.0); -- Failed

-- End of File
-- Phan A 
-- cau 1 
delimiter //
create trigger tg_checkscore
before insert on grades
for each row
begin
    if new.score < 0 then
        set new.score = 0;
    elseif new.score > 10 then
        set new.score = 10;
    end if;
end;
//
delimiter ;
insert into grades(StudentID, SubjectID, Score)
values 
  ('SV01', 'SB03', -2);
select * from grades ;


-- bai 2 
start transaction ;
insert into students(StudentID, FullName)
value 
   ('SV02', 'Ha Bich Ngoc');
update  students 
set TotalDebt = 5000000
where StudentID = 'SV02';
commit ; 

select * from students;
  
-- Phan B 
-- cau 3 
delimiter //
create trigger tg_loggradeupdate
after update on grades
for each row
begin
    if old.score <> new.score then
        insert into gradelog (studentid, oldscore, newscore, changedate)
        values (old.studentid, old.score, new.score, now());
    end if;
end //
delimiter ;
drop trigger  tg_LogGradeUpdate;

update grades 
set Score = 10
where StudentID = 'SV01' and SubjectID = 'SB03';
select * from  grades 


-- cau 4 
delimiter //
create procedure sp_paytuition()
begin
    start transaction;
    update students
    set totaldebt = totaldebt - 2000000
    where studentid = 'sv01';
    if (select totaldebt from students where studentid = 'sv01') < 0 then
        rollback;
    else
        commit;
    end if;
end//
delimiter ;
call sp_paytuition();
select * from students;

-- phan C
-- cau 5
delimiter //
create trigger tg_preventpassupdate
before update on grades
for each row
begin
    if old.score >= 4.0 then
        signal sqlstate '45000'
        set message_text = 'sinh vien da qua mon, khong duoc phep sua diem';
    end if;
end//
delimiter ;
update grades 
set Score = 7
where StudentID = 'SV01' and SubjectID = 'SB01';


-- cau 6 
delimiter //
create procedure sp_DeleteStudentGrade(in p_StudentID char(5), in  p_SubjectID char(5))
begin 
    start transaction;
    insert into gradelog (studentid, oldscore, newscore, changedate)
    select studentid, score, null, now()
    from grades
    where studentid = p_studentid
      and subjectid = p_subjectid;
    delete from grades
    where studentid = p_studentid
      and subjectid = p_subjectid;
    if row_count() = 0 then
        rollback;
    else
        commit;
    end if;
end //
delimiter //


insert into subjects (subjectid, subjectname, credits)
values ('sb02', 'lap trinh java', 4);
insert into grades (studentid, subjectid, score)
values ('sv01', 'sb02', 3.5);

call sp_deletestudentgrade('sv01', 'sb02');
select * from grades;
call sp_deletestudentgrade('sv01', 'sb99');





