package com.gradeflow.store;

import com.gradeflow.model.Activity;
import com.gradeflow.model.ClassStats;
import com.gradeflow.model.Role;
import com.gradeflow.model.ScoreBand;
import com.gradeflow.model.Student;
import com.gradeflow.model.StudentStat;
import com.gradeflow.model.Subject;
import com.gradeflow.model.SubjectStat;
import com.gradeflow.model.User;
import com.gradeflow.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.Deque;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * GradeFlow 数据仓库。
 *
 * <p>MySQL 是持久化数据源：启动时把当前班级快照加载到内存，所有读取和统计都在内存快照上完成；
 * 新增、更新、删除、改密码、成绩保存和操作日志都会同步写入 MySQL。这样既保持页面响应速度，
 * 又保证 Tomcat 重启后数据不会丢失。</p>
 *
 * <p>涉及可变状态的公开读写方法都使用 synchronized，JSP 拿到的是学生副本。数据库访问使用短连接，
 * 适合本项目的单机教学演示规模；若后续扩展为多节点部署，应改为连接池或直接数据库查询。</p>
 */
public final class GradeStore {
    public static final double PASS_SCORE = 60;
    public static final double EXCELLENT_SCORE = 85;
    public static final String DEFAULT_PASSWORD = "123456";

    private static final int MAX_ACTIVITIES = 20;
    private static final Logger LOG = Logger.getLogger(GradeStore.class.getName());
    private static final GradeStore INSTANCE = new GradeStore();

    private String schoolName;
    private String className;
    private String termName;
    private String examName;
    private int classId;
    private int examId;

    private final List<Subject> subjects = new ArrayList<>();
    private final Map<String, Integer> subjectIdsByCode = new LinkedHashMap<>();
    private final List<Student> students = new ArrayList<>();
    private final Map<String, User> users = new LinkedHashMap<>();
    private final Deque<Activity> activities = new ArrayDeque<>();

    private GradeStore() {
        reloadFromDatabase();
    }

    public static GradeStore getInstance() {
        return INSTANCE;
    }

    public String getSchoolName() {
        return schoolName;
    }

    public String getClassName() {
        return className;
    }

    public String getTermName() {
        return termName;
    }

    public String getExamName() {
        return examName;
    }

    public List<Subject> getSubjects() {
        return java.util.Collections.unmodifiableList(new java.util.ArrayList<>(subjects));
    }

    /* ---------------------------------------------------------------------
     * 启动加载
     * ------------------------------------------------------------------- */

    private void reloadFromDatabase() {
        try (Connection connection = Database.getConnection()) {
            loadContext(connection);
            loadSubjects(connection);
            loadStudents(connection);
            loadUsers(connection);
            loadScores(connection);
            loadActivities(connection);
        } catch (SQLException ex) {
            throw databaseError("读取班级数据", ex);
        }
    }

    private void loadContext(Connection connection) throws SQLException {
        String sql = "SELECT c.id AS class_id, c.school_name, c.class_name, "
                + "e.id AS exam_id, e.name AS exam_name, e.term_name "
                + "FROM gf_classes c "
                + "JOIN gf_exams e ON e.class_id = c.id AND e.is_current = 1 "
                + "ORDER BY c.id, e.id LIMIT 1";
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet rs = statement.executeQuery()) {
            if (!rs.next()) {
                throw new IllegalStateException(
                        "数据库尚未初始化：未找到当前班级或考试，请先执行 database/gradeflow_class_init.sql");
            }
            classId = rs.getInt("class_id");
            schoolName = rs.getString("school_name");
            className = rs.getString("class_name");
            examId = rs.getInt("exam_id");
            examName = rs.getString("exam_name");
            termName = rs.getString("term_name");
        }
    }

    private void loadSubjects(Connection connection) throws SQLException {
        subjects.clear();
        subjectIdsByCode.clear();
        String sql = "SELECT id, code, name, full_score, tone FROM gf_subjects "
                + "ORDER BY sort_order, id";
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet rs = statement.executeQuery()) {
            while (rs.next()) {
                Subject subject = new Subject(
                        rs.getString("code"),
                        rs.getString("name"),
                        rs.getInt("full_score"),
                        rs.getString("tone"));
                subjects.add(subject);
                subjectIdsByCode.put(subject.getCode(), rs.getInt("id"));
            }
        }
        if (subjects.isEmpty()) {
            throw new IllegalStateException("数据库缺少科目数据，请先执行 database/gradeflow_class_init.sql");
        }
    }

    private void loadStudents(Connection connection) throws SQLException {
        students.clear();
        String sql = "SELECT id, student_no, name, gender FROM gf_students "
                + "WHERE class_id = ? AND status = 'ACTIVE' ORDER BY student_no";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, classId);
            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    students.add(new Student(
                            rs.getInt("id"),
                            rs.getString("student_no"),
                            rs.getString("name"),
                            rs.getString("gender"),
                            java.util.Collections.emptyMap()));
                }
            }
        }
    }

    private void loadUsers(Connection connection) throws SQLException {
        users.clear();
        String sql = "SELECT username, password_hash, password_salt, role, display_name, student_id "
                + "FROM gf_users WHERE role = 'TEACHER' "
                + "OR student_id IN (SELECT id FROM gf_students WHERE class_id = ? AND status = 'ACTIVE') "
                + "ORDER BY id";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, classId);
            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    Role role = Role.valueOf(rs.getString("role"));
                    Object studentIdValue = rs.getObject("student_id");
                    Integer linkedStudentId = studentIdValue == null
                            ? null : ((Number) studentIdValue).intValue();
                    User user = new User(
                            rs.getString("username"),
                            rs.getString("password_hash"),
                            rs.getString("password_salt"),
                            role,
                            rs.getString("display_name"),
                            linkedStudentId);
                    users.put(user.getUsername(), user);
                }
            }
        }
    }

    private void loadScores(Connection connection) throws SQLException {
        Map<Integer, Student> studentById = new HashMap<>();
        for (Student student : students) {
            studentById.put(student.getId(), student);
        }

        Map<Integer, LinkedHashMap<String, Double>> scoresByStudent = new HashMap<>();
        String sql = "SELECT s.student_id, sub.code, s.score "
                + "FROM gf_scores s JOIN gf_subjects sub ON sub.id = s.subject_id "
                + "WHERE s.exam_id = ? ORDER BY s.student_id, sub.sort_order";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, examId);
            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    int studentId = rs.getInt("student_id");
                    if (!studentById.containsKey(studentId)) {
                        continue;
                    }
                    scoresByStudent
                            .computeIfAbsent(studentId, ignored -> new LinkedHashMap<>())
                            .put(rs.getString("code"), rs.getDouble("score"));
                }
            }
        }

        for (Student student : students) {
            student.setScores(scoresByStudent.getOrDefault(student.getId(), new LinkedHashMap<>()));
        }
    }

    private void loadActivities(Connection connection) throws SQLException {
        activities.clear();
        String sql = "SELECT id, actor, action, detail, created_at FROM gf_activity_logs "
                + "ORDER BY created_at DESC, id DESC LIMIT " + MAX_ACTIVITIES;
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet rs = statement.executeQuery()) {
            while (rs.next()) {
                activities.addLast(new Activity(
                        rs.getLong("id"),
                        toLocalDateTime(rs),
                        rs.getString("actor"),
                        rs.getString("action"),
                        rs.getString("detail")));
            }
        }
    }

    private static LocalDateTime toLocalDateTime(ResultSet rs) throws SQLException {
        java.sql.Timestamp timestamp = rs.getTimestamp("created_at");
        return timestamp == null ? LocalDateTime.now() : timestamp.toLocalDateTime();
    }

    /* ---------------------------------------------------------------------
     * 登录与账号
     * ------------------------------------------------------------------- */

    public synchronized User authenticate(String username, String rawPassword) {
        if (username == null || rawPassword == null) {
            return null;
        }
        User user = users.get(username.trim());
        if (user == null) {
            return null;
        }
        if (!PasswordUtil.verify(rawPassword, user.getPasswordHash(), user.getPasswordSalt())) {
            return null;
        }
        return user.copy();
    }

    public synchronized boolean changePassword(String username, String currentPassword, String newPassword) {
        User user = users.get(username);
        if (user == null) {
            return false;
        }
        if (!PasswordUtil.verify(currentPassword, user.getPasswordHash(), user.getPasswordSalt())) {
            return false;
        }

        PasswordUtil.HashedPassword hashed = PasswordUtil.hash(newPassword);
        String sql = "UPDATE gf_users SET password_hash = ?, password_salt = ? WHERE username = ?";
        try (Connection connection = Database.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, hashed.hash());
            statement.setString(2, hashed.salt());
            statement.setString(3, username);
            if (statement.executeUpdate() != 1) {
                return false;
            }
        } catch (SQLException ex) {
            throw databaseError("修改密码", ex);
        }

        user.updatePassword(hashed.hash(), hashed.salt());
        if (user.isTeacher()) {
            log(user.getDisplayName(), "更新账号安全", "教师登录密码已修改");
        }
        return true;
    }

    public synchronized User getUser(String username) {
        User user = users.get(username);
        return user == null ? null : user.copy();
    }

    public synchronized boolean resetStudentPassword(int studentId, String actor) {
        Student student = findStudentInternal(studentId);
        if (student == null) {
            return false;
        }
        User user = users.get(student.getStudentNo());
        if (user == null) {
            return false;
        }

        PasswordUtil.HashedPassword hashed = PasswordUtil.hash(DEFAULT_PASSWORD);
        String sql = "UPDATE gf_users SET password_hash = ?, password_salt = ? WHERE username = ?";
        try (Connection connection = Database.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, hashed.hash());
            statement.setString(2, hashed.salt());
            statement.setString(3, user.getUsername());
            if (statement.executeUpdate() != 1) {
                return false;
            }
        } catch (SQLException ex) {
            throw databaseError("重置学生密码", ex);
        }

        user.updatePassword(hashed.hash(), hashed.salt());
        log(actor, "重置学生密码", student.getName() + " 的登录密码已恢复为默认密码");
        return true;
    }

    /* ---------------------------------------------------------------------
     * 学生与成绩
     * ------------------------------------------------------------------- */

    public synchronized List<Student> getStudents() {
        return getStudents(null);
    }

    public synchronized List<Student> getStudents(String query) {
        String needle = query == null ? "" : query.trim().toLowerCase(Locale.ROOT);
        return students.stream()
                .filter(student -> needle.isEmpty()
                        || student.getName().toLowerCase(Locale.ROOT).contains(needle)
                        || student.getStudentNo().toLowerCase(Locale.ROOT).contains(needle))
                .sorted(Comparator.comparing(Student::getStudentNo))
                .map(Student::copy)
                .collect(java.util.stream.Collectors.toList());
    }

    public synchronized Student findStudent(int id) {
        Student student = findStudentInternal(id);
        return student == null ? null : student.copy();
    }

    public synchronized Student findStudentByNo(String studentNo) {
        return students.stream()
                .filter(student -> student.getStudentNo().equals(studentNo))
                .findFirst()
                .map(Student::copy)
                .orElse(null);
    }

    public synchronized Student getStudentForUser(User user) {
        if (user == null || user.getStudentId() == null) {
            return null;
        }
        Student student = findStudentInternal(user.getStudentId());
        return student == null ? null : student.copy();
    }

    public synchronized Student createStudent(String studentNo, String name, String gender, String actor) {
        String safeNo = studentNo == null ? "" : studentNo.trim();
        String safeName = name == null ? "" : name.trim();
        String safeGender = normalizeGender(gender);

        if (!safeNo.matches("[A-Za-z0-9]{4,20}")) {
            throw new IllegalArgumentException("学号需为 4–20 位字母或数字");
        }
        if (safeName.length() < 2 || safeName.length() > 20) {
            throw new IllegalArgumentException("姓名长度需在 2–20 个字符之间");
        }
        if (safeGender == null) {
            throw new IllegalArgumentException("请选择有效的性别");
        }
        boolean duplicate = users.keySet().stream().anyMatch(item -> item.equalsIgnoreCase(safeNo));
        if (duplicate) {
            throw new IllegalArgumentException("学号 " + safeNo + " 已存在");
        }

        PasswordUtil.HashedPassword hashed = PasswordUtil.hash(DEFAULT_PASSWORD);
        int newId;

        try (Connection connection = Database.getConnection()) {
            connection.setAutoCommit(false);
            try {
                String studentSql = "INSERT INTO gf_students "
                        + "(class_id, student_no, name, gender, status) VALUES (?, ?, ?, ?, 'ACTIVE')";
                try (PreparedStatement statement = connection.prepareStatement(
                        studentSql, Statement.RETURN_GENERATED_KEYS)) {
                    statement.setInt(1, classId);
                    statement.setString(2, safeNo);
                    statement.setString(3, safeName);
                    statement.setString(4, safeGender);
                    statement.executeUpdate();
                    try (ResultSet keys = statement.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("未能获取新增学生的编号");
                        }
                        newId = keys.getInt(1);
                    }
                }

                String userSql = "INSERT INTO gf_users "
                        + "(username, password_hash, password_salt, role, display_name, student_id) "
                        + "VALUES (?, ?, ?, 'STUDENT', ?, ?)";
                try (PreparedStatement statement = connection.prepareStatement(userSql)) {
                    statement.setString(1, safeNo);
                    statement.setString(2, hashed.hash());
                    statement.setString(3, hashed.salt());
                    statement.setString(4, safeName);
                    statement.setInt(5, newId);
                    statement.executeUpdate();
                }

                connection.commit();
            } catch (SQLException ex) {
                rollbackQuietly(connection);
                if ("23000".equals(ex.getSQLState())) {
                    throw new IllegalArgumentException("学号 " + safeNo + " 已存在或账号冲突");
                }
                throw databaseError("新增学生", ex);
            } catch (RuntimeException ex) {
                rollbackQuietly(connection);
                throw ex;
            }
        } catch (SQLException ex) {
            throw databaseError("新增学生", ex);
        }

        Student student = new Student(newId, safeNo, safeName, safeGender, java.util.Collections.emptyMap());
        students.add(student);
        users.put(safeNo, new User(safeNo, hashed.hash(), hashed.salt(),
                Role.STUDENT, safeName, newId));
        log(actor, "新增学生", safeName + "（" + safeNo + "）已加入班级");
        return student.copy();
    }

    public synchronized Student updateStudent(int id, String name, String gender, String actor) {
        Student student = findStudentInternal(id);
        if (student == null) {
            return null;
        }
        String safeName = name == null ? "" : name.trim();
        String safeGender = normalizeGender(gender);
        if (safeName.length() < 2 || safeName.length() > 20) {
            throw new IllegalArgumentException("姓名长度需在 2–20 个字符之间");
        }
        if (safeGender == null) {
            throw new IllegalArgumentException("请选择有效的性别");
        }

        try (Connection connection = Database.getConnection()) {
            connection.setAutoCommit(false);
            try {
                String studentSql = "UPDATE gf_students SET name = ?, gender = ? "
                        + "WHERE id = ? AND class_id = ?";
                try (PreparedStatement statement = connection.prepareStatement(studentSql)) {
                    statement.setString(1, safeName);
                    statement.setString(2, safeGender);
                    statement.setInt(3, id);
                    statement.setInt(4, classId);
                    if (statement.executeUpdate() != 1) {
                        rollbackQuietly(connection);
                        return null;
                    }
                }

                try (PreparedStatement statement = connection.prepareStatement(
                        "UPDATE gf_users SET display_name = ? WHERE student_id = ?")) {
                    statement.setString(1, safeName);
                    statement.setInt(2, id);
                    statement.executeUpdate();
                }
                connection.commit();
            } catch (SQLException ex) {
                rollbackQuietly(connection);
                throw databaseError("更新学生信息", ex);
            }
        } catch (SQLException ex) {
            throw databaseError("更新学生信息", ex);
        }

        student.setName(safeName);
        student.setGender(safeGender);
        User user = users.get(student.getStudentNo());
        if (user != null) {
            user.setDisplayName(safeName);
        }
        log(actor, "更新学生信息", student.getName() + " 的名册信息已更新");
        return student.copy();
    }

    public synchronized boolean deleteStudent(int id, String actor) {
        Student target = findStudentInternal(id);
        if (target == null) {
            return false;
        }

        try (Connection connection = Database.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "DELETE FROM gf_students WHERE id = ? AND class_id = ?")) {
            statement.setInt(1, id);
            statement.setInt(2, classId);
            if (statement.executeUpdate() != 1) {
                return false;
            }
        } catch (SQLException ex) {
            throw databaseError("删除学生", ex);
        }

        students.remove(target);
        users.values().removeIf(user -> user.getStudentId() != null && user.getStudentId() == id);
        log(actor, "移除学生", target.getName() + "（" + target.getStudentNo() + "）已从名册移除");
        return true;
    }

    /**
     * 一次性保存全班成绩。先完整校验，再在一个数据库事务中替换，避免只保存一半的数据。
     *
     * @return 实际写入的成绩条数
     */
    public synchronized int saveAllScores(Map<Integer, Map<String, Double>> scoresByStudent, String actor) {
        LinkedHashMap<Integer, LinkedHashMap<String, Double>> prepared = new LinkedHashMap<>();
        int scoreCount = 0;

        for (Map.Entry<Integer, Map<String, Double>> entry : scoresByStudent.entrySet()) {
            Student student = findStudentInternal(entry.getKey());
            if (student == null) {
                continue;
            }
            LinkedHashMap<String, Double> clean = new LinkedHashMap<>();
            for (Subject subject : subjects) {
                Double value = entry.getValue().get(subject.getCode());
                if (value == null) {
                    continue;
                }
                if (Double.isNaN(value) || Double.isInfinite(value)
                        || value < 0 || value > subject.getFullScore()) {
                    throw new IllegalArgumentException(
                            student.getName() + "的" + subject.getName() + "成绩需在 0–100 之间");
                }
                clean.put(subject.getCode(), Math.round(value * 10.0) / 10.0);
            }
            prepared.put(entry.getKey(), clean);
            scoreCount += clean.size();
        }

        try (Connection connection = Database.getConnection()) {
            connection.setAutoCommit(false);
            try (PreparedStatement delete = connection.prepareStatement(
                    "DELETE FROM gf_scores WHERE exam_id = ? AND student_id = ?");
                 PreparedStatement insert = connection.prepareStatement(
                         "INSERT INTO gf_scores (exam_id, student_id, subject_id, score) "
                                 + "VALUES (?, ?, ?, ?)")) {
                for (Map.Entry<Integer, LinkedHashMap<String, Double>> entry : prepared.entrySet()) {
                    delete.setInt(1, examId);
                    delete.setInt(2, entry.getKey());
                    delete.addBatch();

                    for (Map.Entry<String, Double> score : entry.getValue().entrySet()) {
                        Integer subjectId = subjectIdsByCode.get(score.getKey());
                        if (subjectId == null) {
                            continue;
                        }
                        insert.setInt(1, examId);
                        insert.setInt(2, entry.getKey());
                        insert.setInt(3, subjectId);
                        insert.setDouble(4, score.getValue());
                        insert.addBatch();
                    }
                }
                delete.executeBatch();
                insert.executeBatch();
                connection.commit();
            } catch (SQLException ex) {
                rollbackQuietly(connection);
                throw databaseError("保存成绩", ex);
            }
        } catch (SQLException ex) {
            throw databaseError("保存成绩", ex);
        }

        for (Map.Entry<Integer, LinkedHashMap<String, Double>> entry : prepared.entrySet()) {
            Student student = findStudentInternal(entry.getKey());
            if (student != null) {
                student.setScores(entry.getValue());
            }
        }
        log(actor, "批量录入学生成绩",
                prepared.size() + " 名学生 · " + scoreCount + " 条成绩已保存");
        return scoreCount;
    }

    public synchronized void recordExport(String actor, String detail) {
        log(actor, "导出成绩数据", detail);
    }

    /* ---------------------------------------------------------------------
     * 统计
     * ------------------------------------------------------------------- */

    public synchronized List<StudentStat> getStudentStats() {
        List<StudentStat> calculated = new ArrayList<>();
        for (Student student : students) {
            int recorded = student.getRecordedCount();
            int passed = student.getPassedCount();
            double total = student.getTotal();
            double average = recorded == 0 ? 0 : total / recorded;
            double passRate = recorded == 0 ? 0 : passed * 100.0 / recorded;
            calculated.add(new StudentStat(student.copy(), 0, total, average,
                    recorded, passed, passRate));
        }

        calculated.sort(Comparator.comparingDouble(StudentStat::getAverage).reversed()
                .thenComparing(Comparator.comparingDouble(StudentStat::getTotal).reversed())
                .thenComparing(stat -> stat.getStudent().getStudentNo()));

        List<StudentStat> ranked = new ArrayList<>(calculated.size());
        for (int i = 0; i < calculated.size(); i++) {
            StudentStat stat = calculated.get(i);
            ranked.add(new StudentStat(stat.getStudent(), i + 1, stat.getTotal(), stat.getAverage(),
                    stat.getRecordedCount(), stat.getPassedCount(), stat.getPassRate()));
        }
        return java.util.Collections.unmodifiableList(new java.util.ArrayList<>(ranked));
    }

    public synchronized StudentStat getStudentStat(int studentId) {
        return getStudentStats().stream()
                .filter(stat -> stat.getStudent().getId() == studentId)
                .findFirst()
                .orElse(null);
    }

    public synchronized ClassStats getClassStats() {
        int recorded = 0;
        int passed = 0;
        int excellent = 0;
        double sum = 0;
        for (Student student : students) {
            for (Double score : student.getScores().values()) {
                recorded++;
                sum += score;
                if (score >= PASS_SCORE) {
                    passed++;
                }
                if (score >= EXCELLENT_SCORE) {
                    excellent++;
                }
            }
        }

        List<StudentStat> stats = getStudentStats();
        int atRisk = 0;
        int excellentStudents = 0;
        double highestAverage = 0;
        String topStudent = "—";
        for (StudentStat stat : stats) {
            if (stat.getRecordedCount() == 0) {
                continue;
            }
            if (stat.getAverage() < PASS_SCORE) {
                atRisk++;
            }
            if (stat.getAverage() >= EXCELLENT_SCORE) {
                excellentStudents++;
            }
            if (stat.getAverage() > highestAverage) {
                highestAverage = stat.getAverage();
                topStudent = stat.getStudent().getName();
            }
        }

        double average = recorded == 0 ? 0 : sum / recorded;
        double passRate = recorded == 0 ? 0 : passed * 100.0 / recorded;
        double excellentRate = recorded == 0 ? 0 : excellent * 100.0 / recorded;
        return new ClassStats(students.size(), subjects.size(), recorded, passed, excellent,
                average, passRate, excellentRate, atRisk, excellentStudents,
                highestAverage, topStudent);
    }

    public synchronized List<SubjectStat> getSubjectStats() {
        List<SubjectStat> result = new ArrayList<>();
        for (Subject subject : subjects) {
            int recorded = 0;
            int passed = 0;
            int excellent = 0;
            double sum = 0;
            double highest = Double.NEGATIVE_INFINITY;
            double lowest = Double.POSITIVE_INFINITY;
            for (Student student : students) {
                Double score = student.getScore(subject.getCode());
                if (score == null) {
                    continue;
                }
                recorded++;
                sum += score;
                highest = Math.max(highest, score);
                lowest = Math.min(lowest, score);
                if (score >= PASS_SCORE) {
                    passed++;
                }
                if (score >= EXCELLENT_SCORE) {
                    excellent++;
                }
            }
            double average = recorded == 0 ? 0 : sum / recorded;
            double passRate = recorded == 0 ? 0 : passed * 100.0 / recorded;
            double excellentRate = recorded == 0 ? 0 : excellent * 100.0 / recorded;
            result.add(new SubjectStat(subject, average, passRate, excellentRate,
                    recorded == 0 ? 0 : highest, recorded == 0 ? 0 : lowest, recorded));
        }
        return java.util.Collections.unmodifiableList(new java.util.ArrayList<>(result));
    }

    public synchronized List<ScoreBand> getScoreDistribution() {
        int[] counts = new int[5];
        int total = 0;
        for (Student student : students) {
            for (Double score : student.getScores().values()) {
                total++;
                if (score >= 90) {
                    counts[0]++;
                } else if (score >= 80) {
                    counts[1]++;
                } else if (score >= 70) {
                    counts[2]++;
                } else if (score >= 60) {
                    counts[3]++;
                } else {
                    counts[4]++;
                }
            }
        }
        String[] labels = {"90–100", "80–89", "70–79", "60–69", "60 以下"};
        String[] tones = {"success", "sky", "primary", "warning", "danger"};
        List<ScoreBand> bands = new ArrayList<>();
        for (int i = 0; i < labels.length; i++) {
            double percent = total == 0 ? 0 : counts[i] * 100.0 / total;
            bands.add(new ScoreBand(labels[i], counts[i], percent, tones[i]));
        }
        return java.util.Collections.unmodifiableList(new java.util.ArrayList<>(bands));
    }

    public synchronized List<Activity> getActivities(int limit) {
        int safeLimit = Math.max(0, limit);
        List<Activity> result = new ArrayList<>();
        for (Activity activity : activities) {
            if (result.size() >= safeLimit) {
                break;
            }
            result.add(activity);
        }
        return java.util.Collections.unmodifiableList(new java.util.ArrayList<>(result));
    }

    /* ---------------------------------------------------------------------
     * 内部实现
     * ------------------------------------------------------------------- */

    private Student findStudentInternal(int id) {
        return students.stream()
                .filter(student -> student.getId() == id)
                .findFirst()
                .orElse(null);
    }

    private static String normalizeGender(String gender) {
        if (gender == null) {
            return null;
        }
        String safe = gender.trim();
        return ("男".equals(safe) || "女".equals(safe)) ? safe : null;
    }

    private void log(String actor, String action, String detail) {
        String safeActor = actor == null || actor.trim().isEmpty() ? "系统" : actor;
        long activityId = 0;
        String sql = "INSERT INTO gf_activity_logs (actor, action, detail) VALUES (?, ?, ?)";
        try (Connection connection = Database.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, safeActor);
            statement.setString(2, action);
            statement.setString(3, detail);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    activityId = keys.getLong(1);
                }
            }
        } catch (SQLException ex) {
            LOG.log(Level.WARNING, "操作日志写入 MySQL 失败：" + action, ex);
        }

        Activity activity = new Activity(activityId, LocalDateTime.now(),
                safeActor, action, detail);
        activities.addFirst(activity);
        while (activities.size() > MAX_ACTIVITIES) {
            activities.removeLast();
        }
    }

    private static void rollbackQuietly(Connection connection) {
        try {
            connection.rollback();
        } catch (SQLException ex) {
            LOG.log(Level.WARNING, "数据库事务回滚失败", ex);
        }
    }

    private static IllegalStateException databaseError(String operation, SQLException ex) {
        return new IllegalStateException(
                "数据库操作失败（" + operation + "）：" + ex.getMessage(), ex);
    }
}
