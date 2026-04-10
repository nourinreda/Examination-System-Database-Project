use ITIDatabase

exec AddBranchsp 'Delta Branch','Delta'

exec AddIntakesp 'Intake 47','2026-01-01','2026-07-01'


exec AddDepartmentsp 'Software'

select * from Department_view

exec AddTracksp 'Backend Developer .NET', 1 -- Change with Department ID

select * from Branches_view
select * from Track_view
select * from Intake_view


exec AddEnrollmentSP 1,1,1 -- change with BranchId,TrackId,IntakeId
select * from Enrollment_view

exec AddCoursesp 'Csharp','Programming with Csharp',50,100

select * from Course_view
select * from Track_view
exec AssignCourseToTrackSp 1,1 -- change with  TrackId, CourseId


exec Add_Users 'NourinIns_U','123456','Ins'

exec AddInstructorsp 'Nourin Instructor','no@mail','1234','NourinIns_U';

exec AssignInstructorToTracksp 1005,1
exec AssignInstructorToCoursesp 1005,1


exec Add_Users 'AyaStu_U','123456','Stu'

select * from Enrollment_view			
exec AddStudentsp 'Aya Student','aa22@mail','123',1,'AyaStu_U' -- Change with EnrollmentID


