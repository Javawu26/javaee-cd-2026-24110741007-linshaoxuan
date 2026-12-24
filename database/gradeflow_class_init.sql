-- ============================================================================
-- GradeFlow 班级学生成绩管理系统 · MySQL 8 初始化脚本
--
-- 数据库：gradeflow_class_db
-- 应用账号：gradeflow_class_app
--
-- 隔离方式：
--   1. 使用本项目独立的数据库 gradeflow_class_db；
--   2. 表统一使用 gf_ 前缀；
--   3. 应用使用独立账号 gradeflow_class_app，只拥有本库的 DML 权限。
--
-- 适用环境：MySQL 8.0.16+（CHECK 约束需要 8.0.16 及以上）
-- 执行方式：mysql --default-character-set=utf8mb4 -u root -p < gradeflow_class_init.sql
-- 注意：脚本只创建/初始化自己的数据库和 gf_ 表，不删除、不修改其他数据库。
-- 演示数据中的学校、班级、学生和成绩均为虚构内容，仅用于功能演示。
-- ============================================================================

SET NAMES utf8mb4;
SET time_zone = '+08:00';

CREATE DATABASE IF NOT EXISTS gradeflow_class_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE gradeflow_class_db;

-- --------------------------------------------------------------------------
-- 班级：当前系统服务于一个班级，同时为以后扩展多班级保留外键关系。
-- --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gf_classes (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    school_name VARCHAR(80) NOT NULL,
    class_name VARCHAR(80) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_gf_classes_name (school_name, class_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------------------------
-- 考试：term_name 保存学年/学期，is_current 标记当前展示的考试。
-- 本项目读取 class_id 下 is_current = 1 的考试；当前只有一个演示班级，
-- 因此初始化数据中只保留一场当前考试。
-- --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gf_exams (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    class_id INT UNSIGNED NOT NULL,
    name VARCHAR(80) NOT NULL,
    term_name VARCHAR(80) NOT NULL,
    is_current TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_gf_exams_class_name (class_id, name, term_name),
    KEY idx_gf_exams_class_current (class_id, is_current),
    CONSTRAINT fk_gf_exams_class
        FOREIGN KEY (class_id) REFERENCES gf_classes (id)
        ON DELETE CASCADE,
    CONSTRAINT chk_gf_exams_current CHECK (is_current IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------------------------
-- 科目：统一六科，sort_order 控制页面展示顺序，tone 控制前端的科目颜色。
-- --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gf_subjects (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    name VARCHAR(40) NOT NULL,
    full_score SMALLINT UNSIGNED NOT NULL DEFAULT 100,
    tone VARCHAR(20) NOT NULL DEFAULT 'indigo',
    sort_order SMALLINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_gf_subjects_code (code),
    CONSTRAINT chk_gf_subjects_full_score CHECK (full_score > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------------------------
-- 学生：student_no 同时作为学生登录账号，因此全局唯一。
-- --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gf_students (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    class_id INT UNSIGNED NOT NULL,
    student_no VARCHAR(20) NOT NULL,
    name VARCHAR(40) NOT NULL,
    gender CHAR(1) NOT NULL,
    status VARCHAR(12) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_gf_students_no (student_no),
    KEY idx_gf_students_class (class_id),
    CONSTRAINT fk_gf_students_class
        FOREIGN KEY (class_id) REFERENCES gf_classes (id)
        ON DELETE CASCADE,
    CONSTRAINT chk_gf_students_gender CHECK (gender IN ('男', '女')),
    CONSTRAINT chk_gf_students_status CHECK (status IN ('ACTIVE', 'INACTIVE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------------------------
-- 登录账号：教师 student_id 为空；学生的账号通过 student_id 唯一关联。
-- 删除学生时，其账号随之删除。
-- --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gf_users (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    username VARCHAR(40) NOT NULL,
    password_hash VARCHAR(128) NOT NULL,
    password_salt VARCHAR(64) NOT NULL,
    role VARCHAR(16) NOT NULL,
    display_name VARCHAR(40) NOT NULL,
    student_id INT UNSIGNED NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_gf_users_username (username),
    UNIQUE KEY uk_gf_users_student (student_id),
    CONSTRAINT fk_gf_users_student
        FOREIGN KEY (student_id) REFERENCES gf_students (id)
        ON DELETE CASCADE,
    CONSTRAINT chk_gf_users_role CHECK (role IN ('TEACHER', 'STUDENT'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------------------------
-- 成绩：一名学生、一场考试、一个科目最多一条记录。
-- 0–100 分的业务范围同时由数据库 CHECK 约束兜底。
-- --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gf_scores (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    exam_id INT UNSIGNED NOT NULL,
    student_id INT UNSIGNED NOT NULL,
    subject_id INT UNSIGNED NOT NULL,
    score DECIMAL(5, 1) NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_gf_scores_exam_student_subject (exam_id, student_id, subject_id),
    KEY idx_gf_scores_student (student_id),
    KEY idx_gf_scores_exam_subject (exam_id, subject_id),
    CONSTRAINT fk_gf_scores_exam
        FOREIGN KEY (exam_id) REFERENCES gf_exams (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_gf_scores_student
        FOREIGN KEY (student_id) REFERENCES gf_students (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_gf_scores_subject
        FOREIGN KEY (subject_id) REFERENCES gf_subjects (id)
        ON DELETE RESTRICT,
    CONSTRAINT chk_gf_scores_range CHECK (score >= 0 AND score <= 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------------------------
-- 操作日志：不绑定用户外键，用户删除后历史记录仍可保留。
-- --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gf_activity_logs (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor VARCHAR(40) NOT NULL,
    action VARCHAR(80) NOT NULL,
    detail VARCHAR(255) NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY idx_gf_activity_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================================
-- 初始演示数据（INSERT IGNORE 使脚本可重复执行，不会覆盖已有业务数据）
-- ============================================================================

INSERT IGNORE INTO gf_classes (id, school_name, class_name)
VALUES (1, '启明中学', '高二（1）班');

INSERT IGNORE INTO gf_exams (id, class_id, name, term_name, is_current)
VALUES (1, 1, '期中考试', '2026—2027 学年 · 第一学期', 1);

INSERT IGNORE INTO gf_subjects (id, code, name, full_score, tone, sort_order) VALUES
    (1, 'chinese',   '语文', 100, 'indigo', 1),
    (2, 'math',      '数学', 100, 'mint',   2),
    (3, 'english',   '英语', 100, 'amber',  3),
    (4, 'physics',   '物理', 100, 'violet', 4),
    (5, 'chemistry', '化学', 100, 'sky',    5),
    (6, 'biology',   '生物', 100, 'coral',  6);

INSERT IGNORE INTO gf_students (id, class_id, student_no, name, gender, status) VALUES
    (1,  1, '20260101', '王梓涵', '男', 'ACTIVE'),
    (2,  1, '20260102', '李佳宁', '女', 'ACTIVE'),
    (3,  1, '20260103', '张宇航', '男', 'ACTIVE'),
    (4,  1, '20260104', '刘雨桐', '女', 'ACTIVE'),
    (5,  1, '20260105', '陈思远', '男', 'ACTIVE'),
    (6,  1, '20260106', '赵欣怡', '女', 'ACTIVE'),
    (7,  1, '20260107', '孙浩然', '男', 'ACTIVE'),
    (8,  1, '20260108', '周梦琪', '女', 'ACTIVE'),
    (9,  1, '20260109', '吴俊杰', '男', 'ACTIVE'),
    (10, 1, '20260110', '徐诗涵', '女', 'ACTIVE');

-- 默认密码均为 123456，使用 PBKDF2-HMAC-SHA256 独立盐值保存。
INSERT IGNORE INTO gf_users
    (id, username, password_hash, password_salt, role, display_name, student_id)
VALUES
    (1, 'teacher', 'zEQdvN2qryHgZ947MlSJ+kFCJfnKDJNg/lpxbGfMlsc=', '4QTRwYX4ZUIeWlxRfzPPnw==', 'TEACHER', '方老师', NULL),
    (2, '20260101', 'NZKaeYwNhlDe+ry+6OzgtqFMv2fMwgFCauzdHuM914g=', 'OSlO4JvoIDmjB/41YaitIw==', 'STUDENT', '王梓涵', 1),
    (3, '20260102', 'N5k9YWLkF5CW6sqPBtGzPEJCIL35pFtu7qEWn5yguS8=', 'GllhoD4QPLqrL6NeiLwTwg==', 'STUDENT', '李佳宁', 2),
    (4, '20260103', 'uC/0wTHK0GL7djMUwlLCyKyrOZf7wPdaWO4t9WxOf5k=', 'ncuP4mGhIIuQiW5ij9REcw==', 'STUDENT', '张宇航', 3),
    (5, '20260104', 'fIT3zi6GNN8/85wrmQpZQMRVg5UzV7FeaIisKt9ir28=', 'zizehmBuGNQ1Adxttrfk4A==', 'STUDENT', '刘雨桐', 4),
    (6, '20260105', '/ceQNGG+puN6W0sW8jwba87dV9OzRTz6oehXhdH1BMA=', 'oDGuQ03uIf+oQURpak6tPA==', 'STUDENT', '陈思远', 5),
    (7, '20260106', 'VVPjqYOddHo73zrer3mBxD7XJxAGMcZKcJCCcTW9pn8=', 'YvapZhiVxGcj1f1TOIZy8Q==', 'STUDENT', '赵欣怡', 6),
    (8, '20260107', 'quTAre1kh8Hzm6aqo0Qc7Wov+aZ+AzHW4ey9xm98/zI=', '/QQbQhq2v5g3NS1AqEyR6w==', 'STUDENT', '孙浩然', 7),
    (9, '20260108', '5sU0i4lunzRQXN2Y1je6veKnLdvrExjpQMCJEoxBiQ4=', 'eYX7hz/tC0kSx5ORmkcpcw==', 'STUDENT', '周梦琪', 8),
    (10, '20260109', '6JDW5IrNWvugBVIQcO0hb0vJ2TKn0DzInrIz/b8pJ4g=', 'ehfnsqakBz3TGB8M/+2J6w==', 'STUDENT', '吴俊杰', 9),
    (11, '20260110', 'Qs8kACWDSQBksyuVJekgBPWAI1nhtv3Sbkv5tblDfOI=', 'YxbaSiNng2aosFi6LzLi7g==', 'STUDENT', '徐诗涵', 10);

INSERT IGNORE INTO gf_scores (exam_id, student_id, subject_id, score) VALUES
    (1, 1, 1, 88.0), (1, 1, 2, 92.0), (1, 1, 3, 85.0), (1, 1, 4, 90.0), (1, 1, 5, 86.0), (1, 1, 6, 89.0),
    (1, 2, 1, 93.0), (1, 2, 2, 86.0), (1, 2, 3, 95.0), (1, 2, 4, 88.0), (1, 2, 5, 91.0), (1, 2, 6, 94.0),
    (1, 3, 1, 72.0), (1, 3, 2, 68.0), (1, 3, 3, 75.0), (1, 3, 4, 64.0), (1, 3, 5, 70.0), (1, 3, 6, 73.0),
    (1, 4, 1, 84.0), (1, 4, 2, 79.0), (1, 4, 3, 88.0), (1, 4, 4, 82.0), (1, 4, 5, 85.0), (1, 4, 6, 87.0),
    (1, 5, 1, 58.0), (1, 5, 2, 52.0), (1, 5, 3, 66.0), (1, 5, 4, 49.0), (1, 5, 5, 61.0), (1, 5, 6, 57.0),
    (1, 6, 1, 90.0), (1, 6, 2, 87.0), (1, 6, 3, 92.0), (1, 6, 4, 86.0), (1, 6, 5, 89.0), (1, 6, 6, 91.0),
    (1, 7, 1, 76.0), (1, 7, 2, 82.0), (1, 7, 3, 71.0), (1, 7, 4, 78.0), (1, 7, 5, 74.0), (1, 7, 6, 80.0),
    (1, 8, 1, 81.0), (1, 8, 2, 75.0), (1, 8, 3, 84.0), (1, 8, 4, 79.0), (1, 8, 5, 78.0), (1, 8, 6, 83.0),
    (1, 9, 1, 67.0), (1, 9, 2, 63.0), (1, 9, 3, 70.0), (1, 9, 4, 66.0), (1, 9, 5, 64.0), (1, 9, 6, 69.0),
    (1, 10, 1, 95.0), (1, 10, 2, 91.0), (1, 10, 3, 96.0), (1, 10, 4, 92.0), (1, 10, 5, 94.0), (1, 10, 6, 93.0);

INSERT IGNORE INTO gf_activity_logs (id, actor, action, detail, created_at) VALUES
    (1, '系统', '创建班级空间', '高二（1）班 · 10 名学生', NOW() - INTERVAL 1 DAY),
    (2, '系统', '导入本学期成绩', '6 个科目 · 60 条成绩已就绪', NOW() - INTERVAL 2 HOUR);

-- ============================================================================
-- 独立应用账号（只授予本库 DML 权限，不触碰其他数据库）
-- 默认密码：GradeFlowClass2026App
-- 如部署到其他电脑，可修改此密码，并同步修改 Database.java 或环境变量。
-- 演示环境使用最小权限，应用账号不需要任何建库或建表权限。
-- ============================================================================
CREATE USER IF NOT EXISTS 'gradeflow_class_app'@'localhost' IDENTIFIED BY 'GradeFlowClass2026App';
CREATE USER IF NOT EXISTS 'gradeflow_class_app'@'127.0.0.1' IDENTIFIED BY 'GradeFlowClass2026App';
ALTER USER 'gradeflow_class_app'@'localhost' IDENTIFIED BY 'GradeFlowClass2026App';
ALTER USER 'gradeflow_class_app'@'127.0.0.1' IDENTIFIED BY 'GradeFlowClass2026App';
GRANT SELECT, INSERT, UPDATE, DELETE ON gradeflow_class_db.* TO 'gradeflow_class_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON gradeflow_class_db.* TO 'gradeflow_class_app'@'127.0.0.1';
FLUSH PRIVILEGES;
