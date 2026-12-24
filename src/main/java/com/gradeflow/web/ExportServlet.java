package com.gradeflow.web;

import com.gradeflow.model.Student;
import com.gradeflow.model.StudentStat;
import com.gradeflow.model.Subject;
import com.gradeflow.model.User;
import com.gradeflow.util.CsvUtil;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;

@WebServlet(name = "ExportServlet", urlPatterns = "/export")
public class ExportServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        User user = currentUser(request);
        if (user == null) {
            redirect(request, response, "/login");
            return;
        }

        List<StudentStat> rows;
        String fileName;
        if (user.isTeacher()) {
            rows = store.getStudentStats().stream()
                    .filter(stat -> stat.getRecordedCount() > 0)
                    .collect(java.util.stream.Collectors.toList());
            fileName = "gradeflow-class-" + LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE) + ".csv";
        } else {
            Student student = store.getStudentForUser(user);
            StudentStat stat = student == null ? null : store.getStudentStat(student.getId());
            if (stat == null) {
                flash(request, "error", "没有可导出的成绩数据。");
                redirect(request, response, "/my-scores");
                return;
            }
            rows = java.util.Collections.singletonList(stat);
            fileName = "gradeflow-" + student.getStudentNo() + ".csv";
        }

        List<Subject> subjects = store.getSubjects();
        StringBuilder csv = new StringBuilder();
        csv.append("学号,姓名,性别");
        for (Subject subject : subjects) {
            csv.append(',').append(CsvUtil.escape(subject.getName()));
        }
        csv.append(",总分,平均分,及格率,班级排名\n");

        for (StudentStat stat : rows) {
            Student student = stat.getStudent();
            csv.append(CsvUtil.escape(student.getStudentNo())).append(',')
                    .append(CsvUtil.escape(student.getName())).append(',')
                    .append(CsvUtil.escape(student.getGender()));
            for (Subject subject : subjects) {
                csv.append(',').append(CsvUtil.score(student.getScore(subject.getCode())));
            }
            csv.append(',').append(stat.getRecordedCount() == 0 ? "" : CsvUtil.number(stat.getTotal()))
                    .append(',').append(stat.getRecordedCount() == 0 ? "" : CsvUtil.number(stat.getAverage()))
                    .append(',').append(stat.getRecordedCount() == 0 ? "" : CsvUtil.number(stat.getPassRate()) + "%")
                    .append(',').append(stat.getRecordedCount() == 0 ? "" : stat.getRank())
                    .append('\n');
        }

        response.setContentType("text/csv;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");
        PrintWriter writer = response.getWriter();
        writer.write(CsvUtil.UTF8_BOM);
        writer.write(csv.toString());
        writer.flush();

        if (user.isTeacher()) {
            store.recordExport(user.getDisplayName(), String.format(Locale.CHINA,
                    "全班成绩单 · %d 名学生", rows.size()));
        }
    }
}
