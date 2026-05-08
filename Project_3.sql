-- ══════════════════════════════════════════════════════════════
--  Author: Karimboy
--  Description: University System Database
-- ══════════════════════════════════════════════════════════════

-- ┌─────────────────────────────────────────────┐
-- │  PART 1: DATABASE SCHEMA CREATION           │
-- └─────────────────────────────────────────────┘

CREATE DATABASE university_system;
USE university_system;

-- Faculties Table
CREATE TABLE faculties (
    faculty_id INT PRIMARY KEY,
    faculty_name VARCHAR(100),
    dean_name VARCHAR(100)
);

-- Teachers Table
CREATE TABLE teachers (
    teacher_id INT PRIMARY KEY,
    teacher_name VARCHAR(100),
    salary DECIMAL(10,2),
    faculty_id INT,
    FOREIGN KEY (faculty_id) REFERENCES faculties(faculty_id)
);

-- Students Table
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100),
    age INT,
    gpa DECIMAL(3,2),
    faculty_id INT,
    FOREIGN KEY (faculty_id) REFERENCES faculties(faculty_id)
);

-- Courses Table
CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    credits INT,
    teacher_id INT,
    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
);

-- Enrollments Table
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    grade INT,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- ┌─────────────────────────────────────────────┐
-- │  PART 2: SAMPLE DATA INSERTION              │
-- └─────────────────────────────────────────────┘

-- Faculties
INSERT INTO faculties VALUES
(1, 'Computer Engineering', 'Ali Karimov'),
(2, 'Business Analytics', 'Dilshod Rahimov'),
(3, 'Cyber Security', 'Akmal Yusupov');

-- Teachers
INSERT INTO teachers VALUES
(1, 'Azizbek Xasanov', 2500, 1),
(2, 'Javohir Sobirov', 3200, 2),
(3, 'Sardor Ergashev', 4000, 3),
(4, 'Bobur Tursunov', 2800, 1);

-- Students
INSERT INTO students VALUES
(1, 'Karimboy', 18, 3.8, 1),
(2, 'Bekzod', 20, 3.2, 2),
(3, 'Muhammadali', 19, 3.9, 1),
(4, 'Jasur', 21, 2.8, 3),
(5, 'Abdulloh', 22, 3.5, 2),
(6, 'Shahzod', 20, 3.7, 3);

-- Courses
INSERT INTO courses VALUES
(1, 'Database Systems', 5, 1),
(2, 'Machine Learning', 4, 2),
(3, 'Network Security', 5, 3),
(4, 'Algorithms', 4, 4);

--Enrollments
INSERT INTO enrollments VALUES
(1, 1, 1, 95),
(2, 1, 4, 88),
(3, 2, 2, 76),
(4, 3, 1, 99),
(5, 3, 4, 91),
(6, 4, 3, 65),
(7, 5, 2, 84),
(8, 6, 3, 90),
(9, 6, 1, 82);

-- ┌─────────────────────────────────────────────┐
-- │  PART 3: ANALYTICAL QUERIES                 │
-- └─────────────────────────────────────────────┘

-- ═════════════════════════════════════════════════════════
-- 1. FIND THE STUDENT WITH THE HIGHEST GRADE POINT AVERAGE
-- ═════════════════════════════════════════════════════════

SELECT TOP 1 student_name, gpa
FROM students
ORDER BY gpa DESC;

-- ═════════════════════════════════
-- 2. COUNT STUDENTS IN EACH FACULTY
-- ═════════════════════════════════

SELECT f.faculty_name, COUNT(s.student_id) AS total_students
FROM faculties f
JOIN students s
ON f.faculty_id = s.faculty_id
GROUP BY f.faculty_name;

-- ═════════════════════════════════════════════
-- 3. FIND STUDENTS WITH AVERAGE GRADE ABOVE 85
-- ═════════════════════════════════════════════
SELECT s.student_name, AVG(e.grade) AS average_grade
FROM students s
JOIN enrollments e
ON s.student_id = e.student_id
GROUP BY s.student_name
HAVING AVG(e.grade) > 85;

-- ═════════════════════════════════════════════
-- 4. FIND THE TEACHER TEACHING THE MOST COURSES
-- ═════════════════════════════════════════════

SELECT TOP 1 t.teacher_name, COUNT(c.course_id) AS total_courses
FROM teachers t
JOIN courses c
ON t.teacher_id = c.teacher_id
GROUP BY t.teacher_name
ORDER BY total_courses DESC;

-- ═════════════════════════════════════════════
-- 5. SHOW THE HIGHEST GRADE IN EACH COURSE
-- ═════════════════════════════════════════════

SELECT c.course_name, MAX(e.grade) AS highest_grade
FROM courses c
JOIN enrollments e
ON c.course_id = e.course_id
GROUP BY c.course_name;

-- ══════════════════════════════════════════════════════════════
-- 6. FIND STUDENTS WHOSE GPA IS ABOVE THEIR FACULTY AVERAGE GPA
-- ══════════════════════════════════════════════════════════════

SELECT student_name, gpa
FROM students s
WHERE gpa > (
    SELECT AVG(gpa)
    FROM students
    WHERE faculty_id = s.faculty_id
);

-- ═══════════════════════════════════════════
-- 7. FIND STUDENTS NOT ENROLLED IN ANY COURSE
-- ═══════════════════════════════════════════

SELECT student_name
FROM students
WHERE student_id NOT IN (
    SELECT student_id
    FROM enrollments
);


-- ══════════════════════════
-- 8. RANK TEACHERS BY SALARY
-- ══════════════════════════

SELECT teacher_name, salary,
RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM teachers;

-- ═══════════════════════════════════════════
-- 9. FIND THE TOP GPA STUDENT IN EACH FACULTY
-- ═══════════════════════════════════════════

SELECT faculty_name, student_name, gpa
FROM (
    SELECT f.faculty_name,
           s.student_name,
           s.gpa,
           RANK() OVER(PARTITION BY f.faculty_name ORDER BY s.gpa DESC) AS rnk
    FROM students s
    JOIN faculties f
    ON s.faculty_id = f.faculty_id
) ranked
WHERE rnk = 1;

-- ═══════════════════════════════════════
-- 10. CALCULATE COURSE PERFORMANCE SCORES
-- ═══════════════════════════════════════

SELECT c.course_name,
       AVG(e.grade) AS avg_grade,
       COUNT(e.student_id) AS total_students,
       (AVG(e.grade) * COUNT(e.student_id)) AS performance_score
FROM courses c
JOIN enrollments e
ON c.course_id = e.course_id
GROUP BY c.course_name
ORDER BY performance_score DESC;

-- ════════════════════════════════════════════════════
-- 11. FIND THE FACULTY WITH THE HIGHEST AVERAGE GRADE
-- ════════════════════════════════════════════════════

SELECT TOP 1 f.faculty_name,
       AVG(e.grade) AS avg_grade
FROM faculties f
JOIN students s
ON f.faculty_id = s.faculty_id
JOIN enrollments e
ON s.student_id = e.student_id
GROUP BY f.faculty_name
ORDER BY avg_grade DESC;

-- ═══════════════════════════════════════
-- 12. COUNT COURSES TAKEN BY EACH STUDENT
-- ═══════════════════════════════════════

SELECT s.student_name,
       COUNT(e.course_id) AS total_courses
FROM students s
LEFT JOIN enrollments e
ON s.student_id = e.student_id
GROUP BY s.student_name;

-- ═══════════════════════════════════════════
-- 13.FIND COURSES WITH AVERAGE GRADE BELOW 80
-- ═══════════════════════════════════════════

SELECT c.course_name,
       AVG(e.grade) AS avg_grade
FROM courses c
JOIN enrollments e
ON c.course_id = e.course_id
GROUP BY c.course_name
HAVING AVG(e.grade) < 80;


-- ════════════════════════════════════════════════
-- 14.FIND THE MOST POPULAR COURSE BY STUDENT COUNT
-- ════════════════════════════════════════════════

SELECT TOP 1 c.course_name,
       COUNT(e.student_id) AS total_students
FROM courses c
JOIN enrollments e
ON c.course_id = e.course_id
GROUP BY c.course_name
ORDER BY total_students DESC;


-- ═════════════════════
-- END OF PROJECT
-- ═════════════════════