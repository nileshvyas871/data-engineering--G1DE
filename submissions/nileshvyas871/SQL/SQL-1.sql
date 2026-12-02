-- Q1. Recent Enrollments
-- Retrieve the student_id, first_name, last_name, and enrollment_year of all students who
-- enrolled in or after 2023, sorted alphabetically by their last name.

-- I selected students from 2023 onwards and sorted them by last name.

SELECT student_id, first_name, last_name, enrollment_year
FROM students
WHERE enrollment_year >= 2023
ORDER BY last_name ASC;


-- Q2. Filtering Courses
-- Find the course_id, course_name, and credits for all courses worth 4 credits that belong to
-- Department ID 1.

-- I used AND to check both course conditions.

SELECT course_id, course_name, credits
FROM courses
WHERE credits = 4 AND dept_id = 1;


-- Q3. Undeclared Majors
-- List the first_name, last_name, and email of all students who have not declared a major yet
-- (major_dept_id is empty).

-- I used IS NULL to find students without a major department.

SELECT first_name, last_name, email
FROM students
WHERE major_dept_id IS NULL;


-- Q4. Senior Faculty & String Concatenation
-- Find all professors hired before January 1, 2016. Display their full name as a single column aliased
-- as full_name, along with their hire_date and salary.

-- I joined first name and last name and filtered professors hired before 2016.

SELECT first_name || ' ' || last_name AS full_name,
       hire_date,
       salary
FROM professors
WHERE hire_date < '2016-01-01';


-- Q5. Course Summary Statistics
-- Count the total number of courses offered (alias as total_courses) and calculate the average
-- number of credits rounded to 2 decimal places (alias as avg_credits).

-- I used COUNT and AVG to calculate the course count and average credits.

SELECT COUNT(*) AS total_courses,
       ROUND(AVG(credits), 2) AS avg_credits
FROM courses;


-- Q6. Faculty Department Directory
-- Display each professor's first_name and last_name alongside their dept_name and the
-- building they work in.

-- I joined professors and departments to get department and building details.

SELECT p.first_name,
       p.last_name,
       d.dept_name,
       d.building
FROM professors p
INNER JOIN departments d
ON p.dept_id = d.dept_id;


-- Q7. Student Count per Department
-- Find the total number of students majoring in each department (include departments with 0 students).
-- Sort the result from highest to lowest student count.

-- I used LEFT JOIN and GROUP BY to count students in each department.

SELECT d.dept_name,
       COUNT(s.student_id) AS student_count
FROM departments d
LEFT JOIN students s
ON d.dept_id = s.major_dept_id
GROUP BY d.dept_name
ORDER BY student_count DESC;


-- Q8. Course Roster & Grades
-- List the first_name, last_name, course_name, and grade of all students enrolled in Database
-- Systems (CS202).

-- I joined three tables to get student names and their grades for CS202.

SELECT s.first_name,
       s.last_name,
       c.course_name,
       e.grade
FROM students s
JOIN enrollments e
ON s.student_id = e.student_id
JOIN courses c
ON e.course_id = c.course_id
WHERE c.course_id = 'CS202';


-- Q9. High-Earning Departments
-- Find the average professor salary (rounded to 2 decimal places) per department, but only display
-- departments where the average salary is strictly greater than 90,000.

-- I grouped professors by department and used HAVING to filter average salaries.

SELECT d.dept_name,
       ROUND(AVG(p.salary), 2) AS avg_salary
FROM departments d
JOIN professors p
ON d.dept_id = p.dept_id
GROUP BY d.dept_name
HAVING AVG(p.salary) > 90000;


-- Q10. Ongoing Course Enrollments
-- Find all students currently taking classes (where grade IS NULL). Display their full name
-- (student_name), course_id, course_name, and semester.

-- I joined the tables and selected students whose grades are still NULL.

SELECT s.first_name || ' ' || s.last_name AS student_name,
       c.course_id,
       c.course_name,
       e.semester
FROM enrollments e
JOIN students s
ON e.student_id = s.student_id
JOIN courses c
ON e.course_id = c.course_id
WHERE e.grade IS NULL;