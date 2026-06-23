-- ==========================================
-- PHẦN 1 & 2: THIẾT KẾ VÀ TẠO BẢNG CSDL
-- ==========================================

-- Tạo CSDL (nếu chưa có) và sử dụng
CREATE DATABASE IF NOT EXISTS student_management;
USE student_management;

-- 1. Tạo bảng courses (Khóa học) trước vì bảng enrollments sẽ tham chiếu đến nó
CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    tuition_fee DECIMAL(10, 2) NOT NULL
);

-- 2. Tạo bảng students (Sinh viên)
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10),
    age INT
);

-- 3. Tạo bảng enrollments (Đăng ký học) với khóa ngoại (N - 1)
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    enroll_date DATE,
    score DECIMAL(4, 2),
    -- Ràng buộc khóa ngoại
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE
);

-- ==========================================
-- PHẦN 3: THÊM DỮ LIỆU
-- ==========================================

-- Thêm 5 khóa học
INSERT INTO courses (course_name, tuition_fee) VALUES
('Java', 1500000),
('Python', 1200000),
('MySQL', 1000000),
('ReactJS', 1800000),
('Testing', 1100000);

-- Thêm 10 sinh viên
INSERT INTO students (full_name, gender, age) VALUES
('Nguyen Van A', 'Nam', 19),
('Tran Thi B', 'Nu', 20),
('Le Van C', 'Nam', 19),
('Pham Thi D', 'Nu', 21),
('Hoang Van E', 'Nam', 22),
('Vu Thi F', 'Nu', 20),
('Ngo Van G', 'Nam', 19),
('Bui Thi H', 'Nu', 21),
('Do Van I', 'Nam', 20),
('Ly Thi K', 'Nu', 19);

-- Thêm 15 bản ghi đăng ký 
INSERT INTO enrollments (student_id, course_id, enroll_date, score) VALUES
(1, 1, '2023-09-01', 8.5), 
(1, 3, '2023-09-02', 9.0), 
(2, 2, '2023-09-01', 7.5), 
(3, 4, '2023-09-05', 8.0), 
(4, 5, '2023-09-06', 9.5), 
(5, 1, '2023-09-07', 6.5), 
(5, 2, '2023-09-07', 7.0), 
(6, 3, '2023-09-08', 8.5), 
(7, 4, '2023-09-09', 9.0), 
(8, 1, '2023-09-10', 5.5), 
(8, 5, '2023-09-11', 8.0), 
(9, 2, '2023-09-12', 7.5), 
(10, 1, '2023-09-13', 9.0),
(10, 3, '2023-09-14', 8.5),
(10, 4, '2023-09-15', 7.5);

-- ==========================================
-- PHẦN 4: 21 CÂU HỎI TRUY VẤN
-- ==========================================

-- Câu 1: Hiển thị toàn bộ sinh viên
SELECT * FROM students;

-- Câu 2: Hiển thị Tên sinh viên, Tuổi sử dụng Alias
SELECT full_name AS 'Tên sinh viên', age AS 'Tuổi' 
FROM students;

-- Câu 3: Cập nhật tuổi của một sinh viên bất kỳ theo mã sinh viên (Ví dụ: student_id = 1)
UPDATE students 
SET age = 22 
WHERE student_id = 1;

-- Câu 4: Xóa một bản ghi đăng ký học (Ví dụ: enrollment_id = 1)
DELETE FROM enrollments 
WHERE enrollment_id = 1;

-- Câu 5: Đếm số lượng sinh viên
SELECT COUNT(student_id) AS 'Tổng số sinh viên' 
FROM students;

-- Câu 6: Tính Điểm cao nhất, Điểm thấp nhất, Điểm trung bình
SELECT 
    MAX(score) AS 'Điểm cao nhất', 
    MIN(score) AS 'Điểm thấp nhất', 
    AVG(score) AS 'Điểm trung bình' 
FROM enrollments;

-- Câu 7: Tính tổng học phí của tất cả khóa học
SELECT SUM(tuition_fee) AS 'Tổng học phí' 
FROM courses;

-- Câu 8: Đếm số sinh viên theo từng khóa học
SELECT c.course_name, COUNT(e.student_id) AS total_student
FROM courses c
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- Câu 9: Tính điểm trung bình của từng khóa học
SELECT c.course_name, AVG(e.score) AS average_score
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- Câu 10: Tìm khóa học có trên 2 sinh viên
SELECT c.course_name, COUNT(e.student_id) AS total_student
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name
HAVING COUNT(e.student_id) > 2;

-- Câu 11: Tìm sinh viên có điểm cao nhất
SELECT s.full_name, e.score 
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
WHERE e.score = (SELECT MAX(score) FROM enrollments);

-- Câu 12: Tìm sinh viên có điểm thấp nhất
SELECT s.full_name, e.score 
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
WHERE e.score = (SELECT MIN(score) FROM enrollments);

-- Câu 13: Tìm sinh viên có điểm cao hơn điểm trung bình
SELECT DISTINCT s.full_name 
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
WHERE e.score > (SELECT AVG(score) FROM enrollments);

-- Câu 14: Tìm khóa học có học phí cao nhất
SELECT * FROM courses 
WHERE tuition_fee = (SELECT MAX(tuition_fee) FROM courses);

-- Câu 15: Hiển thị: Tên sinh viên, Tên khóa học, Điểm
SELECT s.full_name, c.course_name, e.score
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id;

-- Câu 16: Hiển thị: Tên sinh viên, Tên khóa học, Ngày đăng ký
SELECT s.full_name, c.course_name, e.enroll_date
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id;

-- Câu 17: Đếm số lượng sinh viên theo từng khóa học
SELECT c.course_name, COUNT(e.student_id) AS 'Số lượng sinh viên'
FROM courses c
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- Câu 18: Tính điểm trung bình từng khóa học
SELECT c.course_name, AVG(e.score) AS 'Điểm trung bình'
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- Câu 19: Tìm khóa học có nhiều sinh viên nhất
SELECT c.course_name, COUNT(e.student_id) AS total_student
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name
ORDER BY total_student DESC
LIMIT 1;

-- Câu 20: Tìm sinh viên học nhiều khóa học nhất
SELECT s.full_name, COUNT(e.course_id) AS total_courses
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
GROUP BY s.student_id, s.full_name
ORDER BY total_courses DESC
LIMIT 1;

-- Câu 21: Hiển thị danh sách sinh viên có điểm cao hơn điểm trung bình của khóa học đang học
SELECT s.full_name, c.course_name, e.score
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE e.score > (
    SELECT AVG(score) 
    FROM enrollments e2 
    WHERE e2.course_id = e.course_id
);