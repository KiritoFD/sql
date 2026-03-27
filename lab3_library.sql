-- 实验三：复杂交互式 SQL 语言（MySQL 8.0+）
-- 建议执行方式：mysql -u root -p < lab3_library.sql

-- =============================
-- 0. 环境准备
-- =============================
DROP DATABASE IF EXISTS library_lab3;
CREATE DATABASE library_lab3 CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE library_lab3;

-- =============================
-- 1. 建表（含完整性约束）
-- =============================
CREATE TABLE student (
  student_id INT PRIMARY KEY,
  student_name VARCHAR(50) NOT NULL,
  gender ENUM('男','女') NOT NULL,
  age TINYINT NOT NULL,
  CHECK (age IN (18,19,20,21,22,23))
);

CREATE TABLE book (
  book_id INT PRIMARY KEY,
  book_name VARCHAR(100) NOT NULL,
  author VARCHAR(50) NOT NULL,
  category VARCHAR(50) DEFAULT '通识'
);

CREATE TABLE borrow (
  borrow_id INT PRIMARY KEY AUTO_INCREMENT,
  student_id INT NOT NULL,
  book_id INT NOT NULL,
  borrow_date DATE NOT NULL,
  CONSTRAINT fk_borrow_student FOREIGN KEY (student_id) REFERENCES student(student_id),
  CONSTRAINT fk_borrow_book FOREIGN KEY (book_id) REFERENCES book(book_id),
  CONSTRAINT uk_borrow_student_book UNIQUE (student_id, book_id)
);

-- 结构截图建议命令
-- SHOW CREATE TABLE student;
-- SHOW CREATE TABLE book;
-- SHOW CREATE TABLE borrow;
-- DESC student;
-- DESC book;
-- DESC borrow;

-- =============================
-- 2. 数据准备（每表 >= 10 条）
-- =============================
INSERT INTO student (student_id, student_name, gender, age) VALUES
(1001, '张三', '男', 20),
(1002, '李雷', '男', 19),
(1003, '韩梅梅', '女', 20),
(1004, 'Lucy', '女', 21),
(1005, 'Lily', '女', 22),
(1006, '王五', '男', 20),
(1007, '赵六', '男', 18),
(1008, 'Linda', '女', 20),
(1009, '孙七', '男', 23),
(1010, '周八', '女', 21),
(1011, 'Leo', '男', 22),
(1012, 'Laura', '女', 19);

INSERT INTO book (book_id, book_name, author, category) VALUES
(2001, '数学分析', '华东师大数学系', '数学'),
(2002, '线性代数', '同济大学数学系', '数学'),
(2003, '数据结构', '严蔚敏', '计算机'),
(2004, '操作系统', '汤小丹', '计算机'),
(2005, '数据库系统', '王珊', '计算机'),
(2006, '计算机网络', '谢希仁', '计算机'),
(2007, '离散数学', '屈婉玲', '数学'),
(2008, '人工智能导论', '李德毅', '人工智能'),
(2009, '机器学习', '周志华', '人工智能'),
(2010, '概率论', '盛骤', '数学');

INSERT INTO borrow (student_id, book_id, borrow_date) VALUES
(1001, 2001, '2026-03-01'),
(1001, 2002, '2026-03-01'),
(1002, 2001, '2026-03-02'),
(1002, 2003, '2026-03-02'),
(1002, 2004, '2026-03-02'),
(1003, 2005, '2026-03-03'),
(1004, 2001, '2026-03-03'),
(1004, 2006, '2026-03-03'),
(1005, 2007, '2026-03-04'),
(1005, 2008, '2026-03-04'),
(1006, 2001, '2026-03-05'),
(1006, 2002, '2026-03-05'),
(1007, 2009, '2026-03-06'),
(1008, 2002, '2026-03-06'),
(1008, 2003, '2026-03-06'),
(1009, 2004, '2026-03-07'),
(1009, 2005, '2026-03-07'),
(1009, 2006, '2026-03-07'),
(1011, 2001, '2026-03-08');

-- 初始数据截图建议命令
-- SELECT * FROM student ORDER BY student_id;
-- SELECT * FROM book ORDER BY book_id;
-- SELECT * FROM borrow ORDER BY borrow_id;

-- =============================
-- 3. 复杂数据查询（保证每条至少有 1 条结果）
-- =============================

-- 1) 查询没有借阅书名为“数学分析”的书籍的所有学生的姓名和年龄
SELECT s.student_name, s.age
FROM student s
WHERE s.student_id NOT IN (
  SELECT br.student_id
  FROM borrow br
  JOIN book b ON b.book_id = br.book_id
  WHERE b.book_name = '数学分析'
);

-- 2) 查询借阅了“数学分析”的所有学生借阅的所有书籍名
SELECT DISTINCT b2.book_name
FROM borrow br2
JOIN book b2 ON b2.book_id = br2.book_id
WHERE br2.student_id IN (
  SELECT br.student_id
  FROM borrow br
  JOIN book b ON b.book_id = br.book_id
  WHERE b.book_name = '数学分析'
)
ORDER BY b2.book_name;

-- 3) 查询至少借阅了两本书的学生的姓名和性别
SELECT s.student_name, s.gender
FROM student s
JOIN borrow br ON br.student_id = s.student_id
GROUP BY s.student_id, s.student_name, s.gender
HAVING COUNT(*) >= 2;

-- 4) 查询姓名为“韩梅梅”的学生没有借阅的书籍
SELECT b.book_name
FROM book b
WHERE b.book_id NOT IN (
  SELECT br.book_id
  FROM borrow br
  JOIN student s ON s.student_id = br.student_id
  WHERE s.student_name = '韩梅梅'
);

-- 5) 查询借阅了姓名为“张三”的学生借阅的至少一本书籍的学生学号和姓名
SELECT DISTINCT s.student_id, s.student_name
FROM student s
JOIN borrow br ON br.student_id = s.student_id
WHERE br.book_id IN (
  SELECT br2.book_id
  FROM borrow br2
  JOIN student s2 ON s2.student_id = br2.student_id
  WHERE s2.student_name = '张三'
)
ORDER BY s.student_id;

-- 6) 查询和姓名为“张三”的同学借阅书籍集合相同的学生姓名（包含本人）
SELECT s.student_name
FROM student s
WHERE NOT EXISTS (
  SELECT 1
  FROM borrow br_a
  JOIN student s_a ON s_a.student_id = br_a.student_id
  WHERE s_a.student_name = '张三'
    AND NOT EXISTS (
      SELECT 1
      FROM borrow br_s
      WHERE br_s.student_id = s.student_id
        AND br_s.book_id = br_a.book_id
    )
)
AND NOT EXISTS (
  SELECT 1
  FROM borrow br_s
  WHERE br_s.student_id = s.student_id
    AND NOT EXISTS (
      SELECT 1
      FROM borrow br_a
      JOIN student s_a ON s_a.student_id = br_a.student_id
      WHERE s_a.student_name = '张三'
        AND br_a.book_id = br_s.book_id
    )
);

-- 7) 检索所有学号比姓名为“李雷”的同学大，而年龄比 ta 小的学生姓名
SELECT s.student_name
FROM student s
WHERE s.student_id > (
  SELECT student_id FROM student WHERE student_name = '李雷'
)
AND s.age < (
  SELECT age FROM student WHERE student_name = '李雷'
);

-- 8) 检索姓名以 L 打头的所有学生姓名和年龄
SELECT student_name, age
FROM student
WHERE student_name LIKE 'L%'
ORDER BY student_name;

-- 9) 求年龄大于女同学平均年龄的男同学姓名和年龄
SELECT student_name, age
FROM student
WHERE gender = '男'
  AND age > (
    SELECT AVG(age)
    FROM student
    WHERE gender = '女'
  );

-- 10) 求年龄小于所有女同学年龄的男同学姓名和年龄
SELECT student_name, age
FROM student
WHERE gender = '男'
  AND age < ALL (
    SELECT age
    FROM student
    WHERE gender = '女'
  );

-- =============================
-- 4. 数据完整性约束验证（预期失败）
-- =============================

-- 1) 插入已有 student_id（主键冲突）
INSERT INTO student (student_id, student_name, gender, age)
VALUES (1001, '重复学号测试', '男', 20);

-- 2) 插入年龄为 10（域约束失败）
INSERT INTO student (student_id, student_name, gender, age)
VALUES (1099, '年龄越界测试', '女', 10);

-- 3) 将借阅记录 student_id 更新为不存在值（外键失败）
-- 先查看某条存在记录 id：SELECT borrow_id FROM borrow LIMIT 1;
UPDATE borrow SET student_id = 9999 WHERE borrow_id = 1;

-- 4) 两个不满足参照完整性的插入（分别触发 student/book 外键失败）
INSERT INTO borrow (student_id, book_id, borrow_date)
VALUES (9998, 2001, '2026-03-10');

INSERT INTO borrow (student_id, book_id, borrow_date)
VALUES (1001, 2999, '2026-03-10');

-- =============================
-- 5. 触发器：最多借 3 本
-- =============================
DELIMITER $$
CREATE TRIGGER trg_borrow_limit_3
BEFORE INSERT ON borrow
FOR EACH ROW
BEGIN
  DECLARE cnt INT;
  SELECT COUNT(*) INTO cnt
  FROM borrow
  WHERE student_id = NEW.student_id;

  IF cnt >= 3 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = '借阅失败：该学生当前已借满 3 本书';
  END IF;
END$$
DELIMITER ;

-- 成功案例：Lucy(1004) 当前借了 2 本，插入第 3 本应成功
INSERT INTO borrow (student_id, book_id, borrow_date)
VALUES (1004, 2010, '2026-03-11');

-- 失败案例：李雷(1002) 当前已借 3 本，再借应失败
INSERT INTO borrow (student_id, book_id, borrow_date)
VALUES (1002, 2010, '2026-03-11');

-- =============================
-- 6. 数据安全性（多账号）
-- =============================
-- 以下语句按身份切换执行，截图时请显示当前用户和结果。

-- [root]
CREATE USER IF NOT EXISTS 'teacher'@'%' IDENTIFIED BY 'Teacher@123';
CREATE USER IF NOT EXISTS 'student_user'@'%' IDENTIFIED BY 'Student@123';

GRANT ALL PRIVILEGES ON library_lab3.* TO 'teacher'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;

-- [teacher] 插入一本新书
INSERT INTO book (book_id, book_name, author, category)
VALUES (2011, '编译原理', '陈意云', '计算机');

-- [student_user] 尝试 USE + SELECT（此时通常应失败）
-- USE library_lab3;
-- SELECT * FROM book;

-- [teacher] 授予 student_user 对 book 的查询权限
GRANT SELECT ON library_lab3.book TO 'student_user'@'%';
FLUSH PRIVILEGES;

-- [student_user] 再次查询（应成功）
-- SELECT * FROM library_lab3.book;

-- [teacher] 收回 student_user 查询权限
REVOKE SELECT ON library_lab3.book FROM 'student_user'@'%';
FLUSH PRIVILEGES;

-- [student_user] 再次查询（应失败）
-- SELECT * FROM library_lab3.book;

-- [root] 创建仅含书名的视图并授权 student_user
CREATE OR REPLACE VIEW v_book_name AS
SELECT book_name FROM book;

GRANT SELECT ON library_lab3.v_book_name TO 'student_user'@'%';
FLUSH PRIVILEGES;

-- [student_user] 查询视图（应成功）
-- SELECT * FROM library_lab3.v_book_name;

-- =============================
-- 7. 收尾
-- =============================
-- SELECT CURRENT_USER();
-- SHOW GRANTS FOR 'teacher'@'%';
-- SHOW GRANTS FOR 'student_user'@'%';
