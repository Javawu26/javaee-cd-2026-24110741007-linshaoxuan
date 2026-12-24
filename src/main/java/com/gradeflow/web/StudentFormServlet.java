package com.gradeflow.web;

import com.gradeflow.model.Student;
import com.gradeflow.store.GradeStore;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "StudentFormServlet", urlPatterns = "/students/form")
public class StudentFormServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!requireTeacher(request, response)) {
            return;
        }

        int id = intParam(request, "id", 0);
        if (id > 0) {
            Student student = store.findStudent(id);
            if (student == null) {
                flash(request, "error", "没有找到这名学生，可能已被移除。");
                redirect(request, response, "/students");
                return;
            }
            request.setAttribute("mode", "edit");
            request.setAttribute("student", student);
            request.setAttribute("formNo", student.getStudentNo());
            request.setAttribute("formName", student.getName());
            request.setAttribute("formGender", student.getGender());
        } else {
            request.setAttribute("mode", "create");
            request.setAttribute("formNo", "");
            request.setAttribute("formName", "");
            request.setAttribute("formGender", "男");
        }
        render(request, response, "student-form");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!requireTeacher(request, response)) {
            return;
        }

        int id = intParam(request, "id", 0);
        String formNo = param(request, "studentNo");
        String formName = param(request, "name");
        String formGender = param(request, "gender", "男");
        List<String> errors = new ArrayList<>();

        Student existing = id > 0 ? store.findStudent(id) : null;
        if (id > 0 && existing == null) {
            flash(request, "error", "没有找到这名学生，可能已被移除。");
            redirect(request, response, "/students");
            return;
        }
        if (id > 0) {
            formNo = existing.getStudentNo();
        }

        try {
            Student saved;
            if (id > 0) {
                saved = store.updateStudent(id, formName, formGender, currentUser(request).getDisplayName());
            } else {
                saved = store.createStudent(formNo, formName, formGender, currentUser(request).getDisplayName());
            }
            if (saved == null) {
                errors.add("保存失败，请稍后重试。");
            } else {
                if (id > 0) {
                    flash(request, "success", saved.getName() + " 的名册信息已更新。");
                } else {
                    flash(request, "success", "已创建 " + saved.getName()
                            + " 的学生档案。登录账号为学号，初始密码 " + GradeStore.DEFAULT_PASSWORD + "。");
                }
                redirect(request, response, "/students/detail?id=" + saved.getId());
                return;
            }
        } catch (IllegalArgumentException ex) {
            errors.add(ex.getMessage());
        }

        request.setAttribute("mode", id > 0 ? "edit" : "create");
        request.setAttribute("student", existing);
        request.setAttribute("formNo", formNo);
        request.setAttribute("formName", formName);
        request.setAttribute("formGender", formGender);
        request.setAttribute("errors", errors);
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        render(request, response, "student-form");
    }
}
