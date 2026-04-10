use ITIProject
go;

				-- ================== Index ===============

-----------------INDEXES---------------------
---Student table indexes---

Create unique index idx_User_Name
on student(S_User_Name)

Create nonclustered index idx_student_enrollment 
    ON Student (Enrollment_ID);

---Instructor table indexes---
Create unique index  idx_instructor_username 
    ON Instructor (Ins_User_Name);

---Course table indexes---
Create nonclustered index idx_course_name 
    ON Course (Name);

---Exam table indexes---
Create nonclustered index idx_exam_course 
    ON Exam (Course_ID);

				-- ================ Views ================
-----Instructor Informations------
select * from ins_info_view
create or alter view ins_info_view
as
(
select i.ID AS Ins_ID,I.Name AS Ins_Name,d.Name AS Dept_Name,t.Name AS Track_Name,b.name AS Branch_Name,it.name AS Intake_name
from Instructor i join Instructor_Track ins_t
on
i.ID=ins_t.Instructor_ID
join Track t
on t.ID=ins_t.Track_ID
join Department d
on d.ID=t.Dept_ID
join Enrollment e
on t.ID=e.Track_ID
join Branch b
on b.ID=e.Branch_ID
join Intake it
on it.ID=e.Intake_ID
)
go;
-------Students Informations----
select * from stds_info_view
create view stds_info_view
as
(
select s.ID,s.Name[std_name],b.name[branch_name],t.name[track_name],i.name[intake_name]
from Student s join Enrollment e
on s.Enrollment_ID=e.ID
join Branch b on
b.ID=e.Branch_ID
join Track t
on t.ID=e.Track_ID
join Intake i
on i.ID=e.Intake_ID
)
go;
-----------Instructor_Courses_Informations--------
select * from Course_Instructor_View
CREATE VIEW Course_Instructor_View 
AS(
SELECT 
   ins.ID As Ins_id,
   ins.Name AS Ins_Name,
    c.Name AS Crs_Name,
    t.Year,
    t.Class
FROM
Instructor ins join Teaching t
on ins.ID=t.Instructor_ID
JOIN Course c 
ON c.ID=t.Course_ID 
)
go;
----------Course_Exam_Informations-------
select * from crs_exam_info
CREATE OR ALTER VIEW crs_exam_info
AS(
SELECT 
	c.ID AS Crs_ID,
    c.Name AS Crs_Name,
    e.ID AS Exam_ID,
    e.Type AS Exam_Type,
    e.Start_time,
    e.End_time,
    e.Degree As Exam_Degree,
    c.Min_Degree As Crs_Min_Degree,
    c.Max_Degree AS Crs_Max_Degree
    
FROM Exam e
JOIN Course c ON c.ID = e.Course_ID
)
go;
-----------questions_course_informations------
select * from Question_Pool_info_view
CREATE or Alter VIEW Question_Pool_info_view 
AS(
SELECT
   c.ID AS Crs_Id,
    c.Name AS Crs_Name,
    q.ID As Q_Id,
    q.Q_Text ,
    q.Type AS Q_Type,
    q.Correct_Answer
    
FROM Course c
JOIN Course_Question cq on
c.ID=cq.Course_ID
join Question q
on q.ID=cq.Question_ID
)

go;
-----------Question_Choices-----
select * from Question_Choices_view
Create or Alter VIEW Question_Choices_view
AS
(
SELECT 
    q.ID AS QuestionID,
    q.Q_Text ,
    ch.Choice_Text AS Choices,
    q.Correct_Answer AS Correct_Answer
   
FROM Choice ch
JOIN Question q ON q.ID = ch.Question_ID
where q.Type='ch'
)
go;
-------------Exam_Questions_Details-------
select * from Exam_SelectedQuestions_View
CREATE OR ALTER VIEW Exam_SelectedQuestions_View
AS
SELECT 
    c.Name AS Course_Name,
    ex.ID AS Exam_id,
    q.ID AS Question_id,
    q.Q_Text,
    q.Type AS Q_Type,
    teq.Question_Degree,
    teq.Allowing_Option,

    -- Choices as columns (only for MCQ)
    MAX(CASE WHEN ch.choice_order = 'A' THEN ch.Choice_Text END) AS Choice_A,
    MAX(CASE WHEN ch.choice_order = 'B' THEN ch.Choice_Text END) AS Choice_B,
    MAX(CASE WHEN ch.choice_order = 'C' THEN ch.Choice_Text END) AS Choice_C,
    MAX(CASE WHEN ch.choice_order = 'D' THEN ch.Choice_Text END) AS Choice_D

FROM Exam ex
JOIN Teaching_Exam_Question teq
    ON ex.ID = teq.Exam_ID
JOIN Question q
    ON q.ID = teq.Question_ID
JOIN Teaching t
    ON t.ID = teq.Teaching_ID
JOIN Course c
    ON c.ID = t.Course_ID

-- IMPORTANT: LEFT JOIN (not all questions have choices)
LEFT JOIN Choice ch
    ON ch.Question_ID = q.ID

GROUP BY 
    c.Name,
    ex.ID,
    q.ID,
    q.Q_Text,
    q.Type,
    teq.Question_Degree,
    teq.Allowing_Option;

GO;
-------------------Exam_Details---------
select * from exam_details_view
CREATE OR ALTER VIEW exam_details_view
AS(
SELECT 
    e.Course_ID,
    e.ID as[Exam_Id],
    e.Type,
    e.Start_Time,
    e.End_Time,
    e.Degree,
    t.Track_ID,
    en.Branch_ID,
    en.Intake_ID
FROM Exam e
JOIN Track_Exam t
    ON e.ID = t.Exam_ID 
JOIN Enrollment en 
    ON t.Track_ID = en.Track_ID
    );

--------------------- 
go;
Create or Alter View Branches_view
As
(
	Select * from Branch
);

go;
Create or Alter View Track_view
As
(
	Select * from Track
);

go;

Create or Alter View Intake_view
As
(
	Select * from Intake
);
go;

Create or Alter View Department_view
As
(
	Select * from Department
);

go;

Create or Alter View Enrollment_view
As
(
	Select * from Enrollment
);
go;

Create or Alter View Course_view
As
(
	Select * from Course
);

Create or Alter Question
select * from Branches_view
select * from Track_view
select * from Intake_view
select * from Course_view