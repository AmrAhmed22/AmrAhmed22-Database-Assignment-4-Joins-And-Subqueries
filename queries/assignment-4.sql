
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









