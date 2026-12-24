<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.ClassStats" %>
<%@ page import="com.gradeflow.model.Student" %>
<%@ page import="com.gradeflow.model.StudentStat" %>
<%@ page import="com.gradeflow.model.Subject" %>
<%@ page import="com.gradeflow.model.SubjectStat" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.util.Web" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    String pageTitle = "我的成绩";
    String pageSubtitle = "你的个人成绩单、班级参照与下一步学习建议。";
    String pageKicker = "MY REPORT · 成绩单";
    String activeNav = "my-scores";

    Student student = (Student) request.getAttribute("student");
    StudentStat studentStat = (StudentStat) request.getAttribute("studentStat");
    ClassStats classStats = (ClassStats) request.getAttribute("classStats");
    @SuppressWarnings("unchecked")
    List<SubjectStat> subjectStats = (List<SubjectStat>) request.getAttribute("subjectStats");
    Subject bestSubject = (Subject) request.getAttribute("bestSubject");
    Subject focusSubject = (Subject) request.getAttribute("focusSubject");
    double bestScore = (Double) request.getAttribute("bestScore");
    double focusScore = (Double) request.getAttribute("focusScore");
    boolean hasScores = studentStat != null && studentStat.getRecordedCount() > 0;
    double gapToClass = hasScores ? studentStat.getAverage() - classStats.getAverage() : 0;

    String advice;
    if (!hasScores) {
        advice = "老师还没有录入你的成绩，录入后这里会自动生成分析。";
    } else if (focusScore < 60) {
        advice = "先把" + focusSubject.getName() + "稳定到及格线：复盘基础题，优先补上最容易失分的知识点。";
    } else if (focusScore < 85) {
        advice = "把" + focusSubject.getName() + "作为下一阶段突破口：整理错题类型，每周做一次限时回顾。";
    } else {
        advice = "整体表现扎实，可以尝试挑战更高目标，并保持" + bestSubject.getName() + "的优势。";
    }
%>
<%@ include file="/WEB-INF/views/fragments/head.jspf" %>
<%@ include file="/WEB-INF/views/fragments/sidebar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/topbar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/flash.jspf" %>

<section class="report-hero">
    <div class="report-hero-copy">
        <p class="report-kicker">MY REPORT CARD</p>
        <h2><%= Web.esc(student.getName()) %> 的成绩单</h2>
        <p><%= Web.esc(ctxClassName) %> · <%= Web.esc(ctxTermName) %> · <%= Web.esc(ctxExamName) %></p>
        <div class="report-chips">
            <span class="report-chip"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4L19 7"/></svg> 成绩已同步</span>
            <span class="report-chip"><%= hasScores ? studentStat.getRecordedCount() : 0 %> 个科目已录入</span>
            <span class="report-chip">及格线 60</span>
        </div>
    </div>
    <div class="report-score-block">
        <span>综合平均分</span>
        <strong><%= hasScores ? Web.num(studentStat.getAverage(), 1) : "—" %></strong>
        <div class="report-score-meta">
            <span>班级排名 <strong><%= hasScores ? "#" + studentStat.getRank() : "—" %></strong></span>
            <span>共 <%= classStats.getStudentCount() %> 人</span>
        </div>
        <a class="btn btn--light report-export" href="<%= appCtx %>/export">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12M7 10l5 5 5-5M4 21h16"/></svg>
            导出成绩单
        </a>
    </div>
    <span class="report-shape report-shape--one" aria-hidden="true"></span>
    <span class="report-shape report-shape--two" aria-hidden="true"></span>
</section>

<div class="kpi-grid">
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--indigo">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/></svg>
            </span>
            <span class="kpi-tag"><%= hasScores ? studentStat.getLevel() : "待录入" %></span>
        </div>
        <p class="kpi-label">个人平均分</p>
        <p class="kpi-value"><%= hasScores ? Web.num(studentStat.getAverage(), 1) : "—" %><span>分</span></p>
        <p class="kpi-note">班级平均 <%= Web.num(classStats.getAverage(), 1) %> 分</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--mint">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.6 2.6L16.5 9"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--mint">及格线 60</span>
        </div>
        <p class="kpi-label">我的及格率</p>
        <p class="kpi-value"><%= hasScores ? Web.num(studentStat.getPassRate(), 1) : "—" %><span>%</span></p>
        <p class="kpi-note"><%= hasScores ? studentStat.getPassedCount() + " / " + studentStat.getRecordedCount() : "0 / 0" %> 个科目及格</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--amber">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z"/><path d="M7 6H4v2a3 3 0 0 0 3 3M17 6h3v2a3 3 0 0 1-3 3"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--amber">班级排名</span>
        </div>
        <p class="kpi-label">我的班级位置</p>
        <p class="kpi-value">#<%= hasScores ? studentStat.getRank() : "—" %><span>/ <%= classStats.getStudentCount() %></span></p>
        <p class="kpi-note">按已录科目平均分排序</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--violet">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5V5a2 2 0 0 1 2-2h13v18H6.5A2.5 2.5 0 0 1 4 18.5z"/><path d="M8 7h7M8 11h5"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--violet">与班级均分</span>
        </div>
        <p class="kpi-label">分差</p>
        <p class="kpi-value"><%= hasScores ? Web.signed(gapToClass) : "—" %><span>分</span></p>
        <p class="kpi-note"><%= hasScores && gapToClass >= 0 ? "高于班级平均水平" : hasScores ? "低于班级平均水平" : "暂无对比数据" %></p>
    </article>
</div>

<div class="my-score-layout">
    <section class="panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">SUBJECT BREAKDOWN</p>
                <h2 class="panel-title">分科成绩</h2>
                <p class="panel-subtitle">每张卡片都展示你的得分、班级均分与掌握度。</p>
            </div>
        </header>
        <div class="subject-score-grid">
            <% for (SubjectStat stat : subjectStats) {
                Double value = student.getScore(stat.getSubject().getCode());
                double diff = value == null ? 0 : value - stat.getAverage();
                boolean passed = value != null && value >= 60;
                boolean excellent = value != null && value >= 85;
            %>
            <article class="subject-score-card">
                <div class="subject-score-head">
                    <div class="subject-name-cell">
                        <span class="subject-mark subject-mark--<%= stat.getSubject().getTone() %>" aria-hidden="true"></span>
                        <strong><%= Web.esc(stat.getSubject().getName()) %></strong>
                    </div>
                    <% if (value == null) { %>
                    <span class="badge badge--neutral">未录入</span>
                    <% } else if (excellent) { %>
                    <span class="badge badge--success">优秀</span>
                    <% } else if (passed) { %>
                    <span class="badge badge--primary">及格</span>
                    <% } else { %>
                    <span class="badge badge--danger">待提升</span>
                    <% } %>
                </div>
                <div class="subject-score-main">
                    <strong><%= Web.score(value) %></strong>
                    <span><%= value == null ? "" : "/ 100" %></span>
                </div>
                <div class="subject-score-compare">
                    <span>班级均分 <strong><%= Web.num(stat.getAverage(), 1) %></strong></span>
                    <% if (value != null) { %>
                    <span class="delta-chip <%= diff >= 0 ? "delta-chip--up" : "delta-chip--down" %>"><%= Web.signed(diff) %></span>
                    <% } else { %>
                    <span class="muted-cell">—</span>
                    <% } %>
                </div>
                <div class="bar-track">
                    <span class="bar-fill bar-fill--<%= stat.getSubject().getTone() %>" style="width: <%= value == null ? "0" : Web.barWidth(value, 100) %>%"></span>
                </div>
            </article>
            <% } %>
        </div>
    </section>

    <aside class="my-score-aside">
        <section class="panel insight-panel">
            <header class="panel-head panel-head--compact">
                <div>
                    <p class="section-kicker">PERSONAL INSIGHT</p>
                    <h2 class="panel-title">学习建议</h2>
                </div>
                <span class="panel-icon panel-icon--amber">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z"/></svg>
                </span>
            </header>
            <div class="insight-list">
                <div class="insight-item">
                    <span class="insight-label">优势科目</span>
                    <strong><%= bestSubject == null ? "待录入" : Web.esc(bestSubject.getName()) %></strong>
                    <span class="insight-value"><%= bestSubject == null ? "—" : Web.score(bestScore) + " 分" %></span>
                </div>
                <div class="insight-item">
                    <span class="insight-label">优先提升</span>
                    <strong><%= focusSubject == null ? "待录入" : Web.esc(focusSubject.getName()) %></strong>
                    <span class="insight-value"><%= focusSubject == null ? "—" : Web.score(focusScore) + " 分" %></span>
                </div>
            </div>
            <div class="advice-box">
                <span class="advice-icon">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 18h6M10 21h4M8.5 14.5a6 6 0 1 1 7 0c-.9.7-1.5 1.6-1.5 2.5h-4c0-.9-.6-1.8-1.5-2.5z"/></svg>
                </span>
                <p><%= Web.esc(advice) %></p>
            </div>
        </section>

        <section class="panel class-compare-card">
            <header class="panel-head panel-head--compact">
                <div>
                    <p class="section-kicker">CLASS REFERENCE</p>
                    <h2 class="panel-title">班级参照</h2>
                </div>
            </header>
            <div class="compare-list">
                <div class="compare-row">
                    <span>你的平均分</span>
                    <strong><%= hasScores ? Web.num(studentStat.getAverage(), 1) : "—" %></strong>
                </div>
                <div class="compare-row">
                    <span>班级平均分</span>
                    <strong><%= Web.num(classStats.getAverage(), 1) %></strong>
                </div>
                <div class="compare-row">
                    <span>你的及格率</span>
                    <strong><%= hasScores ? Web.percent(studentStat.getPassRate()) : "—" %></strong>
                </div>
                <div class="compare-row">
                    <span>班级及格率</span>
                    <strong><%= Web.percent(classStats.getPassRate()) %></strong>
                </div>
            </div>
            <div class="bar-track bar-track--benchmark">
                <span class="bar-fill bar-fill--mint" style="width: <%= hasScores ? Web.clampPercent(studentStat.getPassRate()) : "0" %>%"></span>
            </div>
        </section>
    </aside>
</div>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
