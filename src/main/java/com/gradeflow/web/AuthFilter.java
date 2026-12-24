package com.gradeflow.web;

import com.gradeflow.model.User;
import javax.servlet.DispatcherType;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;

/**
 * 统一 UTF-8 编码、基础安全响应头与登录拦截。
 * 资源文件与登录页无需登录即可访问。
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = "/*",
        dispatcherTypes = {DispatcherType.REQUEST})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {
        // 无需额外初始化。
    }

    @Override
    public void doFilter(ServletRequest servletRequest, ServletResponse servletResponse,
                         FilterChain chain) throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) servletRequest;
        HttpServletResponse response = (HttpServletResponse) servletResponse;

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "SAMEORIGIN");
        response.setHeader("Referrer-Policy", "same-origin");

        String path = request.getRequestURI().substring(request.getContextPath().length());
        if (path.isEmpty()) {
            path = "/";
        }

        if (path.startsWith("/assets/") || path.equals("/favicon.svg") || path.equals("/favicon.ico")) {
            response.setHeader("Cache-Control", "no-cache");
            chain.doFilter(request, response);
            return;
        }

        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");

        HttpSession session = request.getSession(false);
        User currentUser = session == null ? null : (User) session.getAttribute("currentUser");

        boolean publicPath = path.equals("/") || path.equals("/index.jsp") || path.equals("/login")
                || path.equals("/health");
        if (currentUser == null && !publicPath) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (currentUser != null && path.equals("/login")) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // 无需释放资源。
    }
}
