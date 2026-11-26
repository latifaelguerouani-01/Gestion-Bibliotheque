package com.biblio.controller;

import com.biblio.util.UploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;

/** Sert uniquement les couvertures. Les PDF ne sont jamais accessibles via /uploads. */
@WebServlet("/uploads/*")
public class UploadServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        if (pathInfo == null || pathInfo.length() < 2) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        File image = UploadUtil.obtenirCouverture(pathInfo.substring(1));
        if (image == null) {
            // Répondre 404 également pour les anciens liens PDF directs.
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        String mime = getServletContext().getMimeType(image.getName());
        if (mime == null || !mime.startsWith("image/")) mime = "application/octet-stream";
        resp.setContentType(mime);
        resp.setContentLengthLong(image.length());
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Cache-Control", "public, max-age=86400");
        try (FileInputStream in = new FileInputStream(image)) {
            in.transferTo(resp.getOutputStream());
        }
    }
}
