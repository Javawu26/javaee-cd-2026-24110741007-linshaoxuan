<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.ClassStats" %>
<%@ page import="com.gradeflow.model.Student" %>
<%@ page import="com.gradeflow.model.Subject" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.util.Web" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    String pageTitle = "成绩录入";
    String pageSubtitle = "一张表完成全班录入，修改后一次保存，平均分与及格率自动重算。";
    String pageKicker = "GRADES · 成绩工作台";
    String activeNav = "scores";

    @SuppressWarnings("unchecked")
    List<Student> students = (List<Student>) request.getAttribute("students");
    @SuppressWarnings("unchecked")
    List<Subject> subjects = (List<Subject>) request.getAttribute("subjects");
    ClassStats classStats = (ClassStats) request.getAttribute("classStats");
    @SuppressWarnings("unchecked")
    Map<String, String> rawScores = (Map<String, String>) request.getAttribute("rawScores");
    @SuppressWarnings("unchecked")
    Map<String, String> invalidFields = (Map<String, String>) request.getAttribute("invalidFields");
    @SuppressWarnings("unchecked")
    List<String> scoreErrors = (List<String>) request.getAttribute("scoreErrors");

    int recordedCount = 0;
    for (Student student : students) {
        recordedCount += student.getRecordedCount();
    }
    int capacity = students.size() * subjects.size();
%>
<%@ include file="/WEB-INF/views/fragments/head.jspf" %>
<%@ include file="/WEB-INF/views/fragments/sidebar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/topbar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/flash.jspf" %>

<div class="section-bar">
    <div>
        <p class="section-kicker">GRADE ENTRY</p>
        <h2 class="section-title">全班成绩表</h2>
        <p class="section-desc">直接修改任意分数；留空表示清除该科成绩。修改不会立即生效，点击底部保存后统一提交。</p>
    </div>
    <div class="section-actions">
        <a class="btn btn--ghost" href="<%= appCtx %>/analysis">查看统计分析</a>
        <a class="btn btn--soft" href="<%= appCtx %>/export">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12M7 10l5 5 5-5M4 21h16"/></svg>
            导出成绩
        </a>
    </div>
</div>

<div class="mini-stat-row">
    <div class="mini-stat">
        <span class="mini-stat-icon mini-stat-icon--indigo">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16 20v-1.7a3.3 3.3 0 0 0-3.3-3.3H6.3A3.3 3.3 0 0 0 3 18.3V20"/><circle cx="9.5" cy="7" r="3.2"/></svg>
        </span>
        <div><strong><%= students.size() %></strong><span>名学生</span></div>
    </div>
    <div class="mini-stat">
        <span class="mini-stat-icon mini-stat-icon--violet">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5V5a2 2 0 0 1 2-2h13v18H6.5A2.5 2.5 0 0 1 4 18.5z"/><path d="M8 7h7M8 11h5"/></svg>
        </span>
        <div><strong><%= subjects.size() %></strong><span>个科目</span></div>
    </div>
    <div class="mini-stat">
        <span class="mini-stat-icon mini-stat-icon--mint">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4L19 7"/></svg>
        </span>
        <div><strong><%= recordedCount %><small> / <%= capacity %></small></strong><span>已录成绩</span></div>
    </div>
    <div class="mini-stat mini-stat--wide">
        <span class="mini-stat-icon mini-stat-icon--amber">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/></svg>
        </span>
        <div><strong><%= Web.num(classStats.getAverage(), 1) %><small> 分</small></strong><span>班级当前均分</span></div>
    </div>
</div>

<% if (scoreErrors != null && !scoreErrors.isEmpty()) { %>
<div class="inline-alert inline-alert--error" role="alert">
    <span class="inline-alert-icon">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 8v5M12 16.5v.1"/><circle cx="12" cy="12" r="9"/></svg>
    </span>
    <div>
        <strong>本次成绩没有保存，请修正以下问题</strong>
        <ul>
            <% for (String error : scoreErrors) { %>
            <li><%= Web.esc(error) %></li>
            <% } %>
        </ul>
    </div>
</div>
<% } %>

<form method="post" action="<%= appCtx %>/scores" data-score-form>
    <section class="panel entry-panel">
        <div class="entry-toolbar">
            <div class="entry-toolbar-copy">
                <span class="entry-badge"><span class="live-dot"></span> 可编辑</span>
                <span><%= Web.esc(ctxTermName) %> · <%= Web.esc(ctxExamName) %></span>
            </div>
            <div class="entry-legend">
                <span><span class="legend-dot legend-dot--mint"></span> ≥ 60 及格</span>
                <span><span class="legend-dot legend-dot--amber"></span> ≥ 85 优秀</span>
            </div>
        </div>

        <div class="table-wrap table-wrap--score">
            <table class="data-table score-table" data-score-sheet>
                <thead>
                <tr>
                    <th class="sticky-col">学生</th>
                    <% for (Subject subject : subjects) { %>
                    <th>
                        <span class="th-subject">
                            <span class="subject-mark subject-mark--<%= subject.getTone() %>" aria-hidden="true"></span>
                            <%= Web.esc(subject.getName()) %>
                        </span>
                    </th>
                    <% } %>
                    <th class="score-summary-col">总分</th>
                    <th class="score-summary-col">均分</th>
                    <th class="score-summary-col">及格</th>
                </tr>
                </thead>
                <tbody>
                <% for (Student student : students) { %>
                <tr data-student-row>
                    <td class="sticky-col">
                        <div class="student-cell student-cell--compact">
                            <span class="avatar avatar--sm <%= Web.avatarTone(student.getId()) %>"><%= Web.esc(Web.initials(student.getName())) %></span>
                            <div class="student-cell-copy">
                                <strong><%= Web.esc(student.getName()) %></strong>
                                <span><%= Web.esc(student.getStudentNo()) %></span>
                            </div>
                        </div>
                    </td>
                    <% for (Subject subject : subjects) {
                        String fieldKey = student.getId() + ":" + subject.getCode();
                        String fieldName = "score_" + student.getId() + "_" + subject.getCode();
                        String fieldValue;
                        if (rawScores != null) {
                            fieldValue = rawScores.get(fieldKey);
                            if (fieldValue == null) fieldValue = "";
                        } else {
                            Double stored = student.getScore(subject.getCode());
                            fieldValue = stored == null ? "" : Web.score(stored);
                        }
                        boolean invalidField = invalidFields != null && invalidFields.containsKey(fieldKey);
                        String invalidTitle = invalidField ? invalidFields.get(fieldKey) : "";
                    %>
                    <td class="score-input-cell">
                        <input class="score-input<%= invalidField ? " is-invalid" : "" %>"
                               type="number" name="<%= fieldName %>" value="<%= Web.esc(fieldValue) %>"
                               min="0" max="<%= subject.getFullScore() %>" step="0.5"
                               inputmode="decimal" placeholder="—"
                               aria-label="<%= Web.esc(student.getName()) %>的<%= Web.esc(subject.getName()) %>成绩"
                               <%= invalidField ? "title=\"" + Web.esc(invalidTitle) + "\"" : "" %>
                               data-score-input>
                    </td>
                    <% } %>
                    <td class="score-summary-cell" data-row-total><%= student.getRecordedCount() == 0 ? "—" : Web.num(student.getTotal(), 1) %></td>
                    <td class="score-summary-cell" data-row-avg><%= student.getRecordedCount() == 0 ? "—" : Web.num(student.getAverage(), 1) %></td>
                    <td class="score-summary-cell" data-row-pass><%= student.getRecordedCount() == 0 ? "—" : student.getPassedCount() + "/" + student.getRecordedCount() %></td>
                </tr>
                <% } %>
                </tbody>
            </table>
        </div>

        <div class="entry-footer">
            <div class="entry-footer-note">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8v.1"/></svg>
                <span>保存后将以此表为准更新全部成绩；清空输入框会删除对应成绩。</span>
            </div>
            <div class="entry-footer-actions">
                <button class="btn btn--ghost" type="reset">撤销本次修改</button>
                <button class="btn btn--primary" type="submit">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4L19 7"/></svg>
                    保存全部成绩
                </button>
            </div>
        </div>
    </section>
</form>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
