USE ITIProject;
GO

---------------- Users ----------------
INSERT INTO Users VALUES 
('admin1','123456','Admin'),
('mgr1','123456','T_Mgr'),
('stu1','123456','Stu'),
('stu2','123456','Stu'),
('ins1','123456','Ins'),
('ins2','123456','Ins');

---------------- Branch ----------------
INSERT INTO Branch (Name, Location) VALUES
('Cairo Branch','Nasr City'),
('Fayoum Branch','Fayoum');

---------------- Department ----------------
INSERT INTO Department (Name) VALUES
('Software Development'),
('Networks');

---------------- Track ----------------
INSERT INTO Track (Name, Dept_ID) VALUES
('Full Stack .NET',1),
('Cyber Security',2);

---------------- Intake ----------------
INSERT INTO Intake (Name, Start_Date, End_Date) VALUES
('Intake 45','2025-01-01','2025-06-01'),
('Intake 46','2026-01-01','2026-6-01');

---------------- Enrollment ----------------
INSERT INTO Enrollment (Branch_ID, Track_ID, Intake_ID) VALUES
(1,1,1),
(2,2,2);

---------------- Student ----------------
INSERT INTO Student (Name, Email, Phone, S_User_Name, Enrollment_ID) VALUES
('Ahmed Ali','ahmed@mail.com','0100000000','stu1',1),
('Sara Mohamed','sara@mail.com','0111111111','stu2',2);


---------------- Instructor ----------------
INSERT INTO Instructor (Name, Email, Phone, Ins_User_Name) VALUES
('Dr Aliaa','Aliaa@mail.com','0122222222','ins1'),
('Dr Mona','mona@mail.com','0123333333','ins2');

---------------- Course ----------------
INSERT INTO Course (Name, Description, Min_Degree, Max_Degree) VALUES
('C#','Programming with C#',50,100),
('Networks','Basics of networking',40,100);

---------------- Teaching ----------------
INSERT INTO Teaching (Course_ID, Instructor_ID, Year, Class) VALUES
(1,1,2025,'A'),
(2,2,2025,'B');

---------------- Exam ----------------
INSERT INTO Exam (Type, Start_Time, End_Time, Degree, Course_ID) VALUES
('e','10:00','12:00',100,1),
('c','13:00','15:00',80,2);

---------------- Question ----------------
INSERT INTO Question (Q_Text, Type, Correct_Answer) VALUES
('What is C#?','ch','A'),
('Is SQL relational?','TF','T'),
('Which language is used in .NET?','ch','B');

---------------- Choice ----------------
INSERT INTO Choice (Choice_Text, Question_ID, choice_order) VALUES
('Programming Language',1,'A'),
('Database',1,'B'),
('Markup',1,'C'),

('Python',3,'A'),
('C#',3,'B'),
('JavaScript',3,'C');
--('Yes',1,2,'A'),
--('No',0,2,'B');

---------------- Instructor_Track ----------------
INSERT INTO Instructor_Track VALUES
(1,1),
(2,2);

---------------- Track_Course ----------------
INSERT INTO Track_Course VALUES
(1,1),
(2,2);

---------------- Track_Exam ----------------
INSERT INTO Track_Exam VALUES
(1,1),
(2,2);

---------------- Course_Question ----------------
INSERT INTO Course_Question VALUES
(1,1),
(1,2),
(1,3);

---------------- Teaching_Exam_Question ----------------
INSERT INTO Teaching_Exam_Question VALUES
(1,1,1,10,0),
(1,1,2,5,0),
(2,2,3,10,0);

---------------- Student_Exam ----------------
INSERT INTO Student_Exam VALUES
(1,1,0),
(2,2,0);


---------------- Student_Question ----------------
INSERT INTO Student_Question VALUES
(1,1,'A'),
(1,2,'T'),
(2,3,'C'),
(1,3,'B'),
(2,1,'B'),
(2,2,'F');