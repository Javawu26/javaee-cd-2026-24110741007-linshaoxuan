<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.ClassStats" %>
<%@ page import="com.gradeflow.model.Student" %>
<%@ page import="com.gradeflow.model.StudentStat" %>
<%@ page import="com.gradeflow.model.SubjectStat" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.store.GradeStore" %>
<%@ page import="com.gradeflow.util.Web" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    String pageTitle = "学生成绩详情";
    String pageSubtitle = "查看单名学生的完整成绩、学科对比与账号信息。";
    String pageKicker = "ROSTER · 学生档案";
    String activeNav = "students";

    Student student = (Student) request.getAttribute("student");
    StudentStat studentStat = (StudentStat) request.getAttribute("studentStat");
    User studentAccount = (User) request.getAttribute("studentAccount");
    @SuppressWarnings("unchecked")
    List<SubjectStat> subjectStats = (List<SubjectStat>) request.getAttribute("subjectStats");
    ClassStats classStats = (ClassStats) request.getAttribute("classStats");
    boolean hasScores = studentStat != null && studentStat.getRecordedCount() > 0;
%>
<%@ include file="/WEB-INF/views/fragments/head.jspf" %>
<%@ include file="/WEB-INF/views/fragments/sidebar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/topbar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/flash.jspf" %>

<div class="section-bar section-bar--compact">
    <div>
        <a class="back-link" href="<%= appCtx %>/students">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M19 12H5M11 6l-6 6 6 6"/></svg>
            返回学生名册
        </a>
        <p class="section-kicker">STUDENT PROFILE</p>
        <h2 class="section-title"><%= Web.esc(student.getName()) %> 的成绩档案</h2>
    </div>
    <div class="section-actions">
        <a class="btn btn--ghost" href="<%= appCtx %>/students/form?id=<%= student.getId() %>">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z"/></svg>
            编辑信息
        </a>
        <form class="inline-form" method="post" action="<%= appCtx %>/students/reset-password"
              data-confirm="确定重置 <%= Web.esc(student.getName()) %> 的登录密码为默认密码 <%= GradeStore.DEFAULT_PASSWORD %> 吗？">
            <input type="hidden" name="id" value="<%= student.getId() %>">
            <button class="btn btn--soft" type="submit">
                <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/><path d="M12 14v3"/></svg>
                重置密码
            </button>
        </form>
    </div>
</div>

<section class="student-hero">
    <div class="student-hero-identity">
        <span class="avatar avatar--xl <%= Web.avatarTone(student.getId()) %>"><%= Web.esc(Web.initials(student.getName())) %></span>
        <div>
            <div class="student-hero-topline">
                <h3><%= Web.esc(student.getName()) %></h3>
                <% if (hasScores) { %>
                <span class="badge badge--<%= studentStat.getLevelTone() %>"><%= Web.esc(studentStat.getLevel()) %></span>
                <% } else { %>
                <span class="badge badge--neutral">待录入</span>
                <% } %>
            </div>
            <p><%= Web.esc(student.getStudentNo()) %> · <%= Web.esc(student.getGender()) %>生 · <%= Web.esc(ctxClassName) %></p>
            <div class="student-hero-meta">
                <span><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/></svg> 账号正常</span>
                <span><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5V5a2 2 0 0 1 2-2h13v18H6.5A2.5 2.5 0 0 1 4 18.5z"/></svg> <%= Web.esc(ctxTermName) %></span>
            </div>
        </div>
    </div>
    <div class="student-hero-stats">
        <div class="student-hero-stat">
            <span>平均分</span>
            <strong><%= hasScores ? Web.num(studentStat.getAverage(), 1) : "—" %></strong>
        </div>
        <div class="student-hero-stat">
            <span>班级排名</span>
            <strong><%= hasScores ? "#" + studentStat.getRank() : "—" %></strong>
        </div>
        <div class="student-hero-stat">
            <span>及格率</span>
            <strong><%= hasScores ? Web.percent(studentStat.getPassRate()) : "—" %></strong>
        </div>
    </div>
</section>

<div class="detail-layout">
    <section class="panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">SCORE DETAIL</p>
                <h2 class="panel-title">成绩明细</h2>
                <p class="panel-subtitle">与班级单科均分对比，差值 = 学生分数 − 班级平均分。</p>
            </div>
            <a class="text-link" href="<%= appCtx %>/scores">去录入成绩
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </a>
        </header>
        <div class="table-wrap">
            <table class="data-table score-detail-table">
                <thead>
                <tr>
                    <th>科目</th>
                    <th>学生得分</th>
                    <th>班级均分</th>
                    <th>差值</th>
                    <th>结果</th>
                    <th>掌握度</th>
                </tr>
                </thead>
                <tbody>
                <% for (SubjectStat subjectStat : subjectStats) {
                    Double score = student.getScore(subjectStat.getSubject().getCode());
                    double diff = score == null ? 0 : score - subjectStat.getAverage();
                    boolean passed = score != null && score >= GradeStore.PASS_SCORE;
                    boolean excellent = score != null && score >= GradeStore.EXCELLENT_SCORE;
                %>
                <tr>
                    <td>
                        <div class="subject-name-cell">
                            <span class="subject-mark subject-mark--<%= subjectStat.getSubject().getTone() %>" aria-hidden="true"></span>
                            <strong><%= Web.esc(subjectStat.getSubject().getName()) %></strong>
                        </div>
                    </td>
                    <td><span class="score-cell score-cell--strong"><%= Web.score(score) %><small><%= score == null ? "" : "分" %></small></span></td>
                    <td class="muted-cell"><%= Web.num(subjectStat.getAverage(), 1) %></td>
                    <td>
                        <% if (score == null) { %>
                        <span class="muted-cell">—</span>
                        <% } else { %>
                        <span class="delta-chip <%= diff >= 0 ? "delta-chip--up" : "delta-chip--down" %>"><%= Web.signed(diff) %></span>
                        <% } %>
                    </td>
                    <td>
                        <% if (score == null) { %>
                        <span class="badge badge--neutral">未录入</span>
                        <% } else if (excellent) { %>
                        <span class="badge badge--success">优秀</span>
                        <% } else if (passed) { %>
                        <span class="badge badge--primary">及格</span>
                        <% } else { %>
                        <span class="badge badge--danger">待提升</span>
                        <% } %>
                    </td>
                    <td>
                        <div class="bar-track bar-track--table">
                            <span class="bar-fill bar-fill--<%= subjectStat.getSubject().getTone() %>" style="width: <%= score == null ? "0" : Web.barWidth(score, 100) %>%"></span>
                        </div>
                    </td>
                </tr>
                <% } %>
                </tbody>
                <% if (hasScores) { %>
                <tfoot>
                <tr>
                    <td>总分</td>
                    <td><span class="score-cell score-cell--strong"><%= Web.num(studentStat.getTotal(), 1) %></span></td>
                    <td colspan="4" class="muted-cell">按 <%= studentStat.getRecordedCount() %> 个已录科目统计</td>
                </tr>
                </tfoot>
                <% } %>
            </table>
        </div>
    </section>

    <aside class="detail-aside">
        <section class="panel aside-card">
            <div class="aside-card-head">
                <div>
                    <p class="section-kicker">ACCOUNT</p>
                    <h3>学生账号</h3>
                </div>
                <span class="badge badge--success">已启用</span>
            </div>
            <dl class="meta-list">
                <div><dt>登录账号</dt><dd><%= Web.esc(studentAccount == null ? student.getStudentNo() : studentAccount.getUsername()) %></dd></div>
                <div><dt>账号角色</dt><dd>学生</dd></div>
                <div><dt>初始密码</dt><dd><%= GradeStore.DEFAULT_PASSWORD %> <span class="meta-hint">请提醒学生登录后修改</span></dd></div>
                <div><dt>密码状态</dt><dd>PBKDF2 加密保存</dd></div>
            </dl>
            <form class="aside-form" method="post" action="<%= appCtx %>/students/reset-password"
                  data-confirm="确定要重置 <%= Web.esc(student.getName()) %> 的登录密码吗？">
                <input type="hidden" name="id" value="<%= student.getId() %>">
                <button class="btn btn--soft btn--full" type="submit">重置为默认密码</button>
            </form>
        </section>

        <section class="panel aside-card">
            <div class="aside-card-head">
                <div>
                    <p class="section-kicker">LEARNING POSITION</p>
                    <h3>学习位置</h3>
                </div>
            </div>
            <div class="position-card">
                <div class="position-rank">
                    <span>班级排名</span>
                    <strong><%= hasScores ? "#" + studentStat.getRank() : "—" %></strong>
                    <small>共 <%= classStats.getStudentCount() %> 名学生</small>
                </div>
                <div class="position-compare">
                    <span>与班级均分</span>
                    <strong class="<%= hasScores && studentStat.getAverage() >= classStats.getAverage() ? "delta-positive" : "delta-negative" %>">
                        <%= hasScores ? Web.signed(studentStat.getAverage() - classStats.getAverage()) : "—" %>
                    </strong>
                </div>
            </div>
        </section>
    </aside>
</div>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
