                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               
Create DATABASE ITIDatabase2
ON 
PRIMARY
(
    NAME = ITIProjectDatabase_Primary,
    FILENAME = 'D:\newdata\ITIData_Primary.mdf',
	size = 100MB,
	MaxSize=1000MB,
	FileGrowth=50MB
),
FILEGROUP FG_Secondary
(
    NAME = ITIProjectDatabase_Secondary,
	FILENAME = 'D:\newdata\ITIData_Secondary.ndf',
	size = 10MB,
	MaxSize=100MB,
	FileGrowth=10MB
)
LOG ON
(
    NAME = ITIProjectDatabase_Log,
    FILENAME = 'D:\newdata\ITI_Log.ldf'
);


use ITIDatabase

	-------------- Users -----------------
Alter table Users
Add constraint UserRoleCheck check(U_Role in ('db_Admin','T_Mgr','Stu','Ins')) -- ########


Create table Users
(
--U_ID int Identity(1,1),
U_Name varchar(15),
U_Pass varchar(20),
U_Role varchar(30)

Constraint User_PK Primary Key(U_Name),
--Constraint UserName_Uniquness Unique(U_Name),
Constraint UserPass_length check(Len(U_Pass)>=6),
constraint UserRoleCheck check(U_Role in ('db_Admin','T_Mgr','Stu','Ins')) -- ########
)

		--------------------- Branch ------------------
Create table Branch
(
	ID int Identity(1,1),
	Name varchar(50),
	Location varchar(50),

	Constraint Branch_PK Primary Key(ID),
	--Constraint BranchName_Uniquness Unique(Name),
)


		----------------- Department -------------------
CREATE TABLE Department
(
    ID INT IDENTITY(1,1),
    Name VARCHAR(50),

    CONSTRAINT Dept_PK PRIMARY KEY(ID),
    CONSTRAINT Dept_Name_UQ UNIQUE(Name)
) 
		--------------------- Track -----------------
CREATE TABLE Track
(
    ID INT IDENTITY(1,1),
    Name VARCHAR(50),
    Dept_ID INT,

    CONSTRAINT Track_PK PRIMARY KEY(ID),
    CONSTRAINT Track_Dept_FK FOREIGN KEY(Dept_ID) REFERENCES Department(ID)
	on Update cascade -- #########
	on Delete set null
) 

		---------------------- Intake ---------------------
CREATE TABLE Intake
(
    ID INT IDENTITY(1,1),
    Name VARCHAR(50),
    Start_Date DATE,
    End_Date DATE,

    CONSTRAINT Intake_PK PRIMARY KEY(ID),
	Constraint Intake_Date_Check check(Start_Date < End_Date) -- ###########
)

		 ------------- Enrollment ----------------
CREATE TABLE Enrollment
(
    ID INT IDENTITY(1,1),
    Branch_ID INT,
    Track_ID INT,
    Intake_ID INT,

    CONSTRAINT Enroll_PK PRIMARY KEY(ID),
    CONSTRAINT Enroll_Branch_FK FOREIGN KEY(Branch_ID) REFERENCES Branch(ID)
		on Delete cascade -- ########
		on update cascade,
    CONSTRAINT Enroll_Track_FK FOREIGN KEY(Track_ID) REFERENCES Track(ID)
		on Delete cascade -- #########
		on update cascade,
    CONSTRAINT Enroll_Intake_FK FOREIGN KEY(Intake_ID) REFERENCES Intake(ID)
		on Delete cascade -- #########
		on update cascade
) 

		---------------- Student ---------------------
CREATE TABLE Student
(
    ID INT IDENTITY(1,1),
    Name VARCHAR(50),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    S_User_Name varchar(15), -- ######## instead of U_ID
    Enrollment_ID INT,

    CONSTRAINT Student_PK PRIMARY KEY(ID),
    CONSTRAINT Student_User_FK FOREIGN KEY(S_User_Name) REFERENCES Users(U_Name)
		on Delete set null -- ###
		on Update cascade, 
    CONSTRAINT Student_Enroll_FK FOREIGN KEY(Enrollment_ID) REFERENCES Enrollment(ID)
		on Delete cascade
		on Update cascade,	
	Constraint Student_Email_Unique unique(Email) -- #######
) 

		------------- Instructor ---------------

CREATE TABLE Instructor
(
    ID INT IDENTITY(1,1),
    Name VARCHAR(50),
    Email VARCHAR(100),
    Phone VARCHAR(20),
	Ins_User_Name varchar(15), 
    

    CONSTRAINT Inst_PK PRIMARY KEY(ID),
    CONSTRAINT Inst_User_FK FOREIGN KEY(Ins_User_Name) REFERENCES Users(U_Name)
		on Delete set null
		on Update cascade,
	Constraint Instructor_Email_Unique unique(Email)


) 
		----------- Course --------------------
CREATE TABLE Course
(
    ID INT IDENTITY(1,1),
    Name VARCHAR(50),
    Description VARCHAR(200),
    Min_Degree INT,
    Max_Degree INT,

    CONSTRAINT Course_PK PRIMARY KEY(ID),
	Constraint Course_Min_Max_Degree_Check check(Min_Degree < Max_Degree) -- ######
) 

 -------------- Exam ----------------- without degree check
Create TABLE Exam
(
    ID INT IDENTITY(1,1),
    Type VARCHAR(20),
    Start_Time TIME,
    End_Time TIME,
    Degree INT, 
    Course_ID INT,

    CONSTRAINT Exam_PK PRIMARY KEY(ID),
    CONSTRAINT Exam_Course_FK FOREIGN KEY(Course_ID) 
	REFERENCES Course(ID)
		On Delete cascade
		on Update cascade,
	CONSTRAINT Exam_Time_Length Check(Start_Time < End_Time), -- ###
	Constraint Exam_Type check(Type in ('e','c')) --########  e--> exam , c--> corrective 

			-- ********* Degree Constraint   ***********
	-- triger on insert Question to exam that q_Degree between maxdegree , min degree of course 
	-- Degree = QuestionDegree of All not option Questions of the exam -- function or stored_Peocedure
)


		------------------ Question --------------
CREATE TABLE Question
(
    ID INT IDENTITY(1,1),
    Q_Text VARCHAR(255),
    Type VARCHAR(20),
   -- Mark INT, -- need to delete
    Correct_Answer VARCHAR(10), --## size
    --Best_Accepted_Answer VARCHAR(1000), --## size

    CONSTRAINT Question_PK PRIMARY KEY(ID),
	Constraint Question_Type check(Type in ('ch','TF')) --##### ch --> choose, TF--> True or False, QT--> Queston Text 
)

		---------------- choice -------------------

Create TABLE Choice
(
    ID INT IDENTITY(1,1), 
    Choice_Text VARCHAR(255),
   -- Is_Correct BIT,
    Question_ID INT, 
	choice_order char, -- ####################

    CONSTRAINT Choice_PK PRIMARY KEY(ID,Question_ID),
    CONSTRAINT Choice_Q_FK FOREIGN KEY(Question_ID) REFERENCES Question(ID)
	on Update Cascade -- ##########
	on Delete Cascade
	
			-- ******** Is-Correct Constraint *******
	-- check that QuestionID has at least one Is_Correct be true &&
	-- Question_ID has at least 2 choices and less than or equal 5 choices

) 

-- =============================== Relattions =========================

		---------------- Instructor_Track -------------------
Create TABLE Instructor_Track
(
    Instructor_ID INT,
    Track_ID INT,

    CONSTRAINT InstTrack_PK PRIMARY KEY(Instructor_ID, Track_ID),
    CONSTRAINT InstTrack_Inst_FK FOREIGN KEY(Instructor_ID) REFERENCES Instructor(ID)
		on Delete cascade
		on Update cascade,
    CONSTRAINT InstTrack_Track_FK FOREIGN KEY(Track_ID) REFERENCES Track(ID)
		on Delete cascade
		on Update cascade
) ON FG_Secondary

		--------------------- Track_Course ----------------
CREATE TABLE Track_Course
(
    Track_ID INT,
    Course_ID INT,

    CONSTRAINT TrackCourse_PK PRIMARY KEY(Track_ID, Course_ID),
    CONSTRAINT TC_Track_FK FOREIGN KEY(Track_ID) REFERENCES Track(ID)
		on Delete cascade
		on Update cascade,
    CONSTRAINT TC_Course_FK FOREIGN KEY(Course_ID) REFERENCES Course(ID)
		on Delete cascade
		on Update cascade
) ON FG_Secondary

		--------------------- Track_Exam ------------------------
Create TABLE Track_Exam
(
    Track_ID INT,
    Exam_ID INT,

    CONSTRAINT TrackExam_PK PRIMARY KEY(Track_ID, Exam_ID),
    CONSTRAINT TE_Track_FK FOREIGN KEY(Track_ID) REFERENCES Track(ID)
		on Delete cascade
		on Update cascade,
    CONSTRAINT TE_Exam_FK FOREIGN KEY(Exam_ID) REFERENCES Exam(ID)
		on Delete cascade
		on Update cascade
) ON FG_Secondary

		----------------------- Student_Exam ------------------

CREATE TABLE Student_Exam
(
    Student_ID INT,
    Exam_ID INT,
    Result INT,

    CONSTRAINT StudentExam_PK PRIMARY KEY(Student_ID, Exam_ID),
    CONSTRAINT SE_Student_FK FOREIGN KEY(Student_ID) REFERENCES Student(ID)
		on Delete cascade
		on Update cascade,
    CONSTRAINT SE_Exam_FK FOREIGN KEY(Exam_ID) REFERENCES Exam(ID)
		on Delete cascade
		on Update cascade
		------------ Result --------------
		--Result = StudentID , ExamID ,Each Question 
	
) ON FG_Secondary




	-------------------------- Student_Question -------------------
CREATE TABLE Student_Question
(
    Student_ID INT,
    Question_ID INT,
    Answer VARCHAR(255),

    CONSTRAINT SQ_PK PRIMARY KEY(Student_ID, Question_ID),
    CONSTRAINT SQ_Student_FK FOREIGN KEY(Student_ID) REFERENCES Student(ID)
		on Delete cascade
		on Update cascade,
    CONSTRAINT SQ_Question_FK FOREIGN KEY(Question_ID) REFERENCES Question(ID)
		on Delete cascade
		on Update cascade
	
	-- ************ Answer *************** does has constraint or not
	--- if Question  not option ---> Answer shouldn't be null
	--- if Question Type is True or false -----> Answer should be T or F
	--- if Question Type is choose -----> Answer should be at least one choice 
							--- OR
				--Keep it without constraint , and just minus the Q-degree
) ON FG_Secondary

		-------------------------- Course_Question -------------------
CREATE TABLE Course_Question
(
    Course_ID INT,
    Question_ID INT,

    CONSTRAINT CQ_PK PRIMARY KEY(Course_ID, Question_ID),
    CONSTRAINT CQ_Course_FK FOREIGN KEY(Course_ID) REFERENCES Course(ID)
		on Delete cascade
		on Update cascade,
    CONSTRAINT CQ_Question_FK FOREIGN KEY(Question_ID) REFERENCES Question(ID)
		on Delete cascade
		on Update cascade
) ON FG_Secondary

		------------------------ Teaching ==> Course_Instructor -------------------
CREATE TABLE Teaching
(
    ID INT IDENTITY(1,1),
    Course_ID INT,
    Instructor_ID INT,
    Year INT, 
    Class VARCHAR(20),

    CONSTRAINT Teaching_PK PRIMARY KEY(ID),
    CONSTRAINT Teach_Course_FK FOREIGN KEY(Course_ID) REFERENCES Course(ID)
		on Delete Cascade
		on Update cascade,
    CONSTRAINT Teach_Inst_FK FOREIGN KEY(Instructor_ID) REFERENCES Instructor(ID)
		on Delete Cascade
		on Update cascade
		
) ON FG_Secondary

		-------------------- Teaching_Exam_Question -------------------- 




CREATE TABLE Teaching_Exam_Question
(
    Teaching_ID INT,
    Exam_ID INT,
    Question_ID INT,
    Question_Degree INT,
    Allowing_Option BIT,

    CONSTRAINT TEQ_PK PRIMARY KEY(Teaching_ID, Exam_ID, Question_ID),

    CONSTRAINT TEQ_Teach_FK FOREIGN KEY(Teaching_ID) 
        REFERENCES Teaching(ID),

    CONSTRAINT TEQ_Exam_FK FOREIGN KEY(Exam_ID) 
        REFERENCES Exam(ID),
        

    CONSTRAINT TEQ_Q_FK FOREIGN KEY(Question_ID) 
        REFERENCES Question(ID)
        
) ON FG_Secondary;




	--	================== Functions =================
-- Sum of all Not option Question Degrees


Go;
create function GetNotOptionQuestionsDegrees(@ExamID int) -- compare this with min and max degree in course
returns int
begin
	declare @result int
	select @result=sum(Question_Degree)
	from Teaching_Exam_Question teq 
	where teq.Exam_ID=@ExamID and  teq.Allowing_Option=0;

	return @result
end

Go;
create function GetAllQuestionsDegrees(@ExamID int) --  compare result student with it
returns int
begin
	declare @result int
	select @result=sum(Question_Degree)
	from Teaching_Exam_Question teq 
	where teq.Exam_ID=@ExamID;

	return @result
end




