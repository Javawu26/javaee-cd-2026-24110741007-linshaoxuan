<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.ClassStats" %>
<%@ page import="com.gradeflow.model.Student" %>
<%@ page import="com.gradeflow.model.StudentStat" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.util.Web" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    User profileUser = (User) request.getAttribute("user");
    if (profileUser == null) profileUser = currentUser;
    Student profileStudent = (Student) request.getAttribute("student");
    StudentStat profileStat = (StudentStat) request.getAttribute("studentStat");
    ClassStats classStats = (ClassStats) request.getAttribute("classStats");
    String passwordError = (String) request.getAttribute("passwordError");

    String pageTitle = "个人中心";
    String pageSubtitle = "管理账号信息与登录密码，查看与你相关的班级数据。";
    String pageKicker = "ACCOUNT · 账号设置";
    String activeNav = "profile";
    boolean isTeacher = profileUser.isTeacher();
%>
<%@ include file="/WEB-INF/views/fragments/head.jspf" %>
<%@ include file="/WEB-INF/views/fragments/sidebar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/topbar.jspf" %>
<%@ include file="/WEB-INF/views/fragments/flash.jspf" %>

<div class="profile-layout">
    <div class="profile-main">
        <section class="profile-banner">
            <span class="avatar avatar--xl <%= Web.avatarTone(profileUser.getUsername().hashCode()) %>"><%= Web.esc(Web.initials(profileUser.getDisplayName())) %></span>
            <div class="profile-banner-copy">
                <div class="profile-name-row">
                    <h2><%= Web.esc(profileUser.getDisplayName()) %></h2>
                    <span class="badge badge--<%= isTeacher ? "primary" : "success" %>"><%= Web.esc(profileUser.getRoleLabel()) %></span>
                </div>
                <p><%= Web.esc(ctxClassName) %> · <%= Web.esc(ctxSchoolName) %></p>
                <div class="profile-banner-meta">
                    <span><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4.5 21a7.5 7.5 0 0 1 15 0"/></svg> 账号：<%= Web.esc(profileUser.getUsername()) %></span>
                    <span><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5V5a2 2 0 0 1 2-2h13v18H6.5A2.5 2.5 0 0 1 4 18.5z"/></svg> <%= Web.esc(ctxTermName) %></span>
                </div>
            </div>
            <a class="btn btn--light" href="<%= appCtx %>/dashboard">回到工作台</a>
            <span class="profile-shape profile-shape--one" aria-hidden="true"></span>
            <span class="profile-shape profile-shape--two" aria-hidden="true"></span>
        </section>

        <section class="panel settings-card">
            <header class="panel-head">
                <div>
                    <p class="section-kicker">SECURITY</p>
                    <h2 class="panel-title">修改登录密码</h2>
                    <p class="panel-subtitle">建议定期更新密码，并使用至少 6 位、不易被猜到的组合。</p>
                </div>
                <span class="panel-icon panel-icon--indigo">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/><path d="M12 14v3"/></svg>
                </span>
            </header>

            <% if (passwordError != null) { %>
            <div class="inline-alert inline-alert--error" role="alert">
                <span class="inline-alert-icon">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 8v5M12 16.5v.1"/><circle cx="12" cy="12" r="9"/></svg>
                </span>
                <div>
                    <strong>密码没有更新</strong>
                    <p><%= Web.esc(passwordError) %></p>
                </div>
            </div>
            <% } %>

            <form class="stack-form" method="post" action="<%= appCtx %>/profile" novalidate>
                <input type="hidden" name="action" value="password">
                <div class="field">
                    <label class="field-label" for="current-password">当前密码</label>
                    <div class="input-shell input-shell--password">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/></svg>
                        </span>
                        <input id="current-password" name="currentPassword" type="password" placeholder="输入当前登录密码" autocomplete="current-password" required>
                        <button class="input-action" type="button" data-password-toggle aria-label="显示密码">
                            <svg class="icon-eye" viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6z"/><circle cx="12" cy="12" r="2.5"/></svg>
                        </button>
                    </div>
                </div>
                <div class="form-grid">
                    <div class="field">
                        <label class="field-label" for="new-password">新密码</label>
                        <div class="input-shell input-shell--password">
                            <span class="input-icon">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l7 3v5c0 4.5-3 7.6-7 9-4-1.4-7-4.5-7-9V6z"/><path d="M9.5 12l1.8 1.8L15 10"/></svg>
                            </span>
                            <input id="new-password" name="newPassword" type="password" placeholder="6–64 个字符" autocomplete="new-password" minlength="6" maxlength="64" required>
                            <button class="input-action" type="button" data-password-toggle aria-label="显示密码">
                                <svg class="icon-eye" viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6z"/><circle cx="12" cy="12" r="2.5"/></svg>
                            </button>
                        </div>
                    </div>
                    <div class="field">
                        <label class="field-label" for="confirm-password">确认新密码</label>
                        <div class="input-shell input-shell--password">
                            <span class="input-icon">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l7 3v5c0 4.5-3 7.6-7 9-4-1.4-7-4.5-7-9V6z"/><path d="M9.5 12l1.8 1.8L15 10"/></svg>
                            </span>
                            <input id="confirm-password" name="confirmPassword" type="password" placeholder="再次输入新密码" autocomplete="new-password" minlength="6" maxlength="64" required>
                            <button class="input-action" type="button" data-password-toggle aria-label="显示密码">
                                <svg class="icon-eye" viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6z"/><circle cx="12" cy="12" r="2.5"/></svg>
                            </button>
                        </div>
                    </div>
                </div>
                <div class="form-actions">
                    <button class="btn btn--primary" type="submit">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4L19 7"/></svg>
                        更新密码
                    </button>
                </div>
            </form>
        </section>
    </div>

    <aside class="profile-aside">
        <section class="panel aside-card">
            <div class="aside-card-head">
                <div>
                    <p class="section-kicker">ACCOUNT INFO</p>
                    <h3>账号信息</h3>
                </div>
                <span class="badge badge--success">正常</span>
            </div>
            <dl class="meta-list">
                <div><dt>登录账号</dt><dd><%= Web.esc(profileUser.getUsername()) %></dd></div>
                <div><dt>角色</dt><dd><%= Web.esc(profileUser.getRoleLabel()) %></dd></div>
                <div><dt>所属班级</dt><dd><%= Web.esc(ctxClassName) %></dd></div>
                <% if (!isTeacher && profileStudent != null) { %>
                <div><dt>学号</dt><dd><%= Web.esc(profileStudent.getStudentNo()) %></dd></div>
                <% } %>
                <div><dt>密码保护</dt><dd>PBKDF2 加密</dd></div>
            </dl>
        </section>

        <% if (isTeacher) { %>
        <section class="panel aside-card">
            <div class="aside-card-head">
                <div>
                    <p class="section-kicker">CLASS AT A GLANCE</p>
                    <h3>班级速览</h3>
                </div>
            </div>
            <div class="profile-stat-grid">
                <div class="profile-stat">
                    <span>在册学生</span>
                    <strong><%= classStats.getStudentCount() %><small> 人</small></strong>
                </div>
                <div class="profile-stat">
                    <span>班级均分</span>
                    <strong><%= Web.num(classStats.getAverage(), 1) %><small> 分</small></strong>
                </div>
                <div class="profile-stat">
                    <span>及格率</span>
                    <strong><%= Web.percent(classStats.getPassRate()) %></strong>
                </div>
                <div class="profile-stat">
                    <span>优秀率</span>
                    <strong><%= Web.percent(classStats.getExcellentRate()) %></strong>
                </div>
            </div>
        </section>
        <% } else if (profileStudent != null) { %>
        <section class="panel aside-card">
            <div class="aside-card-head">
                <div>
                    <p class="section-kicker">MY SNAPSHOT</p>
                    <h3>学业概览</h3>
                </div>
                <span class="badge badge--primary"><%= profileStat != null && profileStat.getRecordedCount() > 0 ? Web.esc(profileStat.getLevel()) : "待录入" %></span>
            </div>
            <div class="profile-stat-grid">
                <div class="profile-stat">
                    <span>个人均分</span>
                    <strong><%= profileStat != null && profileStat.getRecordedCount() > 0 ? Web.num(profileStat.getAverage(), 1) : "—" %><small> 分</small></strong>
                </div>
                <div class="profile-stat">
                    <span>班级排名</span>
                    <strong><%= profileStat != null && profileStat.getRecordedCount() > 0 ? "#" + profileStat.getRank() : "—" %></strong>
                </div>
                <div class="profile-stat">
                    <span>及格率</span>
                    <strong><%= profileStat != null && profileStat.getRecordedCount() > 0 ? Web.percent(profileStat.getPassRate()) : "—" %></strong>
                </div>
                <div class="profile-stat">
                    <span>已录科目</span>
                    <strong><%= profileStat == null ? 0 : profileStat.getRecordedCount() %><small> 科</small></strong>
                </div>
            </div>
            <a class="btn btn--soft btn--full" href="<%= appCtx %>/my-scores">查看完整成绩单</a>
        </section>
        <% } %>

        <a class="logout-card" href="<%= appCtx %>/logout">
            <span class="logout-card-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M10 17l5-5-5-5M15 12H3"/><path d="M14 3h5a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-5"/></svg>
            </span>
            <span><strong>退出当前账号</strong><small>退出后需要重新登录</small></span>
            <svg class="logout-arrow" viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6"/></svg>
        </a>

        <p class="profile-demo-note">当前数据已持久化到本机 MySQL，重启 Tomcat 不会丢失。</p>
    </aside>
</div>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
