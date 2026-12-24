package com.gradeflow.store;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * MySQL 连接配置。
 *
 * <p>默认使用本机的 gradeflow_class_db 独立数据库和 gradeflow_class_app 专用账号。
 * 若部署到其他电脑，可以通过环境变量覆盖，而不必改源码：
 * GRADEFLOW_DB_URL / GRADEFLOW_DB_USER / GRADEFLOW_DB_PASSWORD。</p>
 */
public final class Database {
    private static final String DEFAULT_URL =
            "jdbc:mysql://127.0.0.1:3306/gradeflow_class_db"
                    + "?useUnicode=true"
                    + "&characterEncoding=UTF-8"
                    + "&serverTimezone=Asia/Shanghai"
                    + "&useSSL=false"
                    + "&allowPublicKeyRetrieval=true"
                    + "&connectTimeout=5000"
                    + "&socketTimeout=10000";
    private static final String DEFAULT_USER = "gradeflow_class_app";
    private static final String DEFAULT_PASSWORD = "GradeFlowClass2026App";

    private static final String URL = resolve("GRADEFLOW_DB_URL", "gradeflow.db.url", DEFAULT_URL);
    private static final String USER = resolve("GRADEFLOW_DB_USER", "gradeflow.db.user", DEFAULT_USER);
    private static final String PASSWORD =
            resolve("GRADEFLOW_DB_PASSWORD", "gradeflow.db.password", DEFAULT_PASSWORD);

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            DriverManager.setLoginTimeout(5);
        } catch (ClassNotFoundException ex) {
            throw new ExceptionInInitializerError(
                    "未找到 MySQL JDBC 驱动，请确认 WEB-INF/lib 中存在 mysql-connector-j");
        }
    }

    private Database() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    /**
     * 用于启动日志，不包含密码。
     */
    public static String describeEndpoint() {
        return URL.replaceAll("\\?.*$", "") + "（账号：" + USER + "）";
    }

    private static String resolve(String envName, String propertyName, String fallback) {
        String envValue = System.getenv(envName);
        if (envValue != null && !envValue.trim().isEmpty()) {
            return envValue.trim();
        }
        String propertyValue = System.getProperty(propertyName);
        if (propertyValue != null && !propertyValue.trim().isEmpty()) {
            return propertyValue.trim();
        }
        return fallback;
    }
}
