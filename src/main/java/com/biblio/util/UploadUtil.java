package com.biblio.util;

import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

public final class UploadUtil {

    private static final String BASE_UPLOAD_DIR = System.getProperty("user.home") + File.separator + "biblio_uploads";
    private static final String PDF_DIR = BASE_UPLOAD_DIR + File.separator + "pdf";
    private static final String COUVERTURE_DIR = BASE_UPLOAD_DIR + File.separator + "couvertures";

    static {
        new File(PDF_DIR).mkdirs();
        new File(COUVERTURE_DIR).mkdirs();
    }

    private UploadUtil() {}

    public static String enregistrerPdf(Part part) throws IOException {
        if (part == null || part.getSize() == 0 || estVide(part.getSubmittedFileName())) {
            return null;
        }
        String fileName = part.getSubmittedFileName();
        String extension = extraireExtension(fileName);
        if (!".pdf".equalsIgnoreCase(extension)) {
            throw new IllegalArgumentException("livre.pdf.invalide");
        }
        String uniqueName = UUID.randomUUID() + extension;
        Path targetPath = Paths.get(PDF_DIR, uniqueName);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, targetPath, StandardCopyOption.REPLACE_EXISTING);
        }
        return uniqueName;
    }

    public static String enregistrerCouverture(Part part) throws IOException {
        if (part == null || part.getSize() == 0 || estVide(part.getSubmittedFileName())) {
            return null;
        }
        String fileName = part.getSubmittedFileName();
        String extension = extraireExtension(fileName);
        if (!extension.matches("(?i)\\.(jpg|jpeg|png|webp|gif)")) {
            throw new IllegalArgumentException("livre.couverture.invalide");
        }
        String uniqueName = UUID.randomUUID() + extension;
        Path targetPath = Paths.get(COUVERTURE_DIR, uniqueName);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, targetPath, StandardCopyOption.REPLACE_EXISTING);
        }
        return uniqueName;
    }

    public static File obtenirFichier(String nomFichier) {
        if (nomFichier == null || nomFichier.isBlank()) return null;

        File fCouv = new File(COUVERTURE_DIR, nomFichier);
        if (fCouv.exists()) return fCouv;

        File fPdf = new File(PDF_DIR, nomFichier);
        if (fPdf.exists()) return fPdf;

        return null;
    }

    public static void supprimer(String nomFichier) {
        if (nomFichier == null || nomFichier.isBlank()) {
            return;
        }
        try {
            Files.deleteIfExists(Paths.get(PDF_DIR, nomFichier));
            Files.deleteIfExists(Paths.get(COUVERTURE_DIR, nomFichier));
        } catch (IOException ignored) {}
    }

    private static String extraireExtension(String nomFichier) {
        if (nomFichier == null || !nomFichier.contains(".")) {
            return "";
        }
        return nomFichier.substring(nomFichier.lastIndexOf("."));
    }

    private static boolean estVide(String str) {
        return str == null || str.trim().isEmpty();
    }
}