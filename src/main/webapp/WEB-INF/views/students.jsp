<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.Student" %>
<%@ page import="com.gradeflow.model.StudentStat" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.util.Web" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    String pageTitle = "学生管理";
    String pageSubtitle = "维护班级名册，查看每位学生的成绩表现与账号状态。";
    String pageKicker = "ROSTER · 班级名册";
    String activeNav = "students";

    @SuppressWarnings("unchecked")
    List<Student> students = (List<Student>) request.getAttribute("students");
    @SuppressWarnings("unchecked")
    Map<Integer, StudentStat> statByStudent = (Map<Integer, StudentStat>) request.getAttribute("statByStudent");
    String query = (String) request.getAttribute("query");
    if (query == null) {
        query = "";
    }
    int totalStudents = (Integer) request.getAttribute("totalStudents");
    int excellentCount = 0;
    int riskCount = 0;
    for (StudentStat stat : statByStudent.values()) {
        if (stat.getRecordedCount() > 0 && stat.getAverage() >= 85) {
            excellentCount++;
        }
        if (stat.getRecordedCount() > 0 && stat.getAverage() < 60) {
            riskCount++;
        }
    }
%>
<%@ include file="/WEB-INF/views/fragments/head.jspf" %>
<%@ include file="/WEB-INF/views/fragments/sidebar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/topbar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/flash.jspf" %>

<div class="section-bar">
    <div>
        <p class="section-kicker">STUDENT ROSTER</p>
        <h2 class="section-title">班级名册</h2>
        <p class="section-desc">新增或调整学生信息。学生账号自动使用学号，初始密码由系统统一生成。</p>
    </div>
    <a class="btn btn--primary" href="<%= appCtx %>/students/form">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
        新增学生
    </a>
</div>

<div class="mini-stat-row">
    <div class="mini-stat">
        <span class="mini-stat-icon mini-stat-icon--indigo">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16 20v-1.7a3.3 3.3 0 0 0-3.3-3.3H6.3A3.3 3.3 0 0 0 3 18.3V20"/><circle cx="9.5" cy="7" r="3.2"/><path d="M21 20v-1.6a3.3 3.3 0 0 0-2.5-3.2"/></svg>
        </span>
        <div><strong><%= totalStudents %></strong><span>在册学生</span></div>
    </div>
    <div class="mini-stat">
        <span class="mini-stat-icon mini-stat-icon--mint">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4 6.8 19.1l1-5.8-4.3-4.1 5.9-.9z"/></svg>
        </span>
        <div><strong><%= excellentCount %></strong><span>均分优秀</span></div>
    </div>
    <div class="mini-stat">
        <span class="mini-stat-icon mini-stat-icon--coral">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 8v5M12 16.5v.1"/><circle cx="12" cy="12" r="9"/></svg>
        </span>
        <div><strong><%= riskCount %></strong><span>均分需关注</span></div>
    </div>
    <div class="mini-stat mini-stat--wide">
        <span class="mini-stat-icon mini-stat-icon--violet">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5V5a2 2 0 0 1 2-2h13v18H6.5A2.5 2.5 0 0 1 4 18.5z"/><path d="M8 7h7M8 11h5"/></svg>
        </span>
        <div><strong>6 <small>科</small></strong><span>统一纳入统计</span></div>
    </div>
</div>

<section class="panel roster-panel">
    <div class="roster-toolbar">
        <form class="search-form" method="get" action="<%= appCtx %>/students" role="search">
            <span class="search-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.8-3.8"/></svg>
            </span>
            <input type="search" name="q" value="<%= Web.esc(query) %>" placeholder="搜索姓名或学号" aria-label="搜索学生">
            <button class="btn btn--soft btn--sm" type="submit">搜索</button>
            <% if (!query.isEmpty()) { %>
            <a class="search-clear" href="<%= appCtx %>/students">清除</a>
            <% } %>
        </form>
        <span class="result-count">
            <% if (query.isEmpty()) { %>
            共 <%= totalStudents %> 名学生
            <% } else { %>
            找到 <strong><%= students.size() %></strong> 条结果
            <% } %>
        </span>
    </div>

    <% if (students.isEmpty()) { %>
    <div class="empty-state">
        <span class="empty-art">
            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.8-3.8"/></svg>
        </span>
        <h3>没有找到匹配的学生</h3>
        <p>试试换一个名字或学号，也可以直接新增学生。</p>
        <div class="empty-actions">
            <a class="btn btn--ghost" href="<%= appCtx %>/students">查看全部学生</a>
            <a class="btn btn--primary" href="<%= appCtx %>/students/form">新增学生</a>
        </div>
    </div>
    <% } else { %>
    <div class="table-wrap">
        <table class="data-table roster-table">
            <thead>
            <tr>
                <th>学生</th>
                <th>性别</th>
                <th>平均分</th>
                <th>及格率</th>
                <th>状态</th>
                <th class="th-actions">操作</th>
            </tr>
            </thead>
            <tbody>
            <% for (Student student : students) {
                StudentStat stat = statByStudent.get(student.getId());
                boolean hasScores = stat != null && stat.getRecordedCount() > 0;
            %>
            <tr>
                <td>
                    <div class="student-cell">
                        <span class="avatar <%= Web.avatarTone(student.getId()) %>"><%= Web.esc(Web.initials(student.getName())) %></span>
                        <div class="student-cell-copy">
                            <a href="<%= appCtx %>/students/detail?id=<%= student.getId() %>"><%= Web.esc(student.getName()) %></a>
                            <span><%= Web.esc(student.getStudentNo()) %> · 账号已启用</span>
                        </div>
                    </div>
                </td>
                <td><span class="gender-chip"><%= Web.esc(student.getGender()) %></span></td>
                <td>
                    <span class="score-cell"><%= hasScores ? Web.num(stat.getAverage(), 1) : "—" %><small><%= hasScores ? "分" : "" %></small></span>
                </td>
                <td>
                    <div class="rate-cell">
                        <span><%= hasScores ? Web.percent(stat.getPassRate()) : "—" %></span>
                        <span class="bar-track bar-track--xs">
                            <span class="bar-fill bar-fill--mint" style="width: <%= hasScores ? Web.clampPercent(stat.getPassRate()) : "0" %>%"></span>
                        </span>
                    </div>
                </td>
                <td>
                    <% if (stat == null || !hasScores) { %>
                    <span class="badge badge--neutral">待录入</span>
                    <% } else { %>
                    <span class="badge badge--<%= stat.getLevelTone() %>"><%= Web.esc(stat.getLevel()) %></span>
                    <% } %>
                </td>
                <td>
                    <div class="row-actions">
                        <a class="icon-btn icon-btn--soft" href="<%= appCtx %>/students/detail?id=<%= student.getId() %>" title="查看详情" aria-label="查看 <%= Web.esc(student.getName()) %> 的成绩详情">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6z"/><circle cx="12" cy="12" r="2.5"/></svg>
                        </a>
                        <a class="icon-btn icon-btn--soft" href="<%= appCtx %>/students/form?id=<%= student.getId() %>" title="编辑学生" aria-label="编辑 <%= Web.esc(student.getName()) %>">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z"/></svg>
                        </a>
                        <form class="inline-form" method="post" action="<%= appCtx %>/students/delete"
                              data-confirm="确定要将 <%= Web.esc(student.getName()) %> 从班级中移除吗？该学生的登录账号会一并删除。">
                            <input type="hidden" name="id" value="<%= student.getId() %>">
                            <button class="icon-btn icon-btn--danger" type="submit" title="删除学生" aria-label="删除 <%= Web.esc(student.getName()) %>">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M9 7V5a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2M6 7l1 13h10l1-13M10 11v5M14 11v5"/></svg>
                            </button>
                        </form>
                    </div>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>
    <% } %>
</section>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
