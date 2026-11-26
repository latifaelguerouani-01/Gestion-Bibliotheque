package com.biblio.service;

import com.biblio.dao.AuteurDAO;
import com.biblio.dao.LivreDAO;
import com.biblio.entities.Auteur;
import com.biblio.entities.Livre;
import org.hibernate.exception.ConstraintViolationException;

import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class LivreService {

    private final LivreDAO dao = new LivreDAO();
    private final AuteurDAO auteurDAO = new AuteurDAO();

    public void ajouterLivre(Livre livre, String auteursStr) {
        valider(livre);
        String isbn = normaliser(livre.getIsbn());
        if (isbn != null && dao.existeParIsbn(isbn)) {
            throw new IllegalArgumentException("livre.isbn.existe");
        }
        livre.setIsbn(isbn);
        livre.setAuteurs(traiterEtChargerAuteurs(auteursStr));
        try {
            dao.ajouter(livre);
        } catch (ConstraintViolationException e) {
            throw new IllegalArgumentException("livre.isbn.existe");
        }
    }

    public void modifierLivre(Livre livre, String auteursStr) {
        if (livre == null || livre.getId() == null || dao.trouverParId(livre.getId()) == null) {
            throw new IllegalArgumentException("livre.invalide");
        }
        valider(livre);
        String isbn = normaliser(livre.getIsbn());
        if (isbn != null && dao.existeParIsbnPourAutreLivre(isbn, livre.getId())) {
            throw new IllegalArgumentException("livre.isbn.existe");
        }
        livre.setIsbn(isbn);
        livre.setAuteurs(traiterEtChargerAuteurs(auteursStr));
        try {
            dao.modifier(livre);
        } catch (ConstraintViolationException e) {
            throw new IllegalArgumentException("livre.isbn.existe");
        }
    }

    private Set<Auteur> traiterEtChargerAuteurs(String auteursStr) {
        Set<Auteur> resultat = new HashSet<>();
        if (auteursStr == null || auteursStr.isBlank()) {
            return resultat;
        }

        String[] parts = auteursStr.split(",");
        for (String part : parts) {
            String pleinNom = part.trim();
            if (pleinNom.isEmpty()) continue;

            String prenom = null;
            String nom = pleinNom;

            int lastSpace = pleinNom.lastIndexOf(' ');
            if (lastSpace > 0) {
                prenom = pleinNom.substring(0, lastSpace).trim();
                nom = pleinNom.substring(lastSpace + 1).trim();
            }

            Auteur existant = auteurDAO.trouverParNomComplet(nom, prenom);
            if (existant != null) {
                resultat.add(existant);
            } else {
                Auteur nouveau = new Auteur();
                nouveau.setNom(nom);
                nouveau.setPrenom(prenom);
                auteurDAO.ajouter(nouveau);
                resultat.add(nouveau);
            }
        }
        return resultat;
    }

    private void valider(Livre l) {
        if (l == null) throw new IllegalArgumentException("livre.obligatoire");
        if (l.getTitre() == null || l.getTitre().isBlank()) throw new IllegalArgumentException("livre.titre.obligatoire");
        l.setTitre(l.getTitre().trim());
    }

    private String normaliser(String s) {
        return s == null || s.isBlank() ? null : s.trim();
    }

    public List<Livre> afficherLivres() {
        return dao.lister();
    }

    public List<Livre> rechercherLivres(String q) {
        return (q == null || q.isBlank()) ? dao.lister() : dao.rechercher(q.trim());
    }

    public Livre rechercherLivre(Long id) {
        return dao.trouverParId(id);
    }

    public boolean supprimerLivre(Long id) {
        return dao.supprimer(id);
    }

    public List<Livre> afficherTousLesLivresPourRapport() {
        return dao.listerTous();
    }
}