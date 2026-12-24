<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gradeflow.model.Student" %>
<%@ page import="com.gradeflow.model.User" %>
<%@ page import="com.gradeflow.store.GradeStore" %>
<%@ page import="com.gradeflow.util.Web" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    String mode = (String) request.getAttribute("mode");
    boolean editing = "edit".equals(mode);
    String pageTitle = editing ? "编辑学生档案" : "新增学生";
    String pageSubtitle = editing ? "调整学生的基本信息，登录账号保持不变。" : "创建学生档案，系统会自动生成对应的学生登录账号。";
    String pageKicker = "ROSTER · 名册维护";
    String activeNav = "students";

    Student editingStudent = (Student) request.getAttribute("student");
    String formNo = (String) request.getAttribute("formNo");
    String formName = (String) request.getAttribute("formName");
    String formGender = (String) request.getAttribute("formGender");
    if (formNo == null) formNo = "";
    if (formName == null) formName = "";
    if (formGender == null) formGender = "男";
    @SuppressWarnings("unchecked")
    List<String> errors = (List<String>) request.getAttribute("errors");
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
        <h2 class="section-title"><%= editing ? "编辑学生档案" : "创建一份新档案" %></h2>
    </div>
    <% if (editing) { %>
    <a class="btn btn--ghost" href="<%= appCtx %>/students/detail?id=<%= editingStudent.getId() %>">查看成绩详情</a>
    <% } %>
</div>

<div class="form-layout">
    <section class="panel form-panel">
        <header class="panel-head">
            <div>
                <p class="section-kicker">BASIC INFORMATION</p>
                <h2 class="panel-title">基本信息</h2>
                <p class="panel-subtitle">带 <span class="required-mark">*</span> 的字段为必填项。</p>
            </div>
            <span class="panel-icon panel-icon--indigo">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4.5 21a7.5 7.5 0 0 1 15 0"/></svg>
            </span>
        </header>

        <% if (errors != null && !errors.isEmpty()) { %>
        <div class="inline-alert inline-alert--error" role="alert">
            <span class="inline-alert-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 8v5M12 16.5v.1"/><circle cx="12" cy="12" r="9"/></svg>
            </span>
            <div>
                <strong>请检查以下内容</strong>
                <ul>
                    <% for (String error : errors) { %>
                    <li><%= Web.esc(error) %></li>
                    <% } %>
                </ul>
            </div>
        </div>
        <% } %>

        <form class="stack-form" method="post" action="<%= appCtx %>/students/form" novalidate>
            <% if (editing) { %>
            <input type="hidden" name="id" value="<%= editingStudent.getId() %>">
            <% } %>
            <div class="form-grid">
                <div class="field">
                    <label class="field-label" for="student-no">学号 <span class="required-mark">*</span></label>
                    <div class="input-shell">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="3"/><path d="M7 9h4M7 13h7M17 9h.1"/></svg>
                        </span>
                        <input id="student-no" name="studentNo" type="text" value="<%= Web.esc(formNo) %>"
                               placeholder="例如 20260111" maxlength="20" pattern="[A-Za-z0-9]{4,20}"
                               <%= editing ? "readonly" : "" %> required>
                    </div>
                    <p class="field-hint"><%= editing ? "学号是登录账号，创建后不可修改。" : "4–20 位字母或数字，将作为学生的登录账号。" %></p>
                </div>

                <div class="field">
                    <label class="field-label" for="student-name">姓名 <span class="required-mark">*</span></label>
                    <div class="input-shell">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4.5 21a7.5 7.5 0 0 1 15 0"/></svg>
                        </span>
                        <input id="student-name" name="name" type="text" value="<%= Web.esc(formName) %>"
                               placeholder="请输入学生姓名" minlength="2" maxlength="20" required>
                    </div>
                    <p class="field-hint">2–20 个字符，将展示在学生名册与成绩单中。</p>
                </div>
            </div>

            <div class="field">
                <span class="field-label">性别 <span class="required-mark">*</span></span>
                <div class="choice-group">
                    <label class="choice-card">
                        <input type="radio" name="gender" value="男" <%= "男".equals(formGender) ? "checked" : "" %>>
                        <span class="choice-indicator"></span>
                        <span>男</span>
                    </label>
                    <label class="choice-card">
                        <input type="radio" name="gender" value="女" <%= "女".equals(formGender) ? "checked" : "" %>>
                        <span class="choice-indicator"></span>
                        <span>女</span>
                    </label>
                </div>
            </div>

            <div class="account-preview">
                <span class="account-preview-icon">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/><path d="M12 14v3"/></svg>
                </span>
                <div>
                    <strong><%= editing ? "学生登录账号保持不变" : "系统将自动创建学生账号" %></strong>
                    <p>
                        <% if (editing) { %>
                        账号为学号 <strong><%= Web.esc(formNo) %></strong>。如需重置密码，请前往成绩详情页操作。
                        <% } else { %>
                        登录账号即学号，初始密码为 <strong><%= GradeStore.DEFAULT_PASSWORD %></strong>。创建后可继续录入该生成绩。
                        <% } %>
                    </p>
                </div>
            </div>

            <div class="form-actions">
                <a class="btn btn--ghost" href="<%= editing ? appCtx + "/students/detail?id=" + editingStudent.getId() : appCtx + "/students" %>">取消</a>
                <button class="btn btn--primary" type="submit">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4L19 7"/></svg>
                    <%= editing ? "保存修改" : "创建学生档案" %>
                </button>
            </div>
        </form>
    </section>

    <aside class="form-aside">
        <div class="panel aside-card">
            <p class="section-kicker">GOOD TO KNOW</p>
            <h3>名册维护说明</h3>
            <div class="tip-list">
                <div class="tip-item">
                    <span class="tip-index">01</span>
                    <p><strong>学号即账号</strong><span>学生使用学号登录，无需额外注册。</span></p>
                </div>
                <div class="tip-item">
                    <span class="tip-index">02</span>
                    <p><strong>自动生成密码</strong><span>初始密码为 123456，学生可在个人中心修改。</span></p>
                </div>
                <div class="tip-item">
                    <span class="tip-index">03</span>
                    <p><strong>删除会停用账号</strong><span>移除学生后，该学生的成绩与登录权限将一并失效。</span></p>
                </div>
            </div>
        </div>
    </aside>
</div>

<%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
