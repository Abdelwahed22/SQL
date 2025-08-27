-- 1.  ..[use ITI DB] 

use ITI
create proc show
as
   select count(St_Id) , Dept_Name
   from hr.Student s
   join Department d
   on d.Dept_Id = s.Dept_Id
   group by d.Dept_Name

execute show


-- 2.  Create a stored procedure that will check for the # of employees in the project p1 
--      if they are more than 3 print message to the user “'The number of employees in the project p1 is 3 or more'” 
--      if they are less display a message to the user “'The following employees work for the project p1'” 
--      in addition to the first name and last name of each one. [Company DB] 
-- 2
use Company_SD
create proc num_employee
as
   begin
    if ( select count(*)
       from HumanResource.Employee e
     join Works_for w
     on e.ssn = w.ESSn
     join Project p 
     on p.Pnumber = w.Pno 
     where (p.Pnumber = 100) ) >= 3
     select 'The number of employees in the project p1 is 3 or more'

  else 
    begin
       select 'The following employees work for the project p1'
     select e.Fname , e.Lname
     from HumanResource.Employee e
     join Works_for w
     on e.ssn = w.ESSn
     join Project p 
     on p.Pnumber = w.Pno 
     where (p.Pnumber = 100)
    end   
   end
  
execute num_employee


-- 3.  Create a stored procedure that will be used in case there is an old employee has left the project 
--      and a new one become instead of him. The procedure should take 3 parameters 
--     (old Emp. number, new Emp. number and the project number) and it will be used to update works_on table. [Company DB]

use Company_SD

create proc employeeinproject @old_number int , @new_number int , @project_number int
as 
   begin 
        if exists (select essn from Works_for where essn = @old_number and pno = @project_number)
        begin
          update Works_for 
        set essn = @new_number
        where essn = @old_number and pno = @project_number
      end
    else 
        select 'this employee is not work of this project'
  end

execute employeeinproject 12233 , 456 , 700


-- 4.  add column budget in project table and insert any draft values in it then 
--      then Create an Audit table with the following structure 


CREATE TABLE audit_project
(
  projectNO     INT,
  UserName      VARCHAR(100),
  ModifiedDate  DATETIME,     
  Budget_Old    INT,
  Budget_New    INT
);


CREATE TRIGGER project_audit
ON Project
AFTER UPDATE
AS
BEGIN
    IF UPDATE(budget)
    BEGIN
        INSERT INTO audit_project(projectNO, UserName, ModifiedDate, Budget_Old, Budget_New)
        SELECT i.Pnumber, 
               SUSER_NAME(), 
               GETDATE(), 
               d.budget, 
               i.budget
        FROM inserted i
        JOIN deleted d ON i.Pnumber = d.Pnumber;
    END
END;


update Project 
set budget = 2000
where Pnumber = 100


-- 5.   Create a trigger to prevent anyone from inserting a new record in the Department table [ITI DB]
--      “Print a message for user to tell him that he can’t insert a new record in that table”

use ITI
create trigger t1
on department
instead of insert
as 
   select 'can’t insert a new record in that table'

insert into Department values(100,'pd','data science','cairo',null,'2-10-2020')


-- 6.  Create a trigger that prevents the insertion Process for Employee table in March [Company DB].

use Company_SD

create trigger t20
on HumanResource.employee
instead of insert 
as
    begin
       if (month(getdate())) = 3
       begin
         select 'can not insert in employee during march'
       end
         else 
      begin
         insert into HumanResource.employee
       select * from inserted
        end
    end

insert into HumanResource.employee(Fname,Lname,SSN) values('Ahmed','Abdelwahed',5000)


-- 7.   Create a trigger on student table after insert to add Row in Student Audit table (Server User Name , Date, Note)
--      where note will be “[username] Insert New Row with Key=[Key Value] in table [table name]”

create table student_audit
(
  ServerUserName varchar(100),
  Date date,
  note varchar(100)
 )

create trigger t10 
 on hr.student
 after insert 
 as 
    begin
     declare @key varchar(100) = (select St_Id from inserted)
     insert into student_audit 
     values(SUSER_NAME(),getdate(),SUSER_NAME() + 'Insert New Row with Key' + @key + 'in table student' )
  end


insert into hr.Student values(200,'Ahmed','Abdelwahed','mansoura',20,10,6)


-- 8.  Create a trigger on student table instead of delete to add Row in Student Audit table (Server User Name, Date, Note) 
 where note will be“ try to delete Row with Key=[Key Value]”

create trigger t20
 on hr.student
 instead of delete 
 as 
    begin
     declare @key varchar(100) = (select St_Id from deleted)
     insert into student_audit 
     values(SUSER_NAME(),getdate(),SUSER_NAME() + 'try to delete Row with Key' + @key + 'in table student' )
  end

delete from hr.Student
where st_id = 500