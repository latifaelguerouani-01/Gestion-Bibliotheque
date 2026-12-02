package com.biblio.filter;

import com.biblio.util.MessageUtil;
import com.biblio.util.LangueCourante;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/** Expose les traductions de la langue de la session sous le nom "t" : ${t['cle']}. */
@WebFilter(urlPatterns = "/*")
public class I18nFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        String path = req.getRequestURI().substring(req.getContextPath().length());
        HttpSession s = req.getSession(false);
        Object l = (s == null) ? null : s.getAttribute("langue");
        String langue = l == null ? "fr" : l.toString();
        if (!path.startsWith("/assets") && !path.startsWith("/uploads") && !path.startsWith("/avatar")) {
            LangueCourante.set(langue);
            req.setAttribute("t", MessageUtil.toutes(langue));
        }
        try {
            chain.doFilter(request, response);
        } finally {
            LangueCourante.clear();
        }
    }
}
