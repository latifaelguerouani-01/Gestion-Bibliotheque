package com.biblio.service;

import com.biblio.dao.FavoriDAO;
import com.biblio.entities.Livre;
import java.util.Collections;
import java.util.List;

public class FavoriService {

    private final FavoriDAO dao = new FavoriDAO();

    public void ajouterFavori(Long utilisateurId, Long livreId) {
        if (utilisateurId != null && livreId != null) {
            dao.ajouter(utilisateurId, livreId);
        }
    }

    public void retirerFavori(Long utilisateurId, Long livreId) {
        if (utilisateurId != null && livreId != null) {
            dao.retirer(utilisateurId, livreId);
        }
    }

    public List<Long> listerIdsFavoris(Long utilisateurId) {
        if (utilisateurId == null) return Collections.emptyList();
        return dao.listerIdsParUtilisateur(utilisateurId);
    }

    public List<Livre> afficherFavoris(Long utilisateurId) {
        if (utilisateurId == null) return Collections.emptyList();
        return dao.listerLivresParUtilisateur(utilisateurId);
    }
}