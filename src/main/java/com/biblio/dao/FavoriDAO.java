package com.biblio.dao;

import com.biblio.entities.Favori;
import com.biblio.entities.Livre;
import com.biblio.entities.Utilisateurs;
import com.biblio.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class FavoriDAO {

    public void ajouter(Long utilisateurId, Long livreId) {
        Transaction tx = null;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            tx = s.beginTransaction();
            Long count = s.createQuery(
                            "SELECT COUNT(f) FROM Favori f WHERE f.utilisateur.id = :uid AND f.livre.id = :lid",
                            Long.class)
                    .setParameter("uid", utilisateurId)
                    .setParameter("lid", livreId)
                    .uniqueResult();
            if (count == null || count == 0) {
                Utilisateurs u = s.get(Utilisateurs.class, utilisateurId);
                Livre l = s.get(Livre.class, livreId);
                if (u != null && l != null && !l.isArchive()) {
                    Favori f = new Favori();
                    f.setUtilisateur(u);
                    f.setLivre(l);
                    s.persist(f);
                }
            }
            tx.commit();
        } catch (RuntimeException e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

    public void retirer(Long utilisateurId, Long livreId) {
        Transaction tx = null;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            tx = s.beginTransaction();
            s.createMutationQuery("DELETE FROM Favori f WHERE f.utilisateur.id = :uid AND f.livre.id = :lid")
                    .setParameter("uid", utilisateurId)
                    .setParameter("lid", livreId)
                    .executeUpdate();
            tx.commit();
        } catch (RuntimeException e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

    public List<Long> listerIdsParUtilisateur(Long utilisateurId) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.createQuery(
                            "SELECT f.livre.id FROM Favori f WHERE f.utilisateur.id = :uid AND f.livre.archive = false ORDER BY f.dateAjout DESC",
                            Long.class)
                    .setParameter("uid", utilisateurId)
                    .list();
        }
    }

    public List<Livre> listerLivresParUtilisateur(Long utilisateurId) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            List<Favori> favoris = s.createQuery(
                            "SELECT DISTINCT f FROM Favori f JOIN FETCH f.livre l LEFT JOIN FETCH l.auteurs " +
                                    "WHERE f.utilisateur.id = :uid AND l.archive = false ORDER BY f.dateAjout DESC",
                            Favori.class)
                    .setParameter("uid", utilisateurId)
                    .list();
            return favoris.stream().map(Favori::getLivre).toList();
        }
    }
}