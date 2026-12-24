package com.gradeflow.util;

import java.util.Locale;

/**
 * 轻量 CSV 工具，导出文件带 UTF-8 BOM，Excel 可以直接正确识别中文。
 */
public final class CsvUtil {
    public static final String UTF8_BOM = "\uFEFF";

    private CsvUtil() {
    }

    public static String escape(String value) {
        if (value == null) {
            return "";
        }
        String safe = value;
        // Prevent a cell from being interpreted as a spreadsheet formula.
        if (!safe.isEmpty() && "=+-@".indexOf(safe.charAt(0)) >= 0) {
            safe = "'" + safe;
        }
        safe = safe.replace("\"", "\"\"");
        if (safe.contains(",") || safe.contains("\"") || safe.contains("\n") || safe.contains("\r")) {
            return "\"" + safe + "\"";
        }
        return safe;
    }

    public static String score(Double value) {
        if (value == null) {
            return "";
        }
        if (value == Math.rint(value)) {
            return String.format(Locale.US, "%.0f", value);
        }
        return String.format(Locale.US, "%.1f", value);
    }

    public static String number(double value) {
        return String.format(Locale.US, "%.2f", value);
    }
}
