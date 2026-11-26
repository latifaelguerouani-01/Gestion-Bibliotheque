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

    private static final long MAX_PDF_BYTES = 50L * 1024 * 1024;
    private static final long MAX_COVER_BYTES = 5L * 1024 * 1024;

    private static final String BASE_UPLOAD_DIR = System.getProperty("user.home") + File.separator + "biblio_uploads";
    private static final String PDF_DIR = BASE_UPLOAD_DIR + File.separator + "pdf";
    private static final String COUVERTURE_DIR = BASE_UPLOAD_DIR + File.separator + "couvertures";
    private static final String AVATAR_DIR = BASE_UPLOAD_DIR + File.separator + "avatars";
    private static final long MAX_AVATAR_BYTES = 2L * 1024 * 1024;

    static {
        new File(PDF_DIR).mkdirs();
        new File(COUVERTURE_DIR).mkdirs();
        new File(AVATAR_DIR).mkdirs();
    }

    private UploadUtil() {}

    public static String enregistrerPdf(Part part) throws IOException {
        if (part == null || part.getSize() == 0 || estVide(part.getSubmittedFileName())) {
            return null;
        }
        if (part.getSize() > MAX_PDF_BYTES) {
            throw new IllegalArgumentException("livre.fichier.trop.gros");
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
        if (part.getSize() > MAX_COVER_BYTES) {
            throw new IllegalArgumentException("livre.fichier.trop.gros");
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

    /** Photo de profil : image de 2 Mo max. Retourne le nom du fichier ou null si aucun fichier choisi. */
    public static String enregistrerAvatar(Part part) throws IOException {
        if (part == null || part.getSize() == 0 || estVide(part.getSubmittedFileName())) return null;
        if (part.getSize() > MAX_AVATAR_BYTES) throw new IllegalArgumentException("profil.photo.trop.grosse");
        String extension = extraireExtension(part.getSubmittedFileName());
        if (!extension.matches("(?i)\\.(jpg|jpeg|png|webp|gif)")) throw new IllegalArgumentException("profil.photo.invalide");
        String uniqueName = UUID.randomUUID() + extension.toLowerCase();
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, Paths.get(AVATAR_DIR, uniqueName), StandardCopyOption.REPLACE_EXISTING);
        }
        return uniqueName;
    }

    public static File obtenirAvatar(String nomFichier) {
        if (!nomSecurise(nomFichier) || !nomFichier.matches("(?i).+\\.(jpg|jpeg|png|webp|gif)")) return null;
        File fichier = new File(AVATAR_DIR, nomFichier);
        return fichier.isFile() ? fichier : null;
    }

    public static void supprimerAvatar(String nomFichier) {
        if (!nomSecurise(nomFichier)) return;
        try { Files.deleteIfExists(Paths.get(AVATAR_DIR, nomFichier)); } catch (IOException ignored) {}
    }

    /** Fichier public autorisé : uniquement les couvertures d'images. */
    public static File obtenirCouverture(String nomFichier) {
        if (!nomSecurise(nomFichier) || !nomFichier.matches("(?i).+\\.(jpg|jpeg|png|webp|gif)")) return null;
        File fichier = new File(COUVERTURE_DIR, nomFichier);
        return fichier.isFile() ? fichier : null;
    }

    /** Fichier PDF privé : ne jamais exposer ce fichier directement au navigateur. */
    public static File obtenirPdfPrive(String nomFichier) {
        if (!nomSecurise(nomFichier) || !nomFichier.toLowerCase().endsWith(".pdf")) return null;
        File fichier = new File(PDF_DIR, nomFichier);
        try {
            if (!fichier.isFile()) return null;
            String base = new File(PDF_DIR).getCanonicalPath() + File.separator;
            return fichier.getCanonicalPath().startsWith(base) ? fichier : null;
        } catch (IOException e) {
            return null;
        }
    }

    private static boolean nomSecurise(String nom) {
        return nom != null && !nom.isBlank() && nom.equals(new File(nom).getName())
                && !nom.contains("..") && !nom.contains("/") && !nom.contains("\\");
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