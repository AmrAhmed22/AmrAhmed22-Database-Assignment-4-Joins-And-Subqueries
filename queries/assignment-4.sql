
-- see the shape of the schemas

--select * from academic.Courses
--select * from academic.Departments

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

--select * from [identity].StudentProfiles
--select * from [identity].Users



declare @Today NVARCHAR(11) = FORMAT(GETUTCDATE(), 'dd MMM yyyy', 'en-US');
-- main query
select 
@Today as Today,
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


--select * from content.CourseModules


-- query
select C.Code as Code , C.Title as Course, C.CreditHours as [Credit Hours],C.Price as Price

from academic.Courses as C
LEFT JOIN content.CourseModules AS m 
ON m.CourseId = c.Id

WHERE c.IsActive = 1 AND m.Id IS NULL

order by C.CreditHours desc,Course



-- Task 05

--select * from finance.Invoices



select @Today as Today,S.StudentNumber as [Student No],
       i.InvoiceNumber as Invoice,
       i.TotalAmount as Total,
       i.PaidAmount as Paid,
       (i.TotalAmount - i.PaidAmount) as Remaining,
       i.DueAtUtc as [Due(UTC)],
       DATEDIFF(DAY, GETUTCDATE(), i.DueAtUtc) as DaysUntilDue


from finance.Invoices as i
INNER JOIN [identity].StudentProfiles as S 
on S.Id = i.StudentId


where i.PaidAmount < i.TotalAmount

order by Remaining desc, i.InvoiceNumber 



-- Task 06

select   i.InvoiceNumber as Invoice, i.TotalAmount as Total,
       ISNULL(p.Amount, 0) as Payment,
      p.PaidAtUtc as PaidAtUtc,

       case when p.Id IS NULL then N'No Qualifying Payment'
            else N'Payment Recorded' end as [Status]

from finance.Invoices as i
LEFT JOIN finance.Payments as p
       on p.InvoiceId = i.Id AND p.Amount >= 500


order by i.InvoiceNumber , p.PaidAtUtc desc




-- Task 07
/*
select * from  delivery.Sections
select * from  delivery.AcademicTerms
select * from academic.Courses
*/

select c.Title as Course, c.Code + N'-' + s.SectionCode as Section,
t.[Name] as Term,s.Capacity as Seats,
DATEDIFF(DAY,t.StartDate,t.EndDate) as [Term Length (days)]


from  delivery.Sections as s
INNER JOIN academic.Courses as c 
on c.Id = s.CourseId

INNER JOIN delivery.AcademicTerms as t
on t.Id = s.TermId

where c.IsActive=1

order by t.StartDate desc,Section



-- Task 08
/*
select * from  delivery.Sections
select * from  delivery.Enrollments
*/

select sp.StudentNumber as [Student No],
CONCAT(u.FirstName,N' ',u.LastName) as [Full Name],
s.SectionCode as Section,
e.EnrolledAtUtc as [Enrolled At (Utc)],
e.FinalScore as [Final Score],
ISNULL(e.FinalGrade,N'Pending') as Grade

from  delivery.Sections as s
inner join delivery.Enrollments as e
on s.Id=e.SectionId

inner join [identity].StudentProfiles as sp
on sp.Id = e.StudentId

inner join [identity].Users as u
on u.Id =sp.UserId
 
order by e.FinalScore desc,sp.StudentNumber


