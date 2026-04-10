CREATE ROLE T_Mgr;
CREATE ROLE Ins;
CREATE ROLE Stu;
CREATE ROLE db_Admin;

GRANT Control ON DATABASE::ITIDatabase TO db_Admin;


GRANT SELECT, INSERT, UPDATE, DELETE ON Branch TO T_Mgr;
GRANT SELECT, INSERT, UPDATE, DELETE ON Track TO T_Mgr;
GRANT SELECT, INSERT, UPDATE, DELETE ON Student TO T_Mgr;
GRANT EXECUTE ON Add_Users				  TO T_Mgr;
GRANT EXECUTE ON AddBranchsp              TO T_Mgr;
GRANT EXECUTE ON AddDepartmentsp          TO T_Mgr;
GRANT EXECUTE ON AddTracksp               TO T_Mgr;
GRANT EXECUTE ON AddCoursesp               TO T_Mgr; --### 
GRANT EXECUTE ON AssignCourseToTrackSp    TO T_Mgr; --### 
GRANT EXECUTE ON AddEnrollmentSP          TO T_Mgr; --### 
GRANT EXECUTE ON AddIntakesp              TO T_Mgr;
GRANT EXECUTE ON AddStudentsp             TO T_Mgr;
GRANT EXECUTE ON AddInstructorsp          TO T_Mgr;
GRANT EXECUTE ON AssignInstructorToTracksp TO T_Mgr;
GRANT EXECUTE ON AssignInstructorToCoursesp TO T_Mgr;
--
GRANT SELECT ON stds_info_view TO T_Mgr;
GRANT SELECT ON ins_info_view TO T_Mgr;
GRANT SELECT ON Course_Instructor_View TO T_Mgr;
GRANT SELECT ON crs_exam_info TO T_Mgr;
--
GRANT SELECT ON Department_view TO T_Mgr; -- ###
GRANT SELECT ON Enrollment_view TO T_Mgr;--###
GRANT SELECT ON Branches_view TO T_Mgr; --###
GRANT SELECT ON Track_view TO T_Mgr; --###
GRANT SELECT ON Intake_view TO T_Mgr; --###
GRANT SELECT ON Course_view TO T_Mgr; --###











GRANT EXECUTE ON AddChoice            TO Ins;
GRANT EXECUTE ON AddQuestionsp          TO Ins;
GRANT EXECUTE ON CreateExam           TO Ins;
GRANT EXECUTE ON AddRandomQuestions   TO Ins;
GRANT EXECUTE ON AddManualQuestion    TO Ins;
GRANT EXECUTE ON Inst_AssignStudentToExam  TO Ins;
GRANT EXECUTE ON LinkExamToTrack    TO Ins;
GRANT EXECUTE ON ViewExamResults      TO Ins;
--
GRANT SELECT ON crs_exam_info TO Ins;
GRANT SELECT ON Question_Pool_info_view TO Ins;
GRANT SELECT ON Exam_SelectedQuestions_View TO Ins;
GRANT SELECT ON exam_details_view TO Ins;
--
GRANT SELECT ON Course_view TO Ins; --###
GRANT SELECT ON stds_info_view TO Ins;




GRANT EXECUTE ON ViewMyExams           TO Stu;
GRANT EXECUTE ON GetExamQuestionssp      TO Stu;
GRANT EXECUTE ON GetChoicesForQuestion TO Stu;
GRANT EXECUTE ON SubmitAnswer          TO Stu;
GRANT EXECUTE ON ViewMyResult         TO Stu;
--
GRANT SELECT ON Exam_SelectedQuestions_View TO Stu;
GRANT SELECT ON exam_details_view TO Stu;

go