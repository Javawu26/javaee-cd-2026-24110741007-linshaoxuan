<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.util.Web" %>
<%
    String appCtx = request.getContextPath();
    Object statusObject = request.getAttribute("javax.servlet.error.status_code");
    int statusCode = statusObject instanceof Integer ? (Integer) statusObject : 500;
    User errorUser = session == null ? null : (User) session.getAttribute("currentUser");
    String homePath = errorUser == null ? "/login" : "/dashboard";
    String errorTitle = statusCode == 404 ? "页面没有找到" : "页面暂时无法打开";
    String errorText = statusCode == 404
            ? "你访问的地址不存在，或者页面已经被移动。可以返回工作台继续查看班级数据。"
            : "系统遇到了一点问题。请稍后刷新重试，或返回工作台继续操作。";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#4c6fff">
    <title><%= errorTitle %> · GradeFlow</title>
    <link rel="icon" type="image/svg+xml" href="<%= appCtx %>/favicon.svg">
    <link rel="stylesheet" href="<%= appCtx %>/assets/css/app.css">
</head>
<body class="error-body">
<main class="error-page">
    <a class="brand error-brand" href="<%= appCtx %><%= homePath %>">
        <span class="brand-mark">GF</span>
        <span class="brand-copy">
            <strong>GradeFlow</strong>
            <small>班级成绩中心</small>
        </span>
    </a>
    <div class="error-card">
        <div class="error-illustration" aria-hidden="true">
            <span class="error-code"><%= statusCode %></span>
            <span class="error-dot error-dot--one"></span>
            <span class="error-dot error-dot--two"></span>
        </div>
        <p class="eyebrow">SOMETHING WENT OFF TRACK</p>
        <h1><%= errorTitle %></h1>
        <p><%= errorText %></p>
        <div class="error-actions">
            <a class="btn btn--primary" href="<%= appCtx %><%= homePath %>">返回工作台</a>
            <a class="btn btn--ghost" href="<%= appCtx %>/login">回到登录页</a>
        </div>
        <p class="error-hint">如果问题持续出现，请联系授课教师。</p>
    </div>
    <p class="login-copyright">GradeFlow · 让每一次进步都有迹可循</p>
</main>
</body>
</html>
