package com.biblio.controller;

import com.biblio.util.UploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;

/** Sert les photos de profil aux utilisateurs connectés uniquement. */
@WebServlet("/avatar/*")
public class AvatarServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        String info = req.getPathInfo();
        File image = (info == null || info.length() < 2) ? null : UploadUtil.obtenirAvatar(info.substring(1));
        if (image == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        String mime = getServletContext().getMimeType(image.getName());
        if (mime == null || !mime.startsWith("image/")) mime = "application/octet-stream";
        resp.setContentType(mime);
        resp.setContentLengthLong(image.length());
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Cache-Control", "private, max-age=3600");
        try (FileInputStream in = new FileInputStream(image)) {
            in.transferTo(resp.getOutputStream());
        }
    }
}
