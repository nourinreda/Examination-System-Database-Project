USE ITIDatabase;
GO
-- ======================================
          -- Test Functions
-- ======================================
select dbo.GetNotOptionQuestionsDegrees(1) 
select * from dbo.GetQuestionChoices(1)
select dbo.GetQuestionCorrectAnswer(1)
select dbo.CompareStudentQuestionAnswer(1,1)
select * from dbo.GetExamQuestions(1)
select dbo.CalculateStudentExamResult(1,1)
-- ======================================
          -- Test Trigger
-- ======================================

insert into exam(Type,Start_Time,End_Time,Degree,Course_ID)
values('c','2026-03-01 00:00:00.000','2026-05-01 00:00:00.000',200,1) --max degree of course=100

insert into Teaching_Exam_Question(Teaching_ID,Exam_ID,Question_ID,Question_Degree,Allowing_Option)
values(1,2,1,90,0)

-- ======================================
          --  Test Views 
-- ======================================
select * from ins_info_view
select * from stds_info_view
select * from Course_Instructor_View
select * from crs_exam_info
select * from Question_Pool_info_view
select * from Question_Choices_view
select * from Exam_SelectedQuestions_View
select * from exam_details_view
-- ======================================
--      --- Test Procedures
-- ======================================
-- ======================================
-- Add Branches
-- ======================================
EXEC AddBranchsp 'MinyaBranch','Minya';
EXEC AddBranchsp 'GizaBranch','Giza';

-- ======================================
-- Add Departments
-- ======================================
EXEC AddDepartmentsp 'Software Engineering';
EXEC AddDepartmentsp 'Cyber Security';

-- ======================================
-- Add Tracks
-- ======================================
EXEC AddTracksp 'Flutter', 1;
EXEC AddTracksp 'AndroidDeveloper', 2;
select * from track

-- ======================================
-- Add Intakes
-- ======================================
EXEC AddIntakesp 'Intake50','2026-01-01','2026-06-01';
EXEC AddIntakesp 'Intake51','2026-07-01','2026-12-31';
select * from Intake
-- ======================================
-- Add Users
-- ======================================

EXEC Add_Users 'ayaBelal_user','Pass123','Stu'; 
EXEC Add_Users 'Ahmed_User','12345','Stu'
        
-- ======================================
-- Add Students
-- ======================================

EXEC AddStudentsp 'Aya Belal','aya1@mail.com','0111111111',1,'ayaB_user';

-- ======================================
-- Add Instructors
-- ======================================

select * from Instructor
EXEC AddInstructorsp 'Omar','O@mail.com','0123456789','Omar_user';

-- ======================================
-- AssignInstructorToTracksp
-- ======================================

Exec AssignInstructorToTracksp 1003,1

-- ======================================
--  Add Courses & Questions
-- ======================================

-- For simplicity, assume Course_ID = 1 already exists
EXEC AddQuestionsp 'What is SQL?','ch','A',1;
EXEC AddQuestionsp 'Is SQL Programming Language','TF','F',1;

select * from Question

-- Add MCQ choices
EXEC AddChoice 1,'Programming Language',A;
EXEC AddChoice 1,'Database',B;
EXEC AddChoice 1,'Markup Language',c;

select * from Choice

-- ======================================
--Create Exam
-- ======================================

EXEC CreateExam 'e','2026-04-01 10:00','2026-04-01 12:00',100,1;

-- ======================================
-- Add Questions to Exam
-- ======================================

EXEC AddManualQuestion 3,1,50;
EXEC AddManualQuestion 3,1,2;

-- ======================================
-- Link Exam to Track
-- ======================================

EXEC LinkExamToTrack 3,1,1,1;

-- ======================================
--Assign Student to Exam
-- ======================================

EXEC Inst_AssignStudentToExam 1002,3;

-- ======================================
--  Student Actions
-- ======================================

-- View My Exams
EXEC ViewMyExams ;

-- Get Exam Questions


EXEC GetExamQuestionssp 1;

-- Get Choices for Question 1
EXEC GetChoicesForQuestion 1;

-- Submit Answers
EXEC SubmitAnswer 1,1,'A';
EXEC SubmitAnswer 3,2,'T';

-- View Student Result
EXEC ViewMyResult 1;

-- ======================================
--  Instructor Views Exam Results
-- ======================================

EXEC ViewExamResults 2;

