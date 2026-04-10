
	--	================== Functions =================
				-- Sum of all Not option Question Degrees in the Exam

create function GetNotOptionQuestionsDegrees(@ExamID int) -- compare this with  max degree in course
returns int
begin
	declare @result int
	select @result=sum(Question_Degree)
	from Teaching_Exam_Question teq 
	where teq.Exam_ID=@ExamID and  teq.Allowing_Option=0;

	return @result
end

Go;

				-- Sum of all Question Degrees (that is option or not option) in the Exam 

create function GetAllQuestionsDegrees(@ExamID int) --  compare result student with it
returns int
begin
	declare @result int
	select @result=sum(Question_Degree)
	from Teaching_Exam_Question teq 
	where teq.Exam_ID=@ExamID;

	return @result
end

Go;

-- ****************************************************************************
-- ******************* Steps to calculate student result ********************
-- ****************************************************************************

		--------------- Get Question Choices ---------------- 
CREATE FUNCTION GetQuestionChoices(@Q_ID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        CAST(ch.choice_order AS VARCHAR) + ') ' + ch.Choice_Text AS [choice]
    FROM Choice ch
    WHERE ch.Question_ID = @Q_ID
	
);



Go;

CREATE FUNCTION GetQuestionCorrectAnswer(@Q_ID INT)
RETURNS VARCHAR(10)
AS
BEGIN

    DECLARE @Result VARCHAR(5);

    SELECT @Result = q.Correct_Answer
    FROM Question q
    WHERE q.ID = @Q_ID;

    RETURN @Result;
END;


Go;
		------------- Compare Student Question Answer with correct Answer -------------

			-- use the GetQuestionCorrectAnswer() function to compare the return with student Answer of the Question

CREATE FUNCTION CompareStudentQuestionAnswer
(
    @StudentID INT,
    @QuestionID INT
)
RETURNS BIT
AS
BEGIN
    DECLARE 
        @StudentAnswer VARCHAR(10),
        @QuestionCorrectAnswer VARCHAR(10),
        @Result BIT;

    -- Get student answer
    SELECT @StudentAnswer = sq.Answer
    FROM Student_Question sq 
    WHERE sq.Student_ID = @StudentID 
      AND sq.Question_ID = @QuestionID;

    -- Get correct answer
    SELECT @QuestionCorrectAnswer = dbo.GetQuestionCorrectAnswer(@QuestionID);

    -- Compare
    IF (@StudentAnswer IS NOT NULL AND 
        @QuestionCorrectAnswer IS NOT NULL AND 
        @StudentAnswer = @QuestionCorrectAnswer)
        SET @Result = 1;
    ELSE
        SET @Result = 0;

    RETURN @Result;
END;

Go;
		------------------------- Get Exam Questions ----------------------
create function GetExamQuestions(@ExamID int)
returns  table 
as
return
(	
	select	teq.Question_ID,
			teq.Allowing_Option,
			teq.Question_Degree
	from Teaching_Exam_Question teq 
	where teq.Exam_ID = @ExamID
);	

Go;
		--------------- Calculate Student Exam Result ------------------

	--use GetExamQuestions() function and store return data (Q_ID,Q_Degree) in variable table
	-- make while loop that loop on each questionid in exam,
				-- Then, send QuestionID with studentID to CompareStudentQuestionAnswer() function and store the result variable in ,
				-- Then, check if the variable is = 1 , 
				-- Then The Result += Q_Degree
				-- Finally, Return Result

CREATE FUNCTION CalculateStudentExamResult( @StudentID INT,@ExamID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Result INT = 0;

    -- Table variable to store exam questions
    DECLARE @t TABLE
    (
        RowNum INT IDENTITY(1,1),
        Question_ID INT,
        Question_Degree INT
    );

    -- Fill table with exam questions
    INSERT INTO @t (Question_ID, Question_Degree)
    SELECT Question_ID, Question_Degree
    FROM GetExamQuestions(@ExamID);

    -- Variables for loop
    DECLARE @Counter INT = 1;
    DECLARE @MaxRows INT;
    DECLARE @QID INT;
    DECLARE @QDegree INT;
    DECLARE @IsCorrect BIT;

    -- Get total number of questions
    SELECT @MaxRows = COUNT(*) FROM @t;

    -- Loop through each question
    WHILE @Counter <= @MaxRows
    BEGIN
        -- Get question ID and degree
        SELECT @QID = Question_ID,
               @QDegree = Question_Degree
        FROM @t
        WHERE RowNum = @Counter;

        -- Compare student answer
        SET @IsCorrect = dbo.CompareStudentQuestionAnswer(@StudentID, @QID);

        -- Add degree if correct
        IF @IsCorrect = 1
            SET @Result = @Result + @QDegree;

        -- Move to next row
        SET @Counter = @Counter + 1;
    END

    RETURN @Result;
END;

GO;





		--	================== Trigger =================
		
		------ Exam Degree Trigger ----------

CREATE OR ALTER TRIGGER Exam_Degree_Range_Check
ON Exam
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        INNER JOIN Course c
            ON i.Course_ID = c.ID
        WHERE i.Degree < c.Min_Degree
           OR i.Degree > c.Max_Degree
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'Exam Degree must be between Course MinDegree and MaxDegree', 1;
    END
END;


--------------Compare Exam Questions Degree  with course max Degree Trigger --------------
Go;
CREATE TRIGGER trg_CheckQuestionDegrees
ON Teaching_Exam_Question
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ExamID INT;
    DECLARE @TeachingID INT;
    DECLARE @CourseMaxDegree INT;
    DECLARE @TotalDegree INT;

    -- Get the Exam_ID from the inserted or updated row
    SELECT TOP 1 @ExamID = Exam_ID
    FROM inserted;

    -- Get the Teaching_ID to find the course
    SELECT TOP 1 @TeachingID = Teaching_ID
    FROM inserted;

    -- Get the max degree from the related course
    SELECT @CourseMaxDegree = c.Max_Degree
    FROM Teaching t
    INNER JOIN Course c ON t.Course_ID = c.ID
    WHERE t.ID = @TeachingID;

    -- Get the total degree of non-option questions for this exam
    SET @TotalDegree = dbo.GetNotOptionQuestionsDegrees(@ExamID);

    -- Check if total exceeds course max degree
    IF @TotalDegree > @CourseMaxDegree
    BEGIN
        RAISERROR('Cannot insert/update: total non-option question degrees exceed course max degree.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END

GO
