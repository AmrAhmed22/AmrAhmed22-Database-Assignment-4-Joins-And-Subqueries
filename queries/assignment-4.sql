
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


-- Task 09

/*
select * from content.CourseModules

select * from content.Lessons
*/

select c.Title as Course,m.Title as Module,l.Title as Lesson,
ISNULL(l.EstimatedMinutes,0) as [Minutes],
case
When m.Id IS NULL then N'Module Missing'
when l.Id is null then N'Lesson Missing'
when l.IsPublished=0 then N'Draft'
Else N'Ready' end  
as [Status]


from academic.Courses as c
left join content.CourseModules as m
on m.CourseId=c.Id

left join content.Lessons as l
on l.ModuleId=m.Id

order by c.Title,m.SortOrder,l.SortOrder


-- Task 10
/*select * from [identity].InstructorProfiles

select * from delivery.SectionInstructors

*/

select I.EmployeeNumber as [Employee No],
u.FirstName+N' '+u.LastName as Instructor,
I.AcademicTitle as Title,
c.Title as Course,s.SectionCode as Section,
DATEDIFF(MONTH,I.HireDate,GETUTCDATE()) as [Months of Service],
case 
when (SI.IsPrimary) is null then null -- if some one not assign to section yet, thats also why i use left join
when  SI.IsPrimary  = 1 then N'Lead Instructor'
Else N'Supporting Instructor' end    
as Responsibility


from [identity].InstructorProfiles as I
inner join [identity].Users as u
on u.Id=I.UserId

left join delivery.SectionInstructors as SI
on I.Id=SI.InstructorId

left join delivery.Sections as s
on s.Id=SI.SectionId

left join academic.Courses as c
on c.Id=s.CourseId

order by I.HireDate,Instructor



-- Task 11

/*
select * from [academic].Courses
select * from delivery.Enrollments
*/

select

sp.StudentNumber as [Student No],
CONCAT(U.FirstName,' ',U.LastName) as [Name],
c.Code as Code, c.Title as Course , 
s.SectionCode as Section,
c.PassingScore as PassMark,
e.FinalScore as Score ,
(e.FinalScore - c.PassingScore *1.0) as [Difference],
case 
when e.FinalScore is null then N'Pending'
when e.FinalScore - c.PassingScore < 0 then N'Failed'
else N'Passed' end 
as Result


from delivery.Sections as s
inner join delivery.Enrollments as e
on s.Id=e.SectionId

inner join academic.Courses as c
on s.CourseId=c.Id

inner join [identity].StudentProfiles as sp
on e.StudentId=sp.Id

inner join 
[identity].Users as u
on sp.UserId=u.Id

order by c.Title , Score desc


-- Task 12
/*
select Top(50)* from delivery.Sections
select Top(50)* from delivery.Enrollments
select Top(50)* from delivery.StudentSchedule
select Top(50)* from [identity].ProgramMemberships
select Top(50)* from ref.EnrollmentStatuses -- FINALLY
*/

select c.title                                   as course,
       s.sectioncode                             as section,
       s.capacity                                as capacity,
       count(*)                                  as seatstaken,
       s.capacity - count(*)                     as seatsleft,
       100.0 * count(*) / nullif(s.capacity, 0)as occupancypercent

from delivery.Sections as s
inner join academic.Courses as c
on c.id = s.courseid

inner join delivery.Enrollments as e
on e.sectionid = s.id

inner join ref.EnrollmentStatuses as es
on es.id = e.enrollmentstatusid

where c.isactive = 1
  and es.countstowardcapacity = 1

group by s.id, c.title, s.sectioncode, s.capacity
having count(*) >= 20

order by occupancypercent desc, s.sectioncode 


-- Taskk 13

select c.Code as Code,c.Title as Course ,
Count(*) as Graded ,
MAX(e.FinalScore * 1.0) as Highest ,
Min(e.FinalScore * 1.0) as Lowest,
AVG(e.FinalScore * 1.0) as Average,
Sum(case when e.FinalScore>=c.PassingScore then 1 else 0 end) as Passed,
Sum(case when e.FinalScore<c.PassingScore then 1 else 0 end) as Failed

from delivery.Sections as s
inner join academic.Courses as c
on s.CourseId=c.Id

inner join delivery.Enrollments as e
on e.SectionId=s.Id

where c.IsActive=1 and e.FinalScore is not null

group by c.Code ,c.Title

having count(*)>=10 and avg(e.FinalScore *1.0) >=85

order by Average desc,Code

/*
This query didn't retrieve any data but i think i'm right? 
i dont see the issue here! if there is any issue here in the query please let me know
i know there is a database updated but i didnt download it yet,i hope it is the reason for that
*/



-- Task 14

select year(e.EnrolledAtUtc)            as [Year],
       month(e.EnrolledAtUtc)           as [Month #],
       datename(month, e.EnrolledAtUtc) as [Month],
       count(*)                         as Enrollments,
       count(distinct e.StudentId)      as Students,
       count(distinct s.CourseId)       as Courses

from delivery.Enrollments as e
inner join delivery.Sections as s 
on s.Id = e.SectionId

where year(e.EnrolledAtUtc) = year(sysutcdatetime())

group by year(e.EnrolledAtUtc),
         month(e.EnrolledAtUtc),
         datename(month, e.EnrolledAtUtc)

having count(*) >= 20

order by [Year], [Month #]

-- Task 15

select c.Code,
       c.Title,
       c.Price

from academic.Courses as c

where c.IsActive = 1
  and c.Price > (

  select avg(Price) 
  from academic.Courses
  where IsActive = 1

  )

order by c.Price desc, c.Code 


--Task 16


select c.Code as Code,
       c.Title as Course,
       c.CreditHours as CreditHours,
       c.Price as Price

from academic.Courses as c

where c.IsActive = 1
  and c.CreditHours in (

  select distinct Top(2) c.CreditHours
  from academic.Courses as c
  where IsActive = 1
  order by CreditHours desc

  )

order by c.CreditHours desc,c.Price desc


-- Task 17


select c.Code as Code,
       c.Title as Course,
       c.CreditHours as CreditHours,
       c.Price as Price

from academic.Courses as c

where c.IsActive = 1
  and c.Price = (

      select max(Price)
      from academic.Courses
      where IsActive = 1
        and Price < (

            select max(Price)
            from academic.Courses
            where IsActive = 1

        )



      /*  with top more easy

 SELECT MIN(Price) 
 from(
  select distinct Top(2) c.Price
  from academic.Courses as c
  where IsActive = 1
  order by c.Price desc
  ) as t
  */


  )
order by c.CreditHours desc,c.Title,c.Code



-- Task 18

select d.[Name],
        c.Code ,
       c.Title,
       c.Price

from academic.Courses as c
inner join academic.Departments as d 
on d.Id = c.DepartmentId

where c.IsActive = 1
  and c.Price = (

      select max(c2.Price)
      from academic.Courses as c2
      where c2.IsActive = 1
        and c2.DepartmentId = c.DepartmentId

  )

order by d.[Name] ,c.Title ,c.Code 


-- Task 19

select d.[Name]as Department,
       count(*)as [Graded Courses],
       avg(ca.CourseAvg *1.0)  as [Department Average]

from (
    select s.CourseId,
           avg(e.FinalScore) as CourseAvg

    from delivery.Enrollments as e
    join delivery.Sections as s on s.Id = e.SectionId
    where e.FinalScore is not null
    group by s.CourseId

) as ca

inner join academic.Courses as c 
on c.Id = ca.CourseId

inner join academic.Departments as d 
on d.Id = c.DepartmentId

group by d.Name

order by [Department Average] desc, Department



-- Task 20

--20.1
-- using except

select s.Id, s.StudentNumber
from [identity].StudentProfiles as s
where exists (select 1 from delivery.Enrollments as e where e.StudentId = s.Id)
except
select distinct s.Id, s.StudentNumber
from [identity].StudentProfiles as s
join delivery.Enrollments as e on e.StudentId = s.Id;



select distinct s.Id, s.StudentNumber
from [identity].StudentProfiles as s
join delivery.Enrollments as e on e.StudentId = s.Id
except
select s.Id, s.StudentNumber
from [identity].StudentProfiles as s
where exists (select 1 from delivery.Enrollments as e where e.StudentId = s.Id);








-- Developer A
select distinct
       s.Id,
       s.StudentNumber
from [identity].StudentProfiles as s
join delivery.Enrollments as e on e.StudentId = s.Id
order by s.StudentNumber, s.Id;

set statistics io on;
set statistics time on;

-- Developer B

select s.Id,
       s.StudentNumber
from [identity].StudentProfiles as s
where exists (
    select 1
    from delivery.Enrollments as e
    where e.StudentId = s.Id
)
order by s.StudentNumber, s.Id;
set statistics io off;
set statistics time off;





SET STATISTICS IO OFF;
SET STATISTICS TIME ON;
GO
PRINT '=== RUN 1: A -> B ==='; PRINT 'A';
SELECT DISTINCT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id ORDER BY s.StudentNumber, s.Id;
PRINT 'B';
SELECT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id) ORDER BY s.StudentNumber, s.Id;

PRINT '=== RUN 2: B -> A ==='; PRINT 'B';
SELECT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id) ORDER BY s.StudentNumber, s.Id;
PRINT 'A';
SELECT DISTINCT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id ORDER BY s.StudentNumber, s.Id;

PRINT '=== RUN 3: A -> B ==='; PRINT 'A';
SELECT DISTINCT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id ORDER BY s.StudentNumber, s.Id;
PRINT 'B';
SELECT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id) ORDER BY s.StudentNumber, s.Id;

PRINT '=== RUN 4: B -> A ==='; PRINT 'B';
SELECT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id) ORDER BY s.StudentNumber, s.Id;
PRINT 'A';
SELECT DISTINCT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id ORDER BY s.StudentNumber, s.Id;

PRINT '=== RUN 5: A -> B ==='; PRINT 'A';
SELECT DISTINCT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id ORDER BY s.StudentNumber, s.Id;
PRINT 'B';
SELECT s.Id, s.StudentNumber FROM [identity].StudentProfiles AS s WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id) ORDER BY s.StudentNumber, s.Id;
GO
SET STATISTICS TIME OFF;