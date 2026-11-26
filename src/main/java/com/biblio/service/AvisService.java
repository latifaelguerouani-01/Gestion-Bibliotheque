package com.biblio.service;

import com.biblio.dao.AvisDAO;
import com.biblio.entities.Avis;

import java.util.List;

public class AvisService {

    private final AvisDAO avisDAO = new AvisDAO();

    public void ajouterAvis(Avis avis) {
        if (avis == null) {
            throw new IllegalArgumentException("Avis obligatoire.");
        }
        avisDAO.ajouter(avis);
    }

    public void enregistrerAvis(Long utilisateurId, Long livreId, int note, String commentaire) {
        if (utilisateurId == null || livreId == null) throw new IllegalArgumentException("avis.invalide");
        if (note < 1 || note > 5) throw new IllegalArgumentException("avis.note.invalide");
        String c = commentaire == null ? null : commentaire.trim();
        if (c != null && c.length() > 2000) throw new IllegalArgumentException("avis.commentaire.long");
        avisDAO.enregistrer(utilisateurId, livreId, note, (c == null || c.isEmpty()) ? null : c);
    }

    public Avis avisDuLecteur(Long utilisateurId, Long livreId) {
        return avisDAO.trouverParUtilisateurLivre(utilisateurId, livreId);
    }

    public List<Avis> avisDuLivre(Long livreId) {
        return avisDAO.listerParLivre(livreId);
    }

    public List<Avis> afficherAvis() {
        return avisDAO.lister();
    }

    public Avis rechercherAvis(Long id) {
        if (id == null || id <= 0) {
            throw new IllegalArgumentException("Identifiant invalide.");
        }
        return avisDAO.trouverParId(id);
    }

    public void modifierAvis(Avis avis) {
        if (avis == null || avis.getId() == null) {
            throw new IllegalArgumentException("Avis invalide.");
        }
        avisDAO.modifier(avis);
    }

    public void supprimerAvis(Long id) {
        if (id == null || id <= 0) {
            throw new IllegalArgumentException("Identifiant invalide.");
        }
        avisDAO.supprimer(id);
    }
}
