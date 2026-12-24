package com.gradeflow.web;

import com.gradeflow.model.ClassStats;
import com.gradeflow.model.Student;
import com.gradeflow.model.StudentStat;
import com.gradeflow.model.Subject;
import com.gradeflow.model.SubjectStat;
import com.gradeflow.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "DashboardServlet", urlPatterns = "/dashboard")
public class DashboardServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        if (user == null) {
            redirect(request, response, "/login");
            return;
        }

        ClassStats classStats = store.getClassStats();
        List<SubjectStat> subjectStats = store.getSubjectStats();
        request.setAttribute("classStats", classStats);
        request.setAttribute("subjectStats", subjectStats);

        if (user.isTeacher()) {
            List<StudentStat> allStats = store.getStudentStats();
            List<StudentStat> topStudents = allStats.stream()
                    .filter(stat -> stat.getRecordedCount() > 0)
                    .limit(5)
                    .collect(java.util.stream.Collectors.toList());
            List<StudentStat> attentionStudents = allStats.stream()
                    .filter(stat -> stat.getRecordedCount() > 0 && stat.getAverage() < 60)
                    .limit(3)
                    .collect(java.util.stream.Collectors.toList());
            request.setAttribute("topStudents", topStudents);
            request.setAttribute("attentionStudents", attentionStudents);
            request.setAttribute("activities", store.getActivities(6));
            render(request, response, "dashboard");
            return;
        }

        Student student = store.getStudentForUser(user);
        if (student == null) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            redirect(request, response, "/login");
            return;
        }
        StudentStat studentStat = store.getStudentStat(student.getId());
        request.setAttribute("student", student);
        request.setAttribute("studentStat", studentStat);
        request.setAttribute("gapToClass", studentStat == null ? 0 : studentStat.getAverage() - classStats.getAverage());

        Subject bestSubject = null;
        Subject focusSubject = null;
        double best = -1;
        double focus = 101;
        for (SubjectStat stat : subjectStats) {
            Double score = student.getScore(stat.getSubject().getCode());
            if (score == null) {
                continue;
            }
            if (score > best) {
                best = score;
                bestSubject = stat.getSubject();
            }
            if (score < focus) {
                focus = score;
                focusSubject = stat.getSubject();
            }
        }
        request.setAttribute("bestSubject", bestSubject);
        request.setAttribute("bestScore", best);
        request.setAttribute("focusSubject", focusSubject);
        request.setAttribute("focusScore", focus);
        render(request, response, "dashboard");
    }
}
