create database Hospital;
use Hospital;
show tables;
show table status;

#Sparsh
select * from physician;
select * from department;
#Q1) Write a SQL query to identify the physicians who are the department heads
select physician.name from physician  join department on physician.employeeid=department.head;

#Q2) Write a SQL query to locate the floor and block where room number 212 is located. 
select blockfloor,blockcode from room where roomnumber=212;


#Rajeshwari
#3Write a SQL query to count the number of unavailable rooms. Return count as "Number of unavailable rooms".
select * from room;
select count(*) as no_of_unavailable_rooms from room where unavailable="f"; 

#4Write a SQL query to identify the physician and the department with which he or she is affiliated.
select * from affiliated_with;
select * from physician;
select * from department;
SELECT p.name as Physician, d.name as Department
from physician p
join affiliated_with a
on p.employeeid=a.physician
join department d
on a.department=d.departmentid;


#Roobini
#5 Write an SQL query to find those physicians who have received special training
select * from physician;
select * from trained_in;
SELECT distinct p.name
as Trained_physicians
from physician p 
JOIN trained_in t ON p.employeeid=t.physician; 

#6 Write an SQL query to identify the patients and the number of physicians with whom they have scheduled appointments
select * from patient;
select * from appointment;
SELECT p.name, p.ssn, 
count(distinct a.physician) as number_of_physicians
from patient p
JOIN appointment a ON p.ssn=a.patient
GROUP BY p.name, p.ssn
ORDER BY p.ssn asc;


#Marin
#7.	Write a SQL query to count the number of unique patients who have been scheduled for examination room 'C'. 
select * from appointment;
select count(distinct patient) as count_patient 
from appointment where examinationroom = "C";

#8.	Write a SQL query to count the number of available rooms for each floor in each block. Sort the result-set on floor ID, ID of the block. 
select * from room;
select blockfloor, blockcode, count(*) as available_rooms 
from room where unavailable = false 
group by blockfloor, blockcode
order by blockfloor, blockcode;


#Dipti
/*9.	Create a view to display the name of the patients, 
their block, floor, and room number where they are admitted*/
create view display as
select
p.name,
r.blockfloor,
r.blockcode,
r.roomnumber
from patient p
join stay s 
on s.patient=p.ssn
join room r
on r.roomnumber=s.room;
select*from display;

/*10.	Write a SQL query to find those patients who have undergone a procedure costing more than 
$5,000, as well as the name of the physician who has provided primary care, should be identified. */
SELECT 
    p.name AS patient_name,
    ph.name AS physician_name
FROM undergoes u
JOIN patient p ON u.patient = p.ssn
JOIN procedure proc ON u.procedure = proc.code
JOIN physician ph ON p.pcp = ph.employeeidWHERE proc.cost > 5000;


#Ayushi
# 11. Patients whose PCP is NOT department head
SELECT ssn, name
FROM Patient
WHERE pcp NOT IN (
    SELECT employeeid 
    FROM Physician
    WHERE position LIKE '%Head%'
);

#12. Create a trigger that prevents inserting a new appointment if the physician does not have a primary affiliation with a department.”
SELECT name
FROM Patient
WHERE pcp IN (
    SELECT employeeid
    FROM Physician
    WHERE position LIKE '%Psychiatrist%'
);                                                                                                                                                     

#13. Trigger: prevent appointment if physician has no department
DELIMITER //
CREATE TRIGGER check_primary_affiliation
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Appointment
        WHERE physician = NEW.physician
        AND department = NEW.department
        AND primaryaffiliation = 't'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot insert: Physician has no primary affiliation';
    END IF;
END //
DELIMITER ;
show triggers;
INSERT INTO Appointment (physician, department, primaryaffiliation)
VALUES (3, 1, 'f');
INSERT INTO Appointment (physician, department, primaryaffiliation)
VALUES (1, 1, 't');

#Ayesha
#14. Update the insurance ID of patients whose primary care physician (PCP) is 'John Dorian' to a new value '99999999'.
SELECT * FROM patient;
UPDATE Patient
SET insuranceid = '99999999'
WHERE pcp = (
    SELECT employeeid
    FROM Physician
    WHERE name = 'John Dorian'
);

/*15. Retrieve each physician's name along with the number of appointments they have, and show the ranking of each physician
 based on the number of appointments in descending order.*/
SELECT * FROM physician; 
SELECT * FROM appointment;
SELECT ph.name,
       COUNT(a.physician) AS total_appointments,
       RANK() OVER (ORDER BY COUNT(a.physician) DESC) AS ranking
FROM Physician ph
LEFT JOIN Appointment a
ON ph.employeeid = a.physician
GROUP BY ph.employeeid, ph.name;