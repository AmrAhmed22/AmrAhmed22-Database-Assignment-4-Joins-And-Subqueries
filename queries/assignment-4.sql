
-- see the shape of the schemas
select * from academic.Courses
select * from academic.Departments

-- Task 01
select C.Code as Code,C.Title as Title,D.[Name] as Department,C.CreditHours as [Credit Hours],C.Price as Price

from academic.Courses as C
inner join academic.Departments as D
on C.DepartmentId = D.Id

where C.IsActive=1
order by C.Price desc ,C.Code --asc by default


-- Task 02
select D.Code as [Dept Code] ,D.[Name] as Department ,C.Code as [Course Code] ,ISNULL(C.Title,N'No Courses Available') as Course

from academic.Courses as C
right join academic.Departments as D
on C.DepartmentId = D.Id

order by Department,Course


-- Task 03

-- view schema
select * from [identity].StudentProfiles
select * from [identity].Users


-- main query
select 
FORMAT(GETUTCDATE(), 'dd MMM yyyy', 'en-US') as Today,
S.StudentNumber as [Student No],
CONCAT(U.FirstName,' ',U.LastName) as [Full Name],
U.Email as Email,
ISNULL(U.PhoneNumber,N'Not Provided') as Phone,
S.AdmissionDate as Admitted,
DATEDIFF(DAY, S.AdmissionDate,
GETUTCDATE()) as [Days Since Admission],
S.CurrentGpa as GPA


from [identity].StudentProfiles as S
inner join [identity].Users as U
on S.UserId=U.Id

order by S.AdmissionDate desc,S.StudentNumber 




-- Task 04


select * from content.CourseModules


-- query
select C.Code as Code , C.Title as Course, C.CreditHours as [Credit Hours],C.Price as Price

from academic.Courses as C
LEFT JOIN content.CourseModules AS m 
ON m.CourseId = c.Id

WHERE c.IsActive = 1 AND m.Id IS NULL

order by C.CreditHours desc,Course
