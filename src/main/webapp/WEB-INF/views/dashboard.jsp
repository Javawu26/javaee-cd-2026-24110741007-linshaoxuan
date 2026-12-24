<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.Activity" %>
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
    boolean teacher = currentUser.isTeacher();
    String pageTitle = teacher ? "教师工作台" : "我的学习概览";
    String pageSubtitle = teacher
            ? "把班级数据放在一处，快速看见趋势与需要关注的学生。"
            : "查看本次成绩表现、班级位置与下一步学习建议。";
    String pageKicker = teacher ? "OVERVIEW · 班级概览" : "MY SPACE · 个人空间";
    String activeNav = "dashboard";

    ClassStats classStats = (ClassStats) request.getAttribute("classStats");
    @SuppressWarnings("unchecked")
    List<SubjectStat> subjectStats = (List<SubjectStat>) request.getAttribute("subjectStats");

    String passBadgeLabel = "优秀";
    String passBadgeTone = "success";
    if (classStats.getPassRate() < 90) {
        passBadgeLabel = "良好";
        passBadgeTone = "primary";
    }
    if (classStats.getPassRate() < 75) {
        passBadgeLabel = "需关注";
        passBadgeTone = "warning";
    }
    if (classStats.getPassRate() < 60) {
        passBadgeLabel = "待提升";
        passBadgeTone = "danger";
    }
%>
<%@ include file="/WEB-INF/views/fragments/head.jspf" %>
<%@ include file="/WEB-INF/views/fragments/sidebar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/topbar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/flash.jspf" %>

<% if (teacher) {
    @SuppressWarnings("unchecked")
    List<StudentStat> topStudents = (List<StudentStat>) request.getAttribute("topStudents");
    @SuppressWarnings("unchecked")
    List<StudentStat> attentionStudents = (List<StudentStat>) request.getAttribute("attentionStudents");
    @SuppressWarnings("unchecked")
    List<Activity> activities = (List<Activity>) request.getAttribute("activities");
%>
<section class="hero hero--teacher">
    <div class="hero-copy">
        <p class="hero-kicker"><%= Web.esc(ctxTermName) %> · <%= Web.esc(ctxExamName) %></p>
        <h2><%= Web.greeting() %>，<%= Web.esc(currentUser.getDisplayName()) %>。</h2>
        <p class="hero-text">班级的每一份成绩都已汇总在这里。先看整体，再看需要多看一眼的同学。</p>
        <div class="hero-actions">
            <a class="btn btn--light" href="<%= appCtx %>/scores">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z"/></svg>
                录入本次成绩
            </a>
            <a class="btn btn--ghost-light" href="<%= appCtx %>/analysis">查看班级分析</a>
        </div>
    </div>
    <div class="hero-side">
        <div class="hero-spotlight">
            <div class="hero-spotlight-head">
                <span>CLASS SNAPSHOT</span>
                <span class="hero-live"><span class="live-dot"></span> 实时</span>
            </div>
            <div class="hero-spotlight-main">
                <strong><%= Web.num(classStats.getAverage(), 1) %></strong>
                <span>班级平均分</span>
            </div>
            <div class="hero-spotlight-row">
                <span>总体及格率</span>
                <strong><%= Web.percent(classStats.getPassRate()) %></strong>
            </div>
            <div class="hero-spotlight-row">
                <span>优秀率 · 85 分以上</span>
                <strong><%= Web.percent(classStats.getExcellentRate()) %></strong>
            </div>
        </div>
        <div class="hero-float-card">
            <span>最高学生均分</span>
            <strong><%= Web.num(classStats.getHighestStudentAverage(), 1) %></strong>
            <small><%= Web.esc(classStats.getTopStudentName()) %> 同学</small>
        </div>
        <span class="hero-shape hero-shape--one" aria-hidden="true"></span>
        <span class="hero-shape hero-shape--two" aria-hidden="true"></span>
    </div>
</section>

<div class="kpi-grid">
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--indigo">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/></svg>
            </span>
            <span class="kpi-tag">全科</span>
        </div>
        <p class="kpi-label">班级平均分</p>
        <p class="kpi-value"><%= Web.num(classStats.getAverage(), 1) %><span>分</span></p>
        <p class="kpi-note">共 <%= classStats.getRecordedScores() %> 条成绩记录</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--mint">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.6 2.6L16.5 9"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--mint">及格线 60</span>
        </div>
        <p class="kpi-label">总体及格率</p>
        <p class="kpi-value"><%= Web.num(classStats.getPassRate(), 1) %><span>%</span></p>
        <p class="kpi-note"><%= classStats.getPassedScores() %> / <%= classStats.getRecordedScores() %> 人次达到及格线</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--amber">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4 6.8 19.1l1-5.8-4.3-4.1 5.9-.9z"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--amber"><%= classStats.getExcellentStudentCount() %> 人优秀</span>
        </div>
        <p class="kpi-label">优秀率</p>
        <p class="kpi-value"><%= Web.num(classStats.getExcellentRate(), 1) %><span>%</span></p>
        <p class="kpi-note">85 分及以上人次占比</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--violet">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16 20v-1.7a3.3 3.3 0 0 0-3.3-3.3H6.3A3.3 3.3 0 0 0 3 18.3V20"/><circle cx="9.5" cy="7" r="3.2"/><path d="M21 20v-1.6a3.3 3.3 0 0 0-2.5-3.2"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--violet"><%= classStats.getAtRiskCount() %> 人需关注</span>
        </div>
        <p class="kpi-label">在册学生</p>
        <p class="kpi-value"><%= classStats.getStudentCount() %><span>名</span></p>
        <p class="kpi-note"><%= classStats.getSubjectCount() %> 个科目 · 数据实时更新</p>
    </article>
</div>

<div class="dashboard-grid">
    <section class="panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">SUBJECT SNAPSHOT</p>
                <h2 class="panel-title">学科表现</h2>
                <p class="panel-subtitle">各科平均分与及格情况，快速找出班级短板。</p>
            </div>
            <a class="text-link" href="<%= appCtx %>/analysis">完整分析
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </a>
        </header>
        <div class="subject-bars">
            <% for (SubjectStat stat : subjectStats) { %>
            <div class="subject-row">
                <span class="subject-mark subject-mark--<%= stat.getSubject().getTone() %>" aria-hidden="true"></span>
                <div class="subject-main">
                    <div class="subject-line">
                        <strong><%= Web.esc(stat.getSubject().getName()) %></strong>
                        <span>及格率 <%= Web.percent(stat.getPassRate()) %></span>
                    </div>
                    <div class="bar-track">
                        <span class="bar-fill bar-fill--<%= stat.getSubject().getTone() %>" style="width: <%= Web.barWidth(stat.getAverage(), 100) %>%"></span>
                    </div>
                </div>
                <span class="subject-value"><%= Web.num(stat.getAverage(), 1) %><small>分</small></span>
            </div>
            <% } %>
        </div>
    </section>

    <div class="dashboard-stack">
        <section class="panel pass-panel">
            <header class="panel-head panel-head--compact">
                <div>
                    <p class="section-kicker">PASS RATE</p>
                    <h2 class="panel-title">整体及格率</h2>
                </div>
                <span class="badge badge--<%= passBadgeTone %>"><%= passBadgeLabel %></span>
            </header>
            <div class="pass-panel-body">
                <div class="donut donut--mint" style="--pct: <%= Web.clampPercent(classStats.getPassRate()) %>;">
                    <div class="donut-inner">
                        <strong><%= Web.num(classStats.getPassRate(), 1) %>%</strong>
                        <span>及格率</span>
                    </div>
                </div>
                <div class="donut-legend">
                    <div class="donut-legend-row">
                        <span class="legend-dot legend-dot--mint"></span>
                        <span>及格人次</span>
                        <strong><%= classStats.getPassedScores() %></strong>
                    </div>
                    <div class="donut-legend-row">
                        <span class="legend-dot legend-dot--muted"></span>
                        <span>未及格人次</span>
                        <strong><%= classStats.getRecordedScores() - classStats.getPassedScores() %></strong>
                    </div>
                    <div class="donut-legend-row">
                        <span class="legend-dot legend-dot--amber"></span>
                        <span>优秀人次</span>
                        <strong><%= classStats.getExcellentScores() %></strong>
                    </div>
                </div>
            </div>
        </section>

        <section class="panel attention-panel">
            <header class="panel-head panel-head--compact">
                <div>
                    <p class="section-kicker">NEEDS ATTENTION</p>
                    <h2 class="panel-title">需要关注</h2>
                </div>
                <span class="count-pill"><%= classStats.getAtRiskCount() %> 人</span>
            </header>
            <% if (attentionStudents.isEmpty()) { %>
            <div class="compact-empty">
                <span class="empty-check">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4L19 7"/></svg>
                </span>
                <p>当前没有平均分低于 60 分的学生。</p>
            </div>
            <% } else { %>
            <div class="attention-list">
                <% for (StudentStat stat : attentionStudents) { %>
                <a class="attention-item" href="<%= appCtx %>/students/detail?id=<%= stat.getStudent().getId() %>">
                    <span class="avatar <%= Web.avatarTone(stat.getStudent().getId()) %>"><%= Web.esc(Web.initials(stat.getStudent().getName())) %></span>
                    <span class="attention-copy">
                        <strong><%= Web.esc(stat.getStudent().getName()) %></strong>
                        <small>及格率 <%= Web.percent(stat.getPassRate()) %></small>
                    </span>
                    <span class="attention-score"><%= Web.num(stat.getAverage(), 1) %><small>分</small></span>
                </a>
                <% } %>
            </div>
            <% } %>
            <a class="text-link panel-bottom-link" href="<%= appCtx %>/students">查看学生名册
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </a>
        </section>
    </div>
</div>

<div class="dashboard-grid dashboard-grid--balanced">
    <section class="panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">TOP PERFORMERS</p>
                <h2 class="panel-title">本次表现突出</h2>
                <p class="panel-subtitle">按已录科目平均分排序。</p>
            </div>
            <a class="text-link" href="<%= appCtx %>/analysis">完整排名
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </a>
        </header>
        <ol class="rank-list">
            <% for (StudentStat stat : topStudents) { %>
            <li class="rank-item">
                <span class="rank-number <%= stat.getRank() <= 3 ? "rank-number--top rank-number--" + stat.getRank() : "" %>"><%= stat.getRank() %></span>
                <span class="avatar <%= Web.avatarTone(stat.getStudent().getId()) %>"><%= Web.esc(Web.initials(stat.getStudent().getName())) %></span>
                <a class="rank-person" href="<%= appCtx %>/students/detail?id=<%= stat.getStudent().getId() %>">
                    <strong><%= Web.esc(stat.getStudent().getName()) %></strong>
                    <small><%= Web.esc(stat.getStudent().getStudentNo()) %> · 及格率 <%= Web.percent(stat.getPassRate()) %></small>
                </a>
                <span class="rank-score"><%= Web.num(stat.getAverage(), 1) %><small>分</small></span>
            </li>
            <% } %>
        </ol>
    </section>

    <section class="panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">RECENT ACTIVITY</p>
                <h2 class="panel-title">最近动态</h2>
            </div>
            <span class="panel-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 12a9 9 0 1 0 2.6-6.4L3 8"/><path d="M3 3v5h5M12 7v5l3 2"/></svg>
            </span>
        </header>
        <ul class="activity-list">
            <% for (Activity activity : activities) { %>
            <li class="activity-item">
                <span class="activity-dot"></span>
                <div class="activity-copy">
                    <p><%= Web.esc(activity.getAction()) %><span> · <%= Web.esc(activity.getActor()) %></span></p>
                    <small><%= Web.esc(activity.getDetail()) %></small>
                </div>
                <time><%= Web.esc(activity.getTimeText()) %></time>
            </li>
            <% } %>
        </ul>
    </section>
</div>

<% } else {
    Student student = (Student) request.getAttribute("student");
    StudentStat studentStat = (StudentStat) request.getAttribute("studentStat");
    Subject bestSubject = (Subject) request.getAttribute("bestSubject");
    Subject focusSubject = (Subject) request.getAttribute("focusSubject");
    double bestScore = (Double) request.getAttribute("bestScore");
    double focusScore = (Double) request.getAttribute("focusScore");
    double gapToClass = (Double) request.getAttribute("gapToClass");
    boolean aboveClass = gapToClass >= 0;
    String focusName = focusSubject == null ? "下一科目" : focusSubject.getName();
    String insightText;
    if (focusSubject == null) {
        insightText = "目前还没有可分析的科目成绩，等待老师录入后再回来看看。";
    } else if (focusScore < 60) {
        insightText = "优先补齐" + focusName + "的基础，把目标拆小：先稳定到 60 分，再向上提升。";
    } else if (focusScore < 85) {
        insightText = "从" + focusName + "入手最划算：把错题归类，尝试把分数稳定提升到 85 分以上。";
    } else {
        insightText = "各科表现都很扎实。保持节奏，同时把" + focusName + "的高分经验迁移到下一阶段学习。";
    }
%>
<section class="hero hero--student">
    <div class="hero-copy">
        <p class="hero-kicker"><%= Web.esc(ctxTermName) %> · <%= Web.esc(ctxExamName) %></p>
        <h2>你好，<%= Web.esc(student.getName()) %> 同学。</h2>
        <p class="hero-text">
            你在本次 <%= Web.esc(ctxExamName) %> 中位于班级第 <strong><%= studentStat == null ? "—" : studentStat.getRank() %></strong> 名。
            <%= bestSubject == null ? "还未录入成绩。" : "最亮眼的是" + bestSubject.getName() + "，" + Web.score(bestScore) + " 分。" %>
        </p>
        <div class="hero-actions">
            <a class="btn btn--light" href="<%= appCtx %>/my-scores">查看我的成绩单</a>
            <a class="btn btn--ghost-light" href="<%= appCtx %>/export">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12M7 10l5 5 5-5M4 21h16"/></svg>
                导出成绩单
            </a>
        </div>
    </div>
    <div class="hero-side">
        <div class="hero-spotlight hero-spotlight--student">
            <div class="hero-spotlight-head">
                <span>MY AVERAGE</span>
                <span class="hero-live"><span class="live-dot"></span> 已更新</span>
            </div>
            <div class="hero-spotlight-main">
                <strong><%= studentStat == null ? "—" : Web.num(studentStat.getAverage(), 1) %></strong>
                <span>个人平均分</span>
            </div>
            <div class="hero-spotlight-row">
                <span>班级平均分</span>
                <strong><%= Web.num(classStats.getAverage(), 1) %></strong>
            </div>
            <div class="hero-spotlight-row">
                <span>与班级平均的差值</span>
                <strong class="<%= aboveClass ? "delta-positive" : "delta-negative" %>"><%= Web.signed(gapToClass) %></strong>
            </div>
        </div>
        <div class="hero-float-card hero-float-card--student">
            <span>班级位置</span>
            <strong>#<%= studentStat == null ? "—" : studentStat.getRank() %></strong>
            <small>共 <%= classStats.getStudentCount() %> 名同学</small>
        </div>
        <span class="hero-shape hero-shape--one" aria-hidden="true"></span>
        <span class="hero-shape hero-shape--two" aria-hidden="true"></span>
    </div>
</section>

<div class="kpi-grid">
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--indigo">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/></svg>
            </span>
            <span class="kpi-tag">个人</span>
        </div>
        <p class="kpi-label">个人平均分</p>
        <p class="kpi-value"><%= studentStat == null ? "—" : Web.num(studentStat.getAverage(), 1) %><span>分</span></p>
        <p class="kpi-note">共 <%= studentStat == null ? 0 : studentStat.getRecordedCount() %> 个科目已录入</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--mint">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.6 2.6L16.5 9"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--mint">及格线 60</span>
        </div>
        <p class="kpi-label">我的及格率</p>
        <p class="kpi-value"><%= studentStat == null ? "—" : Web.num(studentStat.getPassRate(), 1) %><span>%</span></p>
        <p class="kpi-note"><%= studentStat == null ? 0 : studentStat.getPassedCount() %> / <%= studentStat == null ? 0 : studentStat.getRecordedCount() %> 个科目达到及格线</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--amber">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z"/><path d="M7 6H4v2a3 3 0 0 0 3 3M17 6h3v2a3 3 0 0 1-3 3"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--amber">班级排名</span>
        </div>
        <p class="kpi-label">我的班级位置</p>
        <p class="kpi-value">#<%= studentStat == null ? "—" : studentStat.getRank() %><span>/ <%= classStats.getStudentCount() %></span></p>
        <p class="kpi-note">按已录科目的平均分排序</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--violet">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5V5a2 2 0 0 1 2-2h13v18H6.5A2.5 2.5 0 0 1 4 18.5z"/><path d="M8 7h7M8 11h5"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--violet">科目</span>
        </div>
        <p class="kpi-label">已录科目</p>
        <p class="kpi-value"><%= studentStat == null ? 0 : studentStat.getRecordedCount() %><span>科</span></p>
        <p class="kpi-note">共 <%= classStats.getSubjectCount() %> 个科目纳入统计</p>
    </article>
</div>

<div class="dashboard-grid">
    <section class="panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">MY SUBJECTS</p>
                <h2 class="panel-title">我的学科成绩</h2>
                <p class="panel-subtitle">深色为你的分数，浅色背景展示与班级平均分的距离。</p>
            </div>
            <a class="text-link" href="<%= appCtx %>/my-scores">详细成绩单
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </a>
        </header>
        <div class="subject-bars">
            <% for (SubjectStat stat : subjectStats) {
                Double value = student.getScore(stat.getSubject().getCode());
            %>
            <div class="subject-row">
                <span class="subject-mark subject-mark--<%= stat.getSubject().getTone() %>" aria-hidden="true"></span>
                <div class="subject-main">
                    <div class="subject-line">
                        <strong><%= Web.esc(stat.getSubject().getName()) %></strong>
                        <span>班级均分 <%= Web.num(stat.getAverage(), 1) %></span>
                    </div>
                    <div class="bar-track">
                        <span class="bar-fill bar-fill--<%= stat.getSubject().getTone() %>" style="width: <%= value == null ? "0" : Web.barWidth(value, 100) %>%"></span>
                    </div>
                </div>
                <span class="subject-value"><%= Web.score(value) %><small>分</small></span>
            </div>
            <% } %>
        </div>
    </section>

    <div class="dashboard-stack">
        <section class="panel insight-panel">
            <header class="panel-head panel-head--compact">
                <div>
                    <p class="section-kicker">LEARNING INSIGHT</p>
                    <h2 class="panel-title">学习侧写</h2>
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
                <p><%= Web.esc(insightText) %></p>
            </div>
        </section>

        <section class="panel student-benchmark-card">
            <div class="student-benchmark-head">
                <div>
                    <p class="section-kicker">CLASS BENCHMARK</p>
                    <h2 class="panel-title">班级参照</h2>
                </div>
                <span class="badge badge--primary">及格线 60</span>
            </div>
            <div class="benchmark-main">
                <div>
                    <span class="benchmark-label">你的及格率</span>
                    <strong><%= studentStat == null ? "—" : Web.percent(studentStat.getPassRate()) %></strong>
                </div>
                <div class="benchmark-divider"></div>
                <div>
                    <span class="benchmark-label">班级及格率</span>
                    <strong><%= Web.percent(classStats.getPassRate()) %></strong>
                </div>
            </div>
            <div class="bar-track bar-track--benchmark">
                <span class="bar-fill bar-fill--mint" style="width: <%= studentStat == null ? "0" : Web.clampPercent(studentStat.getPassRate()) %>%"></span>
            </div>
        </section>
    </div>
</div>
<% } %>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
