package com.gradeflow.web;

import com.gradeflow.model.Student;
import com.gradeflow.model.Subject;
import com.gradeflow.util.Web;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "ScoresServlet", urlPatterns = "/scores")
public class ScoresServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!requireTeacher(request, response)) {
            return;
        }
        prepare(request);
        render(request, response, "scores");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!requireTeacher(request, response)) {
            return;
        }

        List<Student> students = store.getStudents();
        List<Subject> subjects = store.getSubjects();
        Map<Integer, Map<String, Double>> updates = new LinkedHashMap<>();
        Map<String, String> rawScores = new LinkedHashMap<>();
        Map<String, String> invalidFields = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        int submittedCount = 0;

        for (Student student : students) {
            LinkedHashMap<String, Double> scores = new LinkedHashMap<>();
            for (Subject subject : subjects) {
                String fieldKey = student.getId() + ":" + subject.getCode();
                String raw = request.getParameter(fieldName(student, subject));
                String value = raw == null ? "" : raw.trim();
                rawScores.put(fieldKey, value);
                if (value.isEmpty()) {
                    continue;
                }

                Double parsed = parseScore(value);
                if (parsed == null) {
                    String message = "请输入 0–100 的数字";
                    invalidFields.put(fieldKey, message);
                    errors.add(student.getName() + " · " + subject.getName() + "：" + message);
                    continue;
                }
                if (parsed < 0 || parsed > subject.getFullScore()) {
                    String message = "分数应在 0–" + subject.getFullScore() + " 之间";
                    invalidFields.put(fieldKey, message);
                    errors.add(student.getName() + " · " + subject.getName() + "：" + message);
                    continue;
                }
                scores.put(subject.getCode(), parsed);
                submittedCount++;
            }
            updates.put(student.getId(), scores);
        }

        if (errors.isEmpty()) {
            try {
                int saved = store.saveAllScores(updates, currentUser(request).getDisplayName());
                flash(request, "success", "成绩已保存：本次共写入 " + saved + " 条成绩记录。");
                redirect(request, response, "/scores");
                return;
            } catch (IllegalArgumentException ex) {
                errors.add(ex.getMessage());
            }
        }

        if (errors.size() > 5) {
            List<String> trimmed = new ArrayList<>(errors.subList(0, 5));
            trimmed.add("其余 " + (errors.size() - 5) + " 处问题请检查红色输入框。");
            errors = trimmed;
        }
        request.setAttribute("scoreErrors", errors);
        request.setAttribute("rawScores", rawScores);
        request.setAttribute("invalidFields", invalidFields);
        request.setAttribute("submittedCount", submittedCount);
        prepare(request);
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        render(request, response, "scores");
    }

    private void prepare(HttpServletRequest request) {
        request.setAttribute("students", store.getStudents());
        request.setAttribute("subjects", store.getSubjects());
        request.setAttribute("classStats", store.getClassStats());
    }

    private static String fieldName(Student student, Subject subject) {
        return "score_" + student.getId() + "_" + subject.getCode();
    }

    private static Double parseScore(String value) {
        try {
            return Double.parseDouble(value.replace(',', '.'));
        } catch (NumberFormatException ex) {
            return null;
        }
    }
}
