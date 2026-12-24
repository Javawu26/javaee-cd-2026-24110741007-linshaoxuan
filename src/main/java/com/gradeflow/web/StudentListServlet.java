package com.gradeflow.web;

import com.gradeflow.model.Student;
import com.gradeflow.model.StudentStat;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;

@WebServlet(name = "StudentListServlet", urlPatterns = "/students")
public class StudentListServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!requireTeacher(request, response)) {
            return;
        }
        String query = param(request, "q");
        List<Student> students = store.getStudents(query);
        Map<Integer, StudentStat> statByStudent = store.getStudentStats().stream()
                .collect(Collectors.toMap(stat -> stat.getStudent().getId(), Function.identity()));

        request.setAttribute("students", students);
        request.setAttribute("statByStudent", statByStudent);
        request.setAttribute("query", query);
        request.setAttribute("totalStudents", store.getStudents().size());
        render(request, response, "students");
    }
}
