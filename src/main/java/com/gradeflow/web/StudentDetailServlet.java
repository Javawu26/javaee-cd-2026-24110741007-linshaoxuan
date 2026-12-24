package com.gradeflow.web;

import com.gradeflow.model.Student;
import com.gradeflow.model.StudentStat;
import com.gradeflow.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "StudentDetailServlet", urlPatterns = "/students/detail")
public class StudentDetailServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!requireTeacher(request, response)) {
            return;
        }
        int id = intParam(request, "id", 0);
        Student student = store.findStudent(id);
        if (student == null) {
            flash(request, "error", "没有找到这名学生，可能已被移除。");
            redirect(request, response, "/students");
            return;
        }

        StudentStat stat = store.getStudentStat(id);
        User studentAccount = store.getUser(student.getStudentNo());
        request.setAttribute("student", student);
        request.setAttribute("studentStat", stat);
        request.setAttribute("studentAccount", studentAccount);
        request.setAttribute("subjectStats", store.getSubjectStats());
        request.setAttribute("classStats", store.getClassStats());
        render(request, response, "student-detail");
    }
}
