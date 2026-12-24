package com.gradeflow.model;

/**
 * 成绩分布区间。
 */
public final class ScoreBand {
    private final String label;
    private final int count;
    private final double percent;
    private final String tone;

    public ScoreBand(String label, int count, double percent, String tone) {
        this.label = label;
        this.count = count;
        this.percent = percent;
        this.tone = tone;
    }

    public String getLabel() {
        return label;
    }

    public int getCount() {
        return count;
    }

    public double getPercent() {
        return percent;
    }

    public String getTone() {
        return tone;
    }
}
