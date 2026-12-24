package com.gradeflow.model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/**
 * 教师端最近操作记录（内存演示版，不落库）。
 */
public final class Activity {
    private static final DateTimeFormatter TIME_TODAY = DateTimeFormatter.ofPattern("HH:mm", Locale.CHINA);
    private static final DateTimeFormatter TIME_OTHER = DateTimeFormatter.ofPattern("MM月dd日 HH:mm", Locale.CHINA);

    private final long id;
    private final LocalDateTime occurredAt;
    private final String actor;
    private final String action;
    private final String detail;

    public Activity(long id, LocalDateTime occurredAt, String actor, String action, String detail) {
        this.id = id;
        this.occurredAt = occurredAt;
        this.actor = actor;
        this.action = action;
        this.detail = detail;
    }

    public long getId() {
        return id;
    }

    public LocalDateTime getOccurredAt() {
        return occurredAt;
    }

    public String getActor() {
        return actor;
    }

    public String getAction() {
        return action;
    }

    public String getDetail() {
        return detail;
    }

    public String getTimeText() {
        if (occurredAt.toLocalDate().equals(LocalDate.now())) {
            return TIME_TODAY.format(occurredAt);
        }
        return TIME_OTHER.format(occurredAt);
    }
}
