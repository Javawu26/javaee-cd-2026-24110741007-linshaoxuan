package com.gradeflow.web;

import com.gradeflow.model.Student;
import com.gradeflow.model.StudentStat;
import com.gradeflow.model.Subject;
import com.gradeflow.model.SubjectStat;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "MyScoresServlet", urlPatterns = "/my-scores")
public class MyScoresServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!requireStudent(request, response)) {
            return;
        }
        Student student = store.getStudentForUser(currentUser(request));
        if (student == null) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            redirect(request, response, "/login");
            return;
        }

        StudentStat stat = store.getStudentStat(student.getId());
        List<SubjectStat> subjectStats = store.getSubjectStats();
        Subject bestSubject = null;
        Subject focusSubject = null;
        double best = -1;
        double focus = 101;
        for (SubjectStat subjectStat : subjectStats) {
            Double score = student.getScore(subjectStat.getSubject().getCode());
            if (score == null) {
                continue;
            }
            if (score > best) {
                best = score;
                bestSubject = subjectStat.getSubject();
            }
            if (score < focus) {
                focus = score;
                focusSubject = subjectStat.getSubject();
            }
        }

        request.setAttribute("student", student);
        request.setAttribute("studentStat", stat);
        request.setAttribute("classStats", store.getClassStats());
        request.setAttribute("subjectStats", subjectStats);
        request.setAttribute("bestSubject", bestSubject);
        request.setAttribute("bestScore", best);
        request.setAttribute("focusSubject", focusSubject);
        request.setAttribute("focusScore", focus);
        render(request, response, "my-scores");
    }
}
