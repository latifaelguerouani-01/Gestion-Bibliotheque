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
import java.io.OutputStream;
import java.nio.file.Files;

@WebServlet("/uploads/*")
public class UploadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo(); // Récupère le nom du fichier (ex: /uuid.png ou /uuid.pdf)
        if (pathInfo == null || pathInfo.equals("/")) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String nomFichier = pathInfo.substring(1);
        File fichier = UploadUtil.obtenirFichier(nomFichier);

        if (fichier == null || !fichier.exists() || !fichier.isFile()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Détection automatique du type MIME (image/png, application/pdf, etc.)
        String mimeType = getServletContext().getMimeType(fichier.getName());
        if (mimeType == null) {
            mimeType = Files.probeContentType(fichier.toPath());
        }
        if (mimeType == null) {
            mimeType = "application/octet-stream";
        }
        resp.setContentType(mimeType);
        resp.setContentLengthLong(fichier.length());

        // Envoi du flux binaire au navigateur
        try (FileInputStream in = new FileInputStream(fichier);
             OutputStream out = resp.getOutputStream()) {
            in.transferTo(out);
        }
    }
}