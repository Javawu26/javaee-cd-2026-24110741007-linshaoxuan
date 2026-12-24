package com.gradeflow.model;

/**
 * 登录账号。学生账号与其学号一致，由系统在创建学生时自动生成。
 */
public final class User {
    private final String username;
    private String passwordHash;
    private String passwordSalt;
    private final Role role;
    private String displayName;
    private final Integer studentId;

    public User(String username, String passwordHash, String passwordSalt,
                Role role, String displayName, Integer studentId) {
        this.username = username;
        this.passwordHash = passwordHash;
        this.passwordSalt = passwordSalt;
        this.role = role;
        this.displayName = displayName;
        this.studentId = studentId;
    }

    public String getUsername() {
        return username;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public String getPasswordSalt() {
        return passwordSalt;
    }

    public void updatePassword(String passwordHash, String passwordSalt) {
        this.passwordHash = passwordHash;
        this.passwordSalt = passwordSalt;
    }

    public Role getRole() {
        return role;
    }

    public String getRoleLabel() {
        return role.getLabel();
    }

    public boolean isTeacher() {
        return role == Role.TEACHER;
    }

    public boolean isStudent() {
        return role == Role.STUDENT;
    }

    public String getDisplayName() {
        return displayName;
    }

    public void setDisplayName(String displayName) {
        this.displayName = displayName;
    }

    public Integer getStudentId() {
        return studentId;
    }

    public User copy() {
        return new User(username, passwordHash, passwordSalt, role, displayName, studentId);
    }
}
