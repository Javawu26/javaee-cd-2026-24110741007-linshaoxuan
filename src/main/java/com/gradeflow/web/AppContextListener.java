package com.gradeflow.web;

import com.gradeflow.store.Database;
import com.gradeflow.store.GradeStore;
import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

/**
 * 启动时加载演示数据，并把班级公共信息放入应用上下文，供所有 JSP 使用。
 */
@WebListener
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent event) {
        ServletContext context = event.getServletContext();
        try {
            GradeStore store = GradeStore.getInstance();
            context.setAttribute("schoolName", store.getSchoolName());
            context.setAttribute("className", store.getClassName());
            context.setAttribute("termName", store.getTermName());
            context.setAttribute("examName", store.getExamName());
            context.log("GradeFlow 已启动：" + store.getClassName() + "，"
                    + store.getStudents().size() + " 名学生，"
                    + store.getSubjects().size() + " 个科目。"
                    + "MySQL 持久化已启用：" + Database.describeEndpoint());
        } catch (RuntimeException ex) {
            context.log("GradeFlow 启动失败：无法初始化 MySQL 数据库。"
                    + "请确认 MySQL 已启动、gradeflow_class_db 已初始化，且 JDBC 驱动已打包。", ex);
            throw ex;
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) {
        event.getServletContext().log("GradeFlow 已停止。");
    }
}
