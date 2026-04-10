
select * from Course_view
 EXECUTE AddQuestionsp 'What is SQL?','ch','B',1  -- change with CourseID
 
select * from Question_Pool_info_view
 EXECUTE AddChoice 1,'Programming Language', 'A'   -- change with QuestionID     
 EXECUTE AddChoice 1,'Database', 'B'        
 EXECUTE AddChoice 1,'Markup', 'C'        
     
select * from Course_view
 EXECUTE  CreateExam 'e', '2026-04-2 12:45:00.000','2026-04-6 14:45:00.000', 70, 1 --change with Course ID        
 
select * from crs_exam_info
select * from Question_Pool_info_view
 EXECUTE  AddManualQuestion  1,1,10,0	--change with ExamID, QuestionID

select * from crs_exam_info
 EXECUTE  AddRandomQuestions 1,1,'ch',1,5,0  -- change with ExamId,CourseID
 
 select * from crs_exam_info --  to get Exam ID
 select * from stds_info_view -- to get StudentID
 EXECUTE  Inst_AssignStudentToExam 1008,1		--change with StudentID,ExamID

 select * from crs_exam_info --  to get Exam ID
 EXECUTE  ViewExamResults   1   --change with ExamID