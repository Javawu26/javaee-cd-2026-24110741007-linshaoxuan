package com.gradeflow.model;

/**
 * 科目定义。fullScore 用于展示与校验，本项目统一为 100 分制。
 */
public final class Subject {
    private final String code;
    private final String name;
    private final int fullScore;
    private final String tone;

    public Subject(String code, String name, int fullScore, String tone) {
        this.code = code;
        this.name = name;
        this.fullScore = fullScore;
        this.tone = tone;
    }

    public String getCode() {
        return code;
    }

    public String getName() {
        return name;
    }

    public int getFullScore() {
        return fullScore;
    }

    public String getTone() {
        return tone;
    }
}
