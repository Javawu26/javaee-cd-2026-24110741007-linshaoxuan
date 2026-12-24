<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.util.Web" %>
<%
    String appCtx = request.getContextPath();
    String loginError = (String) request.getAttribute("loginError");
    String lastUsername = (String) request.getAttribute("username");
    if (lastUsername == null) {
        lastUsername = "";
    }
    Web.Flash loginFlash = Web.pullFlash(session);
    String schoolName = String.valueOf(application.getAttribute("schoolName"));
    String className = String.valueOf(application.getAttribute("className"));
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#1b2559">
    <meta name="description" content="GradeFlow 班级成绩管理系统登录">
    <title>登录 · GradeFlow</title>
    <link rel="icon" type="image/svg+xml" href="<%= appCtx %>/favicon.svg">
    <link rel="stylesheet" href="<%= appCtx %>/assets/css/app.css">
</head>
<body class="login-body">
<main class="login-shell">
    <section class="login-brand">
        <div class="login-brand-top">
            <a class="brand brand--light" href="<%= appCtx %>/login">
                <span class="brand-mark brand-mark--light">GF</span>
                <span class="brand-copy">
                    <strong>GradeFlow</strong>
                    <small>班级成绩中心</small>
                </span>
            </a>
            <span class="login-badge">教学演示</span>
        </div>

        <div class="login-brand-copy">
            <p class="login-kicker">CLASS PERFORMANCE, CLEARLY.</p>
            <h1>把每一次成绩，<br>变成看得见的成长。</h1>
            <p class="login-lead">为教师和学生打造的轻量班级成绩空间。录入、查询与分析，在一个清晰的工作台里完成。</p>

            <div class="login-feature-list">
                <div class="login-feature">
                    <span class="login-feature-icon">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H18a1 1 0 0 1 1 1v17a1 1 0 0 1-1 1H6.5A2.5 2.5 0 0 1 4 19.5z"/><path d="M8 8h7M8 12h5M8 16h3"/></svg>
                    </span>
                    <span><strong>成绩录入</strong><small>整班表格录入，一次保存</small></span>
                </div>
                <div class="login-feature">
                    <span class="login-feature-icon login-feature-icon--mint">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/></svg>
                    </span>
                    <span><strong>数据洞察</strong><small>平均分、及格率与排名一目了然</small></span>
                </div>
                <div class="login-feature">
                    <span class="login-feature-icon login-feature-icon--amber">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4.5 21a7.5 7.5 0 0 1 15 0"/></svg>
                    </span>
                    <span><strong>双端体验</strong><small>教师管理，学生只查看自己的成绩</small></span>
                </div>
            </div>
        </div>

        <div class="login-brand-foot">
            <span><%= Web.esc(schoolName) %> · <%= Web.esc(className) %></span>
            <span>GradeFlow / 教学演示</span>
        </div>

        <div class="login-orbit login-orbit--one" aria-hidden="true"></div>
        <div class="login-orbit login-orbit--two" aria-hidden="true"></div>
        <div class="login-floating-card" aria-hidden="true">
            <span class="login-floating-label">CLASS AVERAGE</span>
            <strong>班级平均分</strong>
            <span class="login-floating-value">看得见的进步</span>
        </div>
    </section>

    <section class="login-panel">
        <div class="login-card">
            <a class="brand login-mobile-brand" href="<%= appCtx %>/login">
                <span class="brand-mark">GF</span>
                <span class="brand-copy">
                    <strong>GradeFlow</strong>
                    <small>班级成绩中心</small>
                </span>
            </a>

            <p class="login-eyebrow">WELCOME BACK</p>
            <h2>登录班级空间</h2>
            <p class="login-subtitle">使用教师账号或学生学号继续。</p>

            <% if (loginFlash != null) { %>
            <div class="login-alert login-alert--info" role="status">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8v.1"/></svg>
                <span><%= Web.esc(loginFlash.message()) %></span>
            </div>
            <% } %>
            <% if (loginError != null) { %>
            <div class="login-alert login-alert--error" role="alert">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 8v5M12 16.5v.1"/><circle cx="12" cy="12" r="9"/></svg>
                <span><%= Web.esc(loginError) %></span>
            </div>
            <% } %>

            <form class="login-form" method="post" action="<%= appCtx %>/login" novalidate>
                <div class="field">
                    <label class="field-label" for="login-username">账号</label>
                    <div class="input-shell">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4.5 21a7.5 7.5 0 0 1 15 0"/></svg>
                        </span>
                        <input id="login-username" name="username" type="text" value="<%= Web.esc(lastUsername) %>"
                               placeholder="教师账号 / 学生学号" autocomplete="username" maxlength="20" required autofocus>
                    </div>
                </div>
                <div class="field">
                    <label class="field-label" for="login-password">密码</label>
                    <div class="input-shell input-shell--password">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/></svg>
                        </span>
                        <input id="login-password" name="password" type="password"
                               placeholder="请输入登录密码" autocomplete="current-password" required>
                        <button class="input-action" type="button" data-password-toggle aria-label="显示密码">
                            <svg class="icon-eye" viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6z"/><circle cx="12" cy="12" r="2.5"/></svg>
                        </button>
                    </div>
                </div>

                <div class="login-form-meta">
                    <span class="login-secure"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l7 3v5c0 4.5-3 7.6-7 9-4-1.4-7-4.5-7-9V6z"/><path d="M9.5 12l1.8 1.8L15 10"/></svg> 密码已加密存储</span>
                    <span class="login-class"><%= Web.esc(className) %></span>
                </div>

                <button class="btn btn--primary btn--full btn--login" type="submit">
                    进入 GradeFlow
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
                </button>
            </form>

            <div class="demo-panel">
                <div class="demo-head">
                    <span>演示账号</span>
                    <small>点击即可填入</small>
                </div>
                <div class="demo-actions">
                    <button class="demo-account" type="button" data-demo-username="teacher" data-demo-password="123456">
                        <span class="demo-avatar demo-avatar--teacher">师</span>
                        <span class="demo-copy"><strong>教师演示</strong><small>teacher / 123456</small></span>
                    </button>
                    <button class="demo-account" type="button" data-demo-username="20260101" data-demo-password="123456">
                        <span class="demo-avatar demo-avatar--student">生</span>
                        <span class="demo-copy"><strong>学生演示</strong><small>20260101 / 123456</small></span>
                    </button>
                </div>
            </div>

        </div>
        <p class="login-copyright">© 2026 GradeFlow · 仅供教学演示使用</p>
    </section>
</main>
<script src="<%= appCtx %>/assets/js/app.js"></script>
</body>
</html>
