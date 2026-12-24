package com.gradeflow.model;

/**
 * 班级整体统计快照。
 */
public final class ClassStats {
    private final int studentCount;
    private final int subjectCount;
    private final int recordedScores;
    private final int passedScores;
    private final int excellentScores;
    private final double average;
    private final double passRate;
    private final double excellentRate;
    private final int atRiskCount;
    private final int excellentStudentCount;
    private final double highestStudentAverage;
    private final String topStudentName;

    public ClassStats(int studentCount, int subjectCount, int recordedScores, int passedScores,
                      int excellentScores, double average, double passRate, double excellentRate,
                      int atRiskCount, int excellentStudentCount, double highestStudentAverage,
                      String topStudentName) {
        this.studentCount = studentCount;
        this.subjectCount = subjectCount;
        this.recordedScores = recordedScores;
        this.passedScores = passedScores;
        this.excellentScores = excellentScores;
        this.average = average;
        this.passRate = passRate;
        this.excellentRate = excellentRate;
        this.atRiskCount = atRiskCount;
        this.excellentStudentCount = excellentStudentCount;
        this.highestStudentAverage = highestStudentAverage;
        this.topStudentName = topStudentName;
    }

    public int getStudentCount() {
        return studentCount;
    }

    public int getSubjectCount() {
        return subjectCount;
    }

    public int getRecordedScores() {
        return recordedScores;
    }

    public int getPassedScores() {
        return passedScores;
    }

    public int getExcellentScores() {
        return excellentScores;
    }

    public double getAverage() {
        return average;
    }

    public double getPassRate() {
        return passRate;
    }

    public double getExcellentRate() {
        return excellentRate;
    }

    public int getAtRiskCount() {
        return atRiskCount;
    }

    public int getExcellentStudentCount() {
        return excellentStudentCount;
    }

    public double getHighestStudentAverage() {
        return highestStudentAverage;
    }

    public String getTopStudentName() {
        return topStudentName;
    }
}
