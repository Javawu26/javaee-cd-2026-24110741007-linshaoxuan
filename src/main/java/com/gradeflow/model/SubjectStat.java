package com.gradeflow.model;

/**
 * 单科统计。
 */
public final class SubjectStat {
    private final Subject subject;
    private final double average;
    private final double passRate;
    private final double excellentRate;
    private final double highest;
    private final double lowest;
    private final int recorded;

    public SubjectStat(Subject subject, double average, double passRate,
                       double excellentRate, double highest, double lowest, int recorded) {
        this.subject = subject;
        this.average = average;
        this.passRate = passRate;
        this.excellentRate = excellentRate;
        this.highest = highest;
        this.lowest = lowest;
        this.recorded = recorded;
    }

    public Subject getSubject() {
        return subject;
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

    public double getHighest() {
        return highest;
    }

    public double getLowest() {
        return lowest;
    }

    public int getRecorded() {
        return recorded;
    }
}
