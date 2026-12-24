package com.gradeflow.web;

import com.gradeflow.model.User;
import com.gradeflow.util.Web;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "LoginServlet", urlPatterns = "/login")
public class LoginServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (currentUser(request) != null) {
            redirect(request, response, "/dashboard");
            return;
        }
        render(request, response, "login");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = param(request, "username");
        String password = request.getParameter("password");

        User user = store.authenticate(username, password);
        if (user == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            request.setAttribute("loginError", "账号或密码不正确，请检查后重试。");
            request.setAttribute("username", username);
            render(request, response, "login");
            return;
        }

        HttpSession oldSession = request.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }
        HttpSession session = request.getSession(true);
        session.setMaxInactiveInterval(45 * 60);
        session.setAttribute("currentUser", user);
        Web.flash(session, "success", "欢迎回来，" + user.getDisplayName() + "。");
        redirect(request, response, "/dashboard");
    }
}
