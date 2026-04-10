

use ITIDatabase;
Go;
CREATE OR ALTER PROCEDURE AddBranchsp
    @Name       VARCHAR(100),
    @Location   VARCHAR(200)
AS
BEGIN
    INSERT INTO Branch (Name, Location) VALUES (@Name, @Location);
	
END;
GO

		------------ AddDepartmentsp----------- 

CREATE OR ALTER PROCEDURE AddDepartmentsp
    @Name NVARCHAR(100)
AS
BEGIN
    INSERT INTO Department (Name) VALUES (@Name);
END;
GO
		------------- AddTracksp --------------
CREATE OR ALTER PROCEDURE AddTracksp
    @Name       NVARCHAR(100),
    @Dept_ID    INT
AS
BEGIN
 IF NOT EXISTS (SELECT 1 FROM Department WHERE ID = @Dept_ID)
    BEGIN
        RAISERROR('Department not found.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Track (Name, Dept_ID) VALUES (@Name, @Dept_ID);
END;
GO

		-------------- AddCoursesp -----------------
CREATE OR ALTER PROCEDURE AddCoursesp
    @Name           VARCHAR(50),
    @Description    VARCHAR(200),
    @Min_Degree     INT,
    @Max_Degree     INT
AS
BEGIN
    -- Validate Min and Max Degree
    IF (@Min_Degree >= @Max_Degree)
    BEGIN
        RAISERROR('Min_Degree must be less than Max_Degree.', 16, 1);
        RETURN;
    END

    -- Optional: prevent duplicate course names
    IF EXISTS (SELECT 1 FROM Course WHERE Name = @Name)
    BEGIN
        RAISERROR('Course already exists.', 16, 1);
        RETURN;
    END

    -- Insert course
    INSERT INTO Course (Name, Description, Min_Degree, Max_Degree)
    VALUES (@Name, @Description, @Min_Degree, @Max_Degree);
END;
GO


			----------- AssignCourseToTrackSp -------
			
CREATE OR ALTER PROCEDURE AssignCourseToTrackSp
    @Track_ID INT,
    @Course_ID INT
AS
BEGIN
    -- Check Track exists
    IF NOT EXISTS (SELECT 1 FROM Track WHERE ID = @Track_ID)
    BEGIN
       Print 'Track not found.';
    END

    -- Check Course exists
    IF NOT EXISTS (SELECT 1 FROM Course WHERE ID = @Course_ID)
    BEGIN
       print 'Course not found.';
    END

    -- Prevent duplicate ???????
    IF EXISTS (
        SELECT 1 
        FROM Track_Course 
        WHERE Track_ID = @Track_ID AND Course_ID = @Course_ID
    )
    BEGIN
        Print 'Course already assigned to this track.';
    END

    -- Insert
    INSERT INTO Track_Course (Track_ID, Course_ID)
    VALUES (@Track_ID, @Course_ID);
END;
GO

		--------------- AddIntakesp ------------------
CREATE OR ALTER PROCEDURE AddIntakesp
    @Name           NVARCHAR(100),
    @Start_Date     DATE,
    @End_Date       DATE
AS
BEGIN
    SET NOCOUNT ON;
 
    IF @End_Date <= @Start_Date
    BEGIN
        RAISERROR('End date must be after start date.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Intake (Name, Start_Date, End_Date)
    VALUES (@Name, @Start_Date, @End_Date);
 
END;
GO

		--------------- AddEnrollmentSP -------------

CREATE OR ALTER PROCEDURE AddEnrollmentSP
    @Branch_ID INT,
    @Track_ID  INT,
    @Intake_ID INT
AS
BEGIN
    -- Check Branch exists
    IF NOT EXISTS (SELECT 1 FROM Branch WHERE ID = @Branch_ID)
    BEGIN
        PRINT 'Branch not found.';
        RETURN;
    END

    -- Check Track exists
    IF NOT EXISTS (SELECT 1 FROM Track WHERE ID = @Track_ID)
    BEGIN
        PRINT 'Track not found.';
        RETURN;
    END

    -- Check Intake exists
    IF NOT EXISTS (SELECT 1 FROM Intake WHERE ID = @Intake_ID)
    BEGIN
        PRINT 'Intake not found.';
        RETURN;
    END

    -- Prevent duplicate enrollment
    IF EXISTS (
        SELECT 1 
        FROM Enrollment
        WHERE Branch_ID = @Branch_ID
          AND Track_ID  = @Track_ID
          AND Intake_ID = @Intake_ID
    )
    BEGIN
        PRINT 'This enrollment already exists.';
        RETURN;
    END

    -- Insert
    INSERT INTO Enrollment (Branch_ID, Track_ID, Intake_ID)
    VALUES (@Branch_ID, @Track_ID, @Intake_ID);

    PRINT 'Enrollment added successfully.';
END;
GO
		------------ AddStudentsp --------------

CREATE OR ALTER PROCEDURE AddStudentsp
    @Name           NVARCHAR(100),
    @Email          NVARCHAR(150),
    @Phone          NVARCHAR(20),
    @Enrollment_ID      INT,
    @S_User_Name         NVARCHAR(100)
AS
BEGIN 
        IF NOT EXISTS (SELECT 1 FROM Users WHERE U_Name = @S_User_Name and U_Role = 'Stu'  )
		BEGIN
			RAISERROR('Username does not exist in Users table.', 16, 1);
			RETURN;
		END    

		  IF NOT EXISTS (SELECT 1 FROM Enrollment WHERE ID = @Enrollment_ID)
			BEGIN
				RAISERROR('Invalid Enrollment ID.', 16, 1);
				RETURN;
			END
  
        INSERT INTO Student (Name, Email, Phone, S_User_Name, Enrollment_ID)
        VALUES (@Name, @Email, @Phone, @S_User_Name, @Enrollment_ID);
 END;

GO
		-------------  Add_Users -----------

CREATE or ALTER PROCEDURE Add_Users
    @username VARCHAR(30),
    @pass VARCHAR(30),
    @role VARCHAR(30)
AS
BEGIN
    DECLARE @RESULT VARCHAR(100);

    
    SET @RESULT = 'CREATE LOGIN [' + @username + '] WITH PASSWORD = ''' + @pass + ''';';
    EXEC(@RESULT);

    SET @RESULT = 'CREATE USER [' + @username + '] FOR LOGIN [' + @username + '];';
    EXEC(@RESULT);

   
    SET @RESULT = 'ALTER ROLE ['+@role+'] ADD MEMBER [' + @username + '];';
    EXEC(@RESULT);

    
    INSERT INTO Users (U_Name, U_Pass,U_Role)
    VALUES (@username, @pass,@role);
END;
go
			---------------- Loginsp ---------------

CREATE OR ALTER PROCEDURE Loginsp
    @U_Name  NVARCHAR(100),
    @U_Pass  NVARCHAR(255)   
AS
BEGIN

 
    SELECT  U_Name, U_Role
    FROM [Users]
    WHERE U_Name = @U_Name
      AND U_Pass = @U_Pass;
 
    IF @@ROWCOUNT = 0
        RAISERROR('Invalid username or password.', 16, 1);
END;
GO



		---------- AddInstructorsp ------------------


CREATE OR ALTER PROCEDURE AddInstructorsp
    @Name       NVARCHAR(100),
    @Email      NVARCHAR(150),
    @Phone      NVARCHAR(20),
    @I_User_Name     NVARCHAR(100)
AS
BEGIN 
        IF NOT EXISTS (SELECT 1 FROM Users WHERE U_Name = @I_User_Name and U_Role = 'Ins'  )
		BEGIN
			RAISERROR('Username does not exist in Users table.', 16, 1);
			RETURN;
		END  
 
       
        DECLARE @User_ID INT = SCOPE_IDENTITY();
 
        INSERT INTO Instructor (Name, Email, Phone, Ins_User_Name)
        VALUES (@Name, @Email, @Phone, @I_User_Name);
END;
GO
		------------  AssignInstructorToTracksp -----------
CREATE OR ALTER PROCEDURE AssignInstructorToTracksp
    @Instructor_ID  INT,
    @Track_ID       INT
AS
BEGIN
 
    IF EXISTS (
        SELECT 1 FROM Instructor_Track
        WHERE Instructor_ID = @Instructor_ID AND Track_ID = @Track_ID
    )
    BEGIN
        RAISERROR('Instructor is already assigned to this track.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Instructor_Track (Instructor_ID, Track_ID)
    VALUES (@Instructor_ID, @Track_ID);
END;
GO
		------------  AssignInstructorToCoursesp -----------

CREATE OR ALTER PROCEDURE AssignInstructorToCoursesp
    @Instructor_ID  INT,
    @Course_ID       INT
AS
BEGIN
 
    IF EXISTS (
        SELECT 1 FROM Teaching
        WHERE Instructor_ID = @Instructor_ID AND Course_ID = @Course_ID
    )
    BEGIN
        RAISERROR('Instructor is already assigned to this Course.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Teaching(Instructor_ID, Course_ID)
    VALUES (@Instructor_ID, @Course_ID);
END;

Go;

-- ===================== Instructor SP ==============
			---------------- AddQuestionsp --------------------
CREATE OR ALTER PROCEDURE AddQuestionsp
    @Q_Text                 NVARCHAR(MAX),
    @Type                   NVARCHAR(10),   
    @Correct_Answer         NVARCHAR(500)   = NULL,
    @Course_ID              INT
AS
BEGIN 
    IF @Type NOT IN ('ch', 'TF')
    BEGIN
        RAISERROR('Question type must be ch or TF.', 16, 1);
        RETURN;
    END
 
    IF NOT EXISTS (SELECT 1 FROM Course WHERE ID = @Course_ID)
    BEGIN
        RAISERROR('Course not found.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Question (Q_Text, Type, Correct_Answer)
    VALUES (@Q_Text, @Type, @Correct_Answer);
 
    DECLARE @Q_ID INT = SCOPE_IDENTITY();
 
    INSERT INTO Course_Question (Course_ID, Question_ID)
    VALUES (@Course_ID, @Q_ID);
 
END;
GO

		-------------- AddChoice ------------------ 

CREATE OR ALTER PROCEDURE AddChoice
    @Question_ID    INT,
    @Choice_Text    NVARCHAR(500),
	@Choice_Order varchar(5)
AS
BEGIN 
    IF NOT EXISTS (
        SELECT 1 FROM Question WHERE ID = @Question_ID 
    )
    BEGIN
        RAISERROR('Question not found.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Choice (Choice_Text, Question_ID,choice_order)
    VALUES (@Choice_Text, @Question_ID, @Choice_Order);
 
END;
GO
				---------- CreateExam --------------

CREATE OR ALTER PROCEDURE CreateExam
    @Type           NVARCHAR(20),  
    @Start_Time     DATETIME,
    @End_Time       DATETIME,
    @Degree         INT,
    @Course_ID      INT
AS
BEGIN 

	DECLARE @Instructor_ID INT,
			@Instructor_UserName varchar(15)
	
	Set @Instructor_UserName = ORIGINAL_LOGIN()
  
  -- Get Instructor ID
    SELECT @Instructor_ID = i.ID
    FROM Instructor i
    where i.Ins_User_Name = @Instructor_UserName

    IF NOT EXISTS (
        SELECT 1 FROM Teaching
        WHERE Course_ID = @Course_ID AND Instructor_ID = @Instructor_ID
    )
    BEGIN
        RAISERROR('Instructor does not teach this course.', 16, 1);
        RETURN;
    END
 
    IF @Degree > (SELECT Max_Degree FROM Course WHERE ID = @Course_ID)
    BEGIN
        RAISERROR('Exam degree exceeds course maximum degree.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Exam (Type, Start_Time, End_Time, Degree, Course_ID)
    VALUES (@Type, @Start_Time, @End_Time, @Degree, @Course_ID);
 
END;
GO
			---------- AddRandomQuestions -------------
CREATE OR ALTER PROCEDURE AddRandomQuestions
    @Exam_ID            INT,
    @Course_ID          INT,
    @Q_Type             NVARCHAR(10),
    @Count              INT,
    @Question_Degree    INT,
    @Allowing_Option    Bit = 0
AS
BEGIN
    
    DECLARE @Teaching_ID INT;
    SELECT TOP 1 @Teaching_ID = T.ID
    FROM Teaching T
    JOIN Exam E ON E.Course_ID = T.Course_ID
    WHERE E.ID = @Exam_ID;
 
    IF @Teaching_ID IS NULL
    BEGIN
        RAISERROR('Could not resolve Teaching record for this exam.', 16, 1);
        RETURN;
    END
 
    DECLARE @Available INT;
    SELECT @Available = COUNT(*)
    FROM Course_Question CQ
    JOIN Question Q ON Q.ID = CQ.Question_ID
    WHERE CQ.Course_ID = @Course_ID
      AND Q.Type = @Q_Type
      AND Q.ID NOT IN (
          SELECT Question_ID FROM Teaching_Exam_Question
          WHERE Teaching_ID = @Teaching_ID AND Exam_ID = @Exam_ID
      );
 
    IF @Available < @Count
    BEGIN
        RAISERROR('Not enough questions of this type in the pool.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Teaching_Exam_Question
        (Teaching_ID, Exam_ID, Question_ID, Question_Degree, Allowing_Option)
    SELECT TOP (@Count)
        @Teaching_ID, @Exam_ID, Q.ID, @Question_Degree, @Allowing_Option
    FROM Course_Question CQ
    INNER JOIN Question Q ON Q.ID = CQ.Question_ID
    WHERE CQ.Course_ID = @Course_ID
      AND Q.Type = @Q_Type
      AND Q.ID NOT IN (
          SELECT Question_ID FROM Teaching_Exam_Question
          WHERE Teaching_ID = @Teaching_ID AND Exam_ID = @Exam_ID
      )
    ORDER BY NEWID();   
END;
GO
		---------------  AddManualQuestion  ------------------
	
CREATE OR ALTER PROCEDURE AddManualQuestion
    @Exam_ID            INT,
    @Question_ID        INT,
    @Question_Degree    INT,
    @Allowing_Option    Bit
AS
BEGIN
    SET NOCOUNT ON;
 
    DECLARE @Teaching_ID INT;
    SELECT TOP 1 @Teaching_ID = T.ID
    FROM Teaching T
    JOIN Exam E ON E.Course_ID = T.Course_ID
    WHERE E.ID = @Exam_ID;
 
    IF @Teaching_ID IS NULL
    BEGIN
        RAISERROR('Could not resolve Teaching record for this exam.', 16, 1);
        RETURN;
    END
 
    DECLARE @CurrentTotal INT;
    SELECT @CurrentTotal = ISNULL(SUM(Question_Degree), 0)
    FROM Teaching_Exam_Question
    WHERE Exam_ID = @Exam_ID AND Teaching_ID = @Teaching_ID;
 
    DECLARE @ExamDegree INT;
    SELECT @ExamDegree = Degree FROM Exam WHERE ID = @Exam_ID;
 
    IF (@CurrentTotal + @Question_Degree) > @ExamDegree
    BEGIN
        RAISERROR('Adding this question exceeds the exam total degree.', 16, 1);
        RETURN;
    END
 
    IF EXISTS (
        SELECT 1 FROM Teaching_Exam_Question
        WHERE Teaching_ID = @Teaching_ID AND Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        RAISERROR('Question already added to this exam.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Teaching_Exam_Question
        (Teaching_ID, Exam_ID, Question_ID, Question_Degree, Allowing_Option)
    VALUES
        (@Teaching_ID, @Exam_ID, @Question_ID, @Question_Degree, @Allowing_Option);
END;
GO
		----------------  Inst_AssignStudentToExam ----------------------

CREATE OR ALTER PROCEDURE Inst_AssignStudentToExam
    @Student_ID INT,
    @Exam_ID    INT
AS
BEGIN
    SET NOCOUNT ON;
 
    IF EXISTS (
        SELECT 1 FROM Student_Exam
        WHERE Student_ID = @Student_ID AND Exam_ID = @Exam_ID
    )
    BEGIN
        RAISERROR('Student is already assigned to this exam.', 16, 1);
        RETURN;
    END
 
    INSERT INTO Student_Exam (Student_ID, Exam_ID, Result)
    VALUES (@Student_ID, @Exam_ID, NULL);  
END;
GO
-----------------  LinkExamToTrack  -------------------------
CREATE OR ALTER PROCEDURE LinkExamToTrack
    @Exam_ID    INT,
    @Branch_ID  INT,
    @Track_ID   INT,
    @Intake_ID  INT
AS
BEGIN
 
    IF NOT EXISTS (SELECT 1 FROM Track_Exam WHERE Track_ID = @Track_ID AND Exam_ID = @Exam_ID)
        INSERT INTO Track_Exam (Track_ID, Exam_ID) VALUES (@Track_ID, @Exam_ID);
END;
GO

		------------ ViewExamResults ----------------
CREATE OR ALTER PROCEDURE ViewExamResults
    @Exam_ID INT
AS
BEGIN
 
    SELECT
        S.ID            AS Student_ID,
        S.Name          AS Student_Name,
        SE.Result       AS Score
    FROM Student_Exam SE
    JOIN Student S ON S.ID = SE.Student_ID
    WHERE SE.Exam_ID = @Exam_ID
    ORDER BY SE.Result DESC;
END;

GO



--=========================== Student SP ================================
	
	-------------- ViewMyExams -----------------

CREATE OR ALTER PROCEDURE ViewMyExams 
AS
BEGIN 

	declare @Student_ID int,
			@S_Name varchar(50),
			@S_UName varchar(15)

	Set @S_UName = ORIGINAL_LOGIN()


	select @Student_ID = s.ID, @S_Name= s.Name
	from  Student s
	where s.S_User_Name = @S_UName

    SELECT
		@S_UName,
		@Student_ID As Student_ID,
		@S_Name As Student_Name,
        E.ID            AS Exam_ID,
        C.Name          AS Course,
        E.Type          AS Exam_Type,
        E.Start_Time,
        E.End_Time,
        E.Degree        AS Total_Degree,
        SE.Result       AS My_Result
    FROM Student_Exam SE
    JOIN Exam E    ON E.ID = SE.Exam_ID
    JOIN Course C  ON C.ID = E.Course_ID
    WHERE SE.Student_ID = @Student_ID
    ORDER BY E.Start_Time;
END;
GO
		-----------  GetExamQuestionssp -------------------
CREATE OR ALTER PROCEDURE GetExamQuestionssp
    @Exam_ID    INT
AS
BEGIN

	DECLARE @Student_ID INT,
			@Student_UserName varchar(15)
	
	Set @Student_UserName = ORIGINAL_LOGIN()
  
  -- Get student ID
    SELECT @Student_ID = s.ID
    FROM Student s 
    where s.S_User_Name = @Student_UserName

     IF NOT EXISTS (
        SELECT 1 FROM Exam
        WHERE ID = @Exam_ID
          AND (GETDATE()  BETWEEN Start_Time AND End_Time)
    )
    BEGIN
        RAISERROR('Exam is not available at this time.', 16, 1);
        RETURN;
    END
 
    IF NOT EXISTS (
        SELECT 1 FROM Student_Exam
        WHERE Student_ID = @Student_ID AND Exam_ID = @Exam_ID
    )
    BEGIN
        RAISERROR('You are not assigned to this exam.', 16, 1);
        RETURN;
    END
 
	 SELECT
		Q.ID AS Question_ID,
		Q.Q_Text,
		Q.Type,
		C.choice_order + ' ' + C.Choice_Text as 'Choice',   -- from your function
		TEQ.Question_Degree,
		TEQ.Allowing_Option
	FROM Teaching_Exam_Question TEQ
	JOIN Question Q 
		ON Q.ID = TEQ.Question_ID
	Join Choice C
		on Q.ID = C.Question_ID 
	WHERE TEQ.Exam_ID = @Exam_ID
	ORDER BY Q.Type, Q.ID;
END;


GO
-------------  GetChoicesForQuestion  ------------------
CREATE OR ALTER PROCEDURE GetChoicesForQuestion
    @Question_ID INT
AS
BEGIN
    SET NOCOUNT ON;
 
    SELECT choice_order AS Choice_Num, Choice_Text
    FROM Choice
    WHERE Question_ID = @Question_ID;
END;
GO
		--------------  SubmitAnswer ---------------------

CREATE OR ALTER PROCEDURE SubmitAnswer
    @Exam_ID        INT,
    @Question_ID    INT,
    @Answer         NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Student_ID INT,
            @Student_UserName VARCHAR(15);

    SET @Student_UserName = ORIGINAL_LOGIN();

    -- Get student ID
    SELECT @Student_ID = s.ID
    FROM Student s
    WHERE s.S_User_Name = @Student_UserName;

    IF @Student_ID IS NULL
    BEGIN
        RAISERROR('Student not found.', 16, 1);
        RETURN;
    END

    --------------------------------------------------
    -- 1. Check if student is assigned to exam
    --------------------------------------------------
    IF NOT EXISTS (
        SELECT 1
        FROM Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
    )
    BEGIN
        RAISERROR('You are not assigned to this exam.', 16, 1);
        RETURN;
    END

    --------------------------------------------------
    -- 2. Check if question belongs to exam
    --------------------------------------------------
    IF NOT EXISTS (
        SELECT 1
        FROM Teaching_Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        RAISERROR('This question does not belong to this exam.', 16, 1);
        RETURN;
    END

    --------------------------------------------------
    -- 3. Check exam time
    --------------------------------------------------
    IF NOT EXISTS (
        SELECT 1
        FROM Exam e
        WHERE e.ID = @Exam_ID
          AND GETDATE() BETWEEN e.Start_Time AND e.End_Time
    )
    BEGIN
        RAISERROR('It is not the exam time. Answer not accepted.', 16, 1);
        RETURN;
    END

    --------------------------------------------------
    -- 4. Get OLD answer (before update)
    --------------------------------------------------
    DECLARE @OldAnswer NVARCHAR(MAX);

    SELECT @OldAnswer = Answer
    FROM Student_Question
    WHERE Student_ID = @Student_ID
      AND Question_ID = @Question_ID;

    --------------------------------------------------
    -- 5. Get question info
    --------------------------------------------------
    DECLARE @Q_Type NVARCHAR(10),
            @CorrectAnswer NVARCHAR(500),
            @Q_Degree INT;

    SELECT
        @Q_Type = Q.Type,
        @CorrectAnswer = Q.Correct_Answer,
        @Q_Degree = TEQ.Question_Degree
    FROM Question Q
    JOIN Teaching_Exam_Question TEQ
        ON TEQ.Question_ID = Q.ID
       AND TEQ.Exam_ID = @Exam_ID
    WHERE Q.ID = @Question_ID;

    --------------------------------------------------
    -- 6. Insert or Update Answer
    --------------------------------------------------
    IF @OldAnswer IS NULL
    BEGIN
        INSERT INTO Student_Question (Student_ID, Question_ID, Answer)
        VALUES (@Student_ID, @Question_ID, @Answer);
    END
    ELSE
    BEGIN
        UPDATE Student_Question
        SET Answer = @Answer
        WHERE Student_ID = @Student_ID
          AND Question_ID = @Question_ID;
    END

		----- 7. Auto-correct (CH & TF only)
    
	IF @Q_Type IN ('ch', 'TF')
    BEGIN
        DECLARE @NewCorrect BIT = 0,
                @OldCorrect BIT = 0;

        -- Normalize answers
        DECLARE @CleanNew NVARCHAR(500) =
            LTRIM(RTRIM(UPPER(@Answer)));

        DECLARE @CleanCorrect NVARCHAR(500) =
            LTRIM(RTRIM(UPPER(@CorrectAnswer)));

        DECLARE @CleanOld NVARCHAR(500) =
            LTRIM(RTRIM(UPPER(ISNULL(@OldAnswer, ''))));

        IF @CleanNew = @CleanCorrect SET @NewCorrect = 1;
        IF @CleanOld = @CleanCorrect SET @OldCorrect = 1;

        -- Case 1: Wrong ? Correct (ADD marks)
        IF @OldCorrect = 0 AND @NewCorrect = 1
        BEGIN
            UPDATE Student_Exam
            SET Result = ISNULL(Result, 0) + @Q_Degree
            WHERE Student_ID = @Student_ID
              AND Exam_ID = @Exam_ID;
        END

        -- Case 2: Correct ? Wrong (SUBTRACT marks)
        ELSE IF @OldCorrect = 1 AND @NewCorrect = 0
        BEGIN
            UPDATE Student_Exam
            SET Result = ISNULL(Result, 0) - @Q_Degree
            WHERE Student_ID = @Student_ID
              AND Exam_ID = @Exam_ID;
        END

        -- Case 3: No change ? do nothing
    END
END;
GO
		-----------------  ViewMyResult --------------------

CREATE OR ALTER PROCEDURE ViewMyResult
    @Exam_ID    INT
AS
BEGIN

	declare @Student_ID int,
			@S_UName varchar(15)

	Set @S_UName = ORIGINAL_LOGIN()

	select @Student_ID = s.ID
	from  Student s
	where s.S_User_Name = @S_UName

     IF EXISTS (
        SELECT 1 FROM Exam
        WHERE ID = @Exam_ID AND  GETDATE() < End_Time
    )
    BEGIN
        RAISERROR('Results are not available until the exam ends.', 16, 1);
        RETURN;
    END
 
    SELECT
        C.Name          AS Course,
        E.Degree        AS Total_Degree,
        SE.Result       AS My_Score,
        CASE
            WHEN SE.Result >= C.Min_Degree THEN 'Pass'
            ELSE 'Fail'
        END             AS Status
    FROM Student_Exam SE
    INNER JOIN Exam E   ON E.ID = SE.Exam_ID
    INNER JOIN Course C ON C.ID = E.Course_ID
    WHERE SE.Student_ID = @Student_ID AND SE.Exam_ID = @Exam_ID;
END;
GO
---------------------------------
