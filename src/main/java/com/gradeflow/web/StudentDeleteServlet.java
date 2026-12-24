package com.gradeflow.web;

import com.gradeflow.model.Student;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "StudentDeleteServlet", urlPatterns = "/students/delete")
public class StudentDeleteServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!requireTeacher(request, response)) {
            return;
        }
        int id = intParam(request, "id", 0);
        Student student = id > 0 ? store.findStudent(id) : null;
        if (student == null) {
            flash(request, "error", "删除失败：学生不存在或已被移除。");
        } else {
            boolean removed = store.deleteStudent(id, currentUser(request).getDisplayName());
            if (removed) {
                flash(request, "success", student.getName() + " 已从班级名册中移除，其登录账号已一并删除。");
            } else {
                flash(request, "error", "删除失败，请稍后重试。");
            }
        }
        redirect(request, response, "/students");
    }
}
