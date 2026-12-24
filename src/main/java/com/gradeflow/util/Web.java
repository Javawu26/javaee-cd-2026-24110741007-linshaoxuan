package com.gradeflow.util;

import javax.servlet.http.HttpSession;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/**
 * JSP 展示相关的纯函数与小工具。所有用户可见字符串在输出前都应经过 esc()。
 */
public final class Web {
    private static final DateTimeFormatter DATE_FORMATTER =
            DateTimeFormatter.ofPattern("yyyy年M月d日", Locale.CHINA);
    private static final String[] WEEKDAYS = {"星期一", "星期二", "星期三", "星期四", "星期五", "星期六", "星期日"};

    private Web() {
    }

    public static String esc(Object value) {
        if (value == null) {
            return "";
        }
        return String.valueOf(value)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    public static String num(double value, int decimals) {
        if (Double.isNaN(value) || Double.isInfinite(value)) {
            return "—";
        }
        return String.format(Locale.US, "%." + Math.max(0, decimals) + "f", value);
    }

    public static String percent(double value) {
        if (Double.isNaN(value) || Double.isInfinite(value)) {
            return "—";
        }
        return num(value, 1) + "%";
    }

    public static String score(Double value) {
        if (value == null) {
            return "—";
        }
        if (value == Math.rint(value)) {
            return String.format(Locale.US, "%.0f", value);
        }
        return String.format(Locale.US, "%.1f", value);
    }

    public static String signed(double value) {
        return (value >= 0 ? "+" : "") + num(value, 1);
    }

    public static String barWidth(double value, double max) {
        if (max <= 0) {
            return "0";
        }
        double width = value / max * 100.0;
        width = Math.max(0, Math.min(100, width));
        return num(width, 1);
    }

    public static String clampPercent(double value) {
        double safe = Math.max(0, Math.min(100, value));
        return num(safe, 1);
    }

    public static String initials(String name) {
        if (name == null || name.trim().isEmpty()) {
            return "?";
        }
        return name.trim().substring(0, 1);
    }

    public static String avatarTone(int seed) {
        int index = Math.floorMod(seed, 6) + 1;
        return "avatar-tone-" + index;
    }

    public static String todayText() {
        LocalDate date = LocalDate.now();
        return DATE_FORMATTER.format(date) + " · " + WEEKDAYS[date.getDayOfWeek().getValue() - 1];
    }

    public static String greeting() {
        LocalTime now = LocalTime.now();
        if (now.getHour() < 6) {
            return "夜深了";
        }
        if (now.getHour() < 12) {
            return "早上好";
        }
        if (now.getHour() < 18) {
            return "下午好";
        }
        return "晚上好";
    }

    public static void flash(HttpSession session, String type, String message) {
        session.setAttribute("flashType", type);
        session.setAttribute("flashMessage", message);
    }

    public static Flash pullFlash(HttpSession session) {
        Object message = session.getAttribute("flashMessage");
        if (message == null) {
            return null;
        }
        Object type = session.getAttribute("flashType");
        session.removeAttribute("flashMessage");
        session.removeAttribute("flashType");
        return new Flash(type == null ? "info" : String.valueOf(type), String.valueOf(message));
    }

    public static final class Flash {
        private final String type;
        private final String message;

        public Flash(String type, String message) {
            this.type = type;
            this.message = message;
        }

        public String type() {
            return type;
        }

        public String message() {
            return message;
        }
    }
}
