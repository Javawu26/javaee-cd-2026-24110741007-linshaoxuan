<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.ClassStats" %>
<%@ page import="com.gradeflow.model.ScoreBand" %>
<%@ page import="com.gradeflow.model.StudentStat" %>
<%@ page import="com.gradeflow.model.SubjectStat" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.util.Web" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    String pageTitle = "班级分析";
    String pageSubtitle = "从平均分、及格率到分数段分布，完整理解这一次的班级表现。";
    String pageKicker = "ANALYTICS · 数据洞察";
    String activeNav = "analysis";

    ClassStats classStats = (ClassStats) request.getAttribute("classStats");
    @SuppressWarnings("unchecked")
    List<SubjectStat> subjectStats = (List<SubjectStat>) request.getAttribute("subjectStats");
    @SuppressWarnings("unchecked")
    List<StudentStat> studentStats = (List<StudentStat>) request.getAttribute("studentStats");
    @SuppressWarnings("unchecked")
    List<ScoreBand> scoreDistribution = (List<ScoreBand>) request.getAttribute("scoreDistribution");

    String riskMessage;
    if (classStats.getAtRiskCount() == 0) {
        riskMessage = "全员平均分均不低于 60 分，班级整体状态稳定。";
    } else {
        riskMessage = "有 " + classStats.getAtRiskCount() + " 名同学的平均分低于 60 分，建议优先安排一次针对性沟通。";
    }
%>
<%@ include file="/WEB-INF/views/fragments/head.jspf" %>
<%@ include file="/WEB-INF/views/fragments/sidebar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/topbar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/flash.jspf" %>

<div class="section-bar">
    <div>
        <p class="section-kicker">CLASS ANALYTICS</p>
        <h2 class="section-title">本次成绩全景</h2>
        <p class="section-desc"><%= Web.esc(ctxTermName) %> · <%= Web.esc(ctxExamName) %>。所有指标按已录入成绩实时计算。</p>
    </div>
    <div class="section-actions">
        <a class="btn btn--soft" href="<%= appCtx %>/export">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12M7 10l5 5 5-5M4 21h16"/></svg>
            导出全班成绩
        </a>
        <a class="btn btn--primary" href="<%= appCtx %>/scores">去录入成绩</a>
    </div>
</div>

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
        <p class="kpi-note">基于 <%= classStats.getRecordedScores() %> 条成绩</p>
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
        <p class="kpi-note"><%= classStats.getPassedScores() %> 人次及格 / 共 <%= classStats.getRecordedScores() %> 人次</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--amber">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4 6.8 19.1l1-5.8-4.3-4.1 5.9-.9z"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--amber"><%= classStats.getExcellentStudentCount() %> 人优秀</span>
        </div>
        <p class="kpi-label">总体优秀率</p>
        <p class="kpi-value"><%= Web.num(classStats.getExcellentRate(), 1) %><span>%</span></p>
        <p class="kpi-note">85 分及以上成绩占比</p>
    </article>
    <article class="kpi-card">
        <div class="kpi-top">
            <span class="kpi-icon kpi-icon--violet">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z"/><path d="M7 6H4v2a3 3 0 0 0 3 3M17 6h3v2a3 3 0 0 1-3 3"/></svg>
            </span>
            <span class="kpi-tag kpi-tag--violet">最高均分</span>
        </div>
        <p class="kpi-label">表现突出学生</p>
        <p class="kpi-value"><%= Web.num(classStats.getHighestStudentAverage(), 1) %><span>分</span></p>
        <p class="kpi-note"><%= Web.esc(classStats.getTopStudentName()) %> 同学位列第一</p>
    </article>
</div>

<div class="insight-banner">
    <span class="insight-banner-icon">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 18h6M10 21h4M8.5 14.5a6 6 0 1 1 7 0c-.9.7-1.5 1.6-1.5 2.5h-4c0-.9-.6-1.8-1.5-2.5z"/></svg>
    </span>
    <div>
        <strong>本次观察</strong>
        <p><%= Web.esc(riskMessage) %> 班级平均分为 <%= Web.num(classStats.getAverage(), 1) %> 分，优秀学生 <%= classStats.getExcellentStudentCount() %> 人。</p>
    </div>
    <a class="btn btn--ghost btn--sm" href="<%= appCtx %>/students">查看学生名册</a>
</div>

<div class="analysis-grid">
    <section class="panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">SUBJECT ANALYSIS</p>
                <h2 class="panel-title">学科横向对比</h2>
                <p class="panel-subtitle">从均分、及格率到最高最低分，找到优势与短板。</p>
            </div>
        </header>
        <div class="table-wrap">
            <table class="data-table subject-analysis-table">
                <thead>
                <tr>
                    <th>科目</th>
                    <th>平均分</th>
                    <th>及格率</th>
                    <th>优秀率</th>
                    <th>最高 / 最低</th>
                </tr>
                </thead>
                <tbody>
                <% for (SubjectStat stat : subjectStats) { %>
                <tr>
                    <td>
                        <div class="subject-name-cell">
                            <span class="subject-mark subject-mark--<%= stat.getSubject().getTone() %>" aria-hidden="true"></span>
                            <strong><%= Web.esc(stat.getSubject().getName()) %></strong>
                        </div>
                    </td>
                    <td>
                        <div class="metric-cell">
                            <strong><%= Web.num(stat.getAverage(), 1) %></strong>
                            <span class="bar-track bar-track--metric">
                                <span class="bar-fill bar-fill--<%= stat.getSubject().getTone() %>" style="width: <%= Web.barWidth(stat.getAverage(), 100) %>%"></span>
                            </span>
                        </div>
                    </td>
                    <td>
                        <span class="badge badge--<%= stat.getPassRate() >= 80 ? "success" : stat.getPassRate() >= 60 ? "warning" : "danger" %>"><%= Web.percent(stat.getPassRate()) %></span>
                    </td>
                    <td class="muted-cell"><%= Web.percent(stat.getExcellentRate()) %></td>
                    <td>
                        <span class="range-cell"><strong><%= Web.num(stat.getHighest(), 0) %></strong><span>/</span><%= Web.num(stat.getLowest(), 0) %></span>
                    </td>
                </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>

    <section class="panel distribution-panel">
        <header class="panel-head panel-head--compact">
            <div>
                <p class="section-kicker">SCORE DISTRIBUTION</p>
                <h2 class="panel-title">分数段分布</h2>
                <p class="panel-subtitle">按全部成绩人次统计。</p>
            </div>
        </header>
        <div class="distribution-overview">
            <div class="donut donut--mint" style="--pct: <%= Web.clampPercent(classStats.getPassRate()) %>;">
                <div class="donut-inner">
                    <strong><%= Web.num(classStats.getPassRate(), 1) %>%</strong>
                    <span>总体及格率</span>
                </div>
            </div>
            <div class="distribution-copy">
                <p>共有 <strong><%= classStats.getRecordedScores() %></strong> 条成绩进入统计，其中 <strong><%= classStats.getPassedScores() %></strong> 条达到 60 分。</p>
                <span class="badge badge--success">及格线 60</span>
            </div>
        </div>
        <div class="distribution-list">
            <% for (ScoreBand band : scoreDistribution) { %>
            <div class="distribution-row">
                <div class="distribution-label">
                    <span class="tone-dot tone-dot--<%= band.getTone() %>"></span>
                    <span><%= Web.esc(band.getLabel()) %></span>
                    <strong><%= band.getCount() %><small> 人次</small></strong>
                </div>
                <div class="distribution-track">
                    <span class="distribution-fill distribution-fill--<%= band.getTone() %>" style="width: <%= Web.num(band.getPercent(), 1) %>%"></span>
                </div>
                <span class="distribution-percent"><%= Web.percent(band.getPercent()) %></span>
            </div>
            <% } %>
        </div>
    </section>
</div>

<section class="panel ranking-panel">
    <header class="panel-head">
        <div>
            <p class="section-kicker">CLASS RANKING</p>
            <h2 class="panel-title">班级完整排名</h2>
            <p class="panel-subtitle">按已录科目平均分从高到低排序，同分时比较总分。</p>
        </div>
        <span class="count-pill"><%= studentStats.size() %> 名学生</span>
    </header>
    <div class="table-wrap">
        <table class="data-table ranking-table">
            <thead>
            <tr>
                <th class="th-rank">排名</th>
                <th>学生</th>
                <th>平均分</th>
                <th>总分</th>
                <th>及格率</th>
                <th>状态</th>
                <th class="th-actions">操作</th>
            </tr>
            </thead>
            <tbody>
            <% for (StudentStat stat : studentStats) {
                boolean hasScores = stat.getRecordedCount() > 0;
            %>
            <tr>
                <td>
                    <span class="rank-number <%= stat.getRank() <= 3 && hasScores ? "rank-number--top rank-number--" + stat.getRank() : "" %>"><%= stat.getRank() %></span>
                </td>
                <td>
                    <div class="student-cell student-cell--compact">
                        <span class="avatar avatar--sm <%= Web.avatarTone(stat.getStudent().getId()) %>"><%= Web.esc(Web.initials(stat.getStudent().getName())) %></span>
                        <div class="student-cell-copy">
                            <a href="<%= appCtx %>/students/detail?id=<%= stat.getStudent().getId() %>"><%= Web.esc(stat.getStudent().getName()) %></a>
                            <span><%= Web.esc(stat.getStudent().getStudentNo()) %></span>
                        </div>
                    </div>
                </td>
                <td><span class="score-cell"><%= hasScores ? Web.num(stat.getAverage(), 1) : "—" %><small><%= hasScores ? "分" : "" %></small></span></td>
                <td class="muted-cell"><%= hasScores ? Web.num(stat.getTotal(), 1) : "—" %></td>
                <td>
                    <span class="rate-inline"><%= hasScores ? Web.percent(stat.getPassRate()) : "—" %></span>
                </td>
                <td>
                    <% if (!hasScores) { %>
                    <span class="badge badge--neutral">待录入</span>
                    <% } else { %>
                    <span class="badge badge--<%= stat.getLevelTone() %>"><%= Web.esc(stat.getLevel()) %></span>
                    <% } %>
                </td>
                <td>
                    <a class="text-link text-link--small" href="<%= appCtx %>/students/detail?id=<%= stat.getStudent().getId() %>">查看档案</a>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</section>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
