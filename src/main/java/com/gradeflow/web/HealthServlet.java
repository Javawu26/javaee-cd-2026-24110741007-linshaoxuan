package com.gradeflow.web;

import com.gradeflow.store.Database;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 部署健康检查端点。
 * 返回应用状态与数据库 SELECT 1 的结果，便于部署后快速验证。
 */
@WebServlet(name = "HealthServlet", urlPatterns = "/health")
public class HealthServlet extends HttpServlet {
    private static final DateTimeFormatter FORMATTER =
            DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        boolean dbOk = false;
        String dbMessage = "not checked";
        try (Connection conn = Database.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT 1")) {
            if (rs.next()) {
                dbOk = true;
                dbMessage = "SELECT 1 OK";
            }
        } catch (Exception e) {
            dbMessage = e.getClass().getSimpleName() + ": " + e.getMessage();
        }
        PrintWriter out = response.getWriter();
        out.println("{");
        out.println("  \"status\": \"UP\",");
        out.println("  \"database\": " + (dbOk ? "\"UP\"" : "\"DOWN\"") + ",");
        out.println("  \"databaseMessage\": \"" + escape(dbMessage) + "\",");
        out.println("  \"time\": \"" + LocalDateTime.now().format(FORMATTER) + "\"");
        out.println("}");
    }

    private static String escape(String value) {
        return value == null ? "" : value.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
