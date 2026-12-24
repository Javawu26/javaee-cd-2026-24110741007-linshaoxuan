package com.gradeflow.model;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 学生及其各科成绩。成绩允许为空（表示尚未录入），空值不参与平均分与及格率计算。
 */
public final class Student {
    private final int id;
    private final String studentNo;
    private String name;
    private String gender;
    private final Map<String, Double> scores;

    public Student(int id, String studentNo, String name, String gender, Map<String, Double> scores) {
        this.id = id;
        this.studentNo = studentNo;
        this.name = name;
        this.gender = gender;
        this.scores = new LinkedHashMap<>(scores);
    }

    public int getId() {
        return id;
    }

    public String getStudentNo() {
        return studentNo;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public Map<String, Double> getScores() {
        return new LinkedHashMap<>(scores);
    }

    public void setScores(Map<String, Double> newScores) {
        scores.clear();
        scores.putAll(newScores);
    }

    public Double getScore(String subjectCode) {
        return scores.get(subjectCode);
    }

    public boolean hasScore(String subjectCode) {
        return scores.containsKey(subjectCode);
    }

    public int getRecordedCount() {
        return scores.size();
    }

    public double getTotal() {
        double total = 0;
        for (Double score : scores.values()) {
            total += score;
        }
        return total;
    }

    public double getAverage() {
        if (scores.isEmpty()) {
            return 0;
        }
        return getTotal() / scores.size();
    }

    public int getPassedCount() {
        int count = 0;
        for (Double score : scores.values()) {
            if (score >= 60) {
                count++;
            }
        }
        return count;
    }

    public double getPassRate() {
        if (scores.isEmpty()) {
            return 0;
        }
        return getPassedCount() * 100.0 / scores.size();
    }

    public Student copy() {
        return new Student(id, studentNo, name, gender, scores);
    }
}
