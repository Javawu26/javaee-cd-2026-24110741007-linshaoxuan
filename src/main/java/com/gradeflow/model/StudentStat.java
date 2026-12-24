package com.gradeflow.model;

/**
 * 单个学生的成绩汇总与班级排名。
 */
public final class StudentStat {
    private final Student student;
    private final int rank;
    private final double total;
    private final double average;
    private final int recordedCount;
    private final int passedCount;
    private final double passRate;

    public StudentStat(Student student, int rank, double total, double average,
                       int recordedCount, int passedCount, double passRate) {
        this.student = student;
        this.rank = rank;
        this.total = total;
        this.average = average;
        this.recordedCount = recordedCount;
        this.passedCount = passedCount;
        this.passRate = passRate;
    }

    public Student getStudent() {
        return student;
    }

    public int getRank() {
        return rank;
    }

    public double getTotal() {
        return total;
    }

    public double getAverage() {
        return average;
    }

    public int getRecordedCount() {
        return recordedCount;
    }

    public int getPassedCount() {
        return passedCount;
    }

    public double getPassRate() {
        return passRate;
    }

    public String getLevel() {
        if (recordedCount == 0) {
            return "待录入";
        }
        if (average >= 85) {
            return "优秀";
        }
        if (average >= 70) {
            return "良好";
        }
        if (average >= 60) {
            return "及格";
        }
        return "待提升";
    }

    public String getLevelTone() {
        if (recordedCount == 0) {
            return "neutral";
        }
        if (average >= 85) {
            return "success";
        }
        if (average >= 70) {
            return "primary";
        }
        if (average >= 60) {
            return "warning";
        }
        return "danger";
    }
}
