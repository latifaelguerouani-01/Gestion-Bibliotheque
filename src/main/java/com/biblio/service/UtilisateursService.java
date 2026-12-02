package com.biblio.service;

import com.biblio.dao.UtilisateurDAO;
import com.biblio.entities.Role;
import com.biblio.entities.Utilisateurs;
import org.mindrot.jbcrypt.BCrypt;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;

public class UtilisateursService {

    public static final String ROLE_ADMIN = "ADMIN";
    public static final String ROLE_USER = "USER";

    private static final String EMAIL_LATIFA = "latifa@verdea";
    private static final String EMAIL_ANAS = "anas@verdea";

    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");

    private final UtilisateurDAO utilisateursDAO = new UtilisateurDAO();

    public void ajouterUtilisateur(Utilisateurs utilisateur) {
        if (utilisateur == null) {
            throw new IllegalArgumentException("Utilisateur obligatoire.");
        }
        utilisateursDAO.ajouter(utilisateur);
    }

    public Utilisateurs authentifier(String identifiant, String motDePasse) {
        if (identifiant == null || motDePasse == null || identifiant.trim().isEmpty() || motDePasse.isEmpty()) {
            return null;
        }
        Utilisateurs utilisateur = utilisateursDAO.trouverParIdentifiant(identifiant.trim());
        if (utilisateur == null) return null;

        // Prise en charge selon le nom du getter (isActif ou getActif)
        boolean actif = true;
        try {
            actif = utilisateur.isActif();
        } catch (NoSuchMethodError ignored) {
            // Dans le cas où le getter serait différent
        }
        if (!actif) return null;

        String hash = utilisateur.getMotDePasse();
        try {
            if (hash != null && hash.startsWith("$2") && BCrypt.checkpw(motDePasse, hash)) {
                return utilisateur;
            }
        } catch (IllegalArgumentException ignored) {
            return null;
        }
        return null;
    }

    public void inscrire(Utilisateurs utilisateur, String codeActivation) {
        if (utilisateur == null || estVide(utilisateur.getNom()) || estVide(utilisateur.getPrenom())) {
            throw new IllegalArgumentException("auth.nom.requis");
        }

        String nom = utilisateur.getNom().trim();
        String prenom = utilisateur.getPrenom().trim();
        if (nom.length() > 100 || prenom.length() > 100) {
            throw new IllegalArgumentException("auth.champ.long");
        }

        String email = utilisateur.getEmail() == null
                ? "" : utilisateur.getEmail().trim().toLowerCase(Locale.ROOT);
        boolean latifaAdmin = EMAIL_LATIFA.equals(email);
        boolean anasAdmin = EMAIL_ANAS.equals(email);
        boolean adminCible = latifaAdmin || anasAdmin;

        if (!adminCible && !EMAIL_PATTERN.matcher(email).matches()) {
            throw new IllegalArgumentException("auth.email.invalide");
        }
        if (email.length() > 150) {
            throw new IllegalArgumentException("auth.champ.long");
        }

        String motDePasse = utilisateur.getMotDePasse();
        if (motDePasse == null || motDePasse.length() < 8) {
            throw new IllegalArgumentException("auth.password.min");
        }
        if (utilisateursDAO.emailExiste(email)) {
            throw new IllegalArgumentException("auth.email.existe");
        }

        String roleStr = ROLE_USER;
        if (adminCible) {
            String attendu = codeAttendu(latifaAdmin ? "VERDEA_LATIFA_ADMIN_CODE" : "VERDEA_ANAS_ADMIN_CODE",
                    latifaAdmin ? "verdea.latifa.admin.code" : "verdea.anas.admin.code");
            if (attendu == null) {
                throw new IllegalArgumentException("admin.code.non.configure");
            }
            if (codeActivation == null || !MessageDigest.isEqual(
                    attendu.getBytes(StandardCharsets.UTF_8),
                    codeActivation.trim().getBytes(StandardCharsets.UTF_8))) {
                throw new IllegalArgumentException("admin.code.invalide");
            }
            roleStr = ROLE_ADMIN;
        } else if (codeActivation != null && !codeActivation.isBlank()) {
            throw new IllegalArgumentException("admin.code.inutile");
        }

        utilisateur.setId(null);
        utilisateur.setNom(nom);
        utilisateur.setPrenom(prenom);
        utilisateur.setEmail(email);
        utilisateur.setMotDePasse(BCrypt.hashpw(motDePasse, BCrypt.gensalt(12)));

        // Attribution du rôle (compatible String ou Enum)
        assignerRole(utilisateur, roleStr);
        utilisateur.setActif(true);

        try {
            utilisateursDAO.ajouter(utilisateur);
        } catch (IllegalStateException e) {
            if (utilisateursDAO.emailExiste(email)) {
                throw new IllegalArgumentException("auth.email.existe");
            }
            throw e;
        }
    }

    private void assignerRole(Utilisateurs u, String roleStr) {
        try {
            // Si votre entité attend un Enum Role
            u.setRole(Role.valueOf(roleStr));
        } catch (NoSuchMethodError | Exception e) {
            // Si votre entité attend un String
            try {
                Utilisateurs.class.getMethod("setRole", String.class).invoke(u, roleStr);
            } catch (Exception ignored) {}
        }
    }

    private static String codeAttendu(String variableEnvironnement, String proprieteJvm) {
        String code = System.getenv(variableEnvironnement);
        if (code == null || code.isBlank()) {
            code = System.getProperty(proprieteJvm);
        }
        return code == null || code.isBlank() ? null : code.trim();
    }

    private static boolean estVide(String valeur) {
        return valeur == null || valeur.trim().isEmpty();
    }

    public List<Utilisateurs> afficherUtilisateurs() {
        return utilisateursDAO.lister();
    }

    public Utilisateurs rechercherUtilisateur(Long id) {
        if (id == null || id <= 0) {
            throw new IllegalArgumentException("Identifiant invalide.");
        }
        return utilisateursDAO.trouverParId(id);
    }

    public void modifierUtilisateur(Utilisateurs utilisateur) {
        if (utilisateur == null || utilisateur.getId() == null) {
            throw new IllegalArgumentException("Utilisateur invalide.");
        }
        utilisateursDAO.modifier(utilisateur);
    }

    public void supprimerUtilisateur(Long id) {
        if (id == null || id <= 0) {
            throw new IllegalArgumentException("Identifiant invalide.");
        }
        utilisateursDAO.supprimer(id);
    }

    private static final java.util.Set<String> LANGUES = java.util.Set.of("fr", "en", "ar");
    private static final java.util.Set<String> THEMES = java.util.Set.of("light", "dark");

    /** Modifie prénom, nom et photo (photo = null : inchangée ; "" : supprimée). */
    public void modifierProfil(Long id, String prenom, String nom, String photo) {
        if (estVide(nom) || estVide(prenom)) throw new IllegalArgumentException("auth.nom.requis");
        String p = prenom.trim(), n = nom.trim();
        if (p.length() > 100 || n.length() > 100) throw new IllegalArgumentException("auth.champ.long");
        utilisateursDAO.mettreAJour(id, u -> {
            u.setPrenom(p);
            u.setNom(n);
            if (photo != null) u.setPhoto(photo.isEmpty() ? null : photo);
        });
    }

    public void changerMotDePasse(Long id, String actuel, String nouveau, String confirmation) {
        Utilisateurs u = rechercherUtilisateur(id);
        if (u == null || actuel == null || u.getMotDePasse() == null || !u.getMotDePasse().startsWith("$2")
                || !BCrypt.checkpw(actuel, u.getMotDePasse())) {
            throw new IllegalArgumentException("profil.mdp.actuel.incorrect");
        }
        if (nouveau == null || nouveau.length() < 8) throw new IllegalArgumentException("auth.password.min");
        if (!nouveau.equals(confirmation)) throw new IllegalArgumentException("auth.password.confirmation");
        String hash = BCrypt.hashpw(nouveau, BCrypt.gensalt(12));
        utilisateursDAO.mettreAJour(id, x -> x.setMotDePasse(hash));
    }

    public void modifierPreferences(Long id, String langue, String theme) {
        if (!LANGUES.contains(langue) || !THEMES.contains(theme)) throw new IllegalArgumentException("operation.erreur");
        utilisateursDAO.mettreAJour(id, u -> { u.setLangue(langue); u.setTheme(theme); });
    }

    /** Saves the initial login language without changing the user's theme. */
    public void definirLangueInitiale(Long id, String langue) {
        if (!LANGUES.contains(langue)) throw new IllegalArgumentException("operation.erreur");
        utilisateursDAO.mettreAJour(id, u -> {
            if (u.getLangue() == null || u.getLangue().isBlank()) u.setLangue(langue);
        });
    }
}
