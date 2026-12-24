package com.gradeflow.model;

/**
 * 系统角色。
 */
public enum Role {
    TEACHER("教师"),
    STUDENT("学生");

    private final String label;

    Role(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
