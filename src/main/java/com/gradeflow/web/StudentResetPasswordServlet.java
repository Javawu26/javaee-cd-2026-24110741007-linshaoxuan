package com.gradeflow.web;

import com.gradeflow.model.Student;
import com.gradeflow.store.GradeStore;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "StudentResetPasswordServlet", urlPatterns = "/students/reset-password")
public class StudentResetPasswordServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!requireTeacher(request, response)) {
            return;
        }
        int id = intParam(request, "id", 0);
        Student student = id > 0 ? store.findStudent(id) : null;
        if (student == null) {
            flash(request, "error", "重置失败：学生不存在或已被移除。");
            redirect(request, response, "/students");
            return;
        }
        boolean reset = store.resetStudentPassword(id, currentUser(request).getDisplayName());
        if (reset) {
            flash(request, "success", student.getName() + " 的登录密码已重置为默认密码 "
                    + GradeStore.DEFAULT_PASSWORD + "。");
        } else {
            flash(request, "error", "密码重置失败，请稍后重试。");
        }
        redirect(request, response, "/students/detail?id=" + id);
    }
}
