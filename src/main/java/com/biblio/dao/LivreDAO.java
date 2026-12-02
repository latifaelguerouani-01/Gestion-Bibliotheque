package com.biblio.dao;

import com.biblio.entities.Livre;
import com.biblio.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class LivreDAO {

    public void ajouter(Livre livre) {
        Transaction tx = null;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            tx = s.beginTransaction();
            s.persist(livre);
            tx.commit();
        } catch (RuntimeException e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

    public void modifier(Livre livre) {
        Transaction tx = null;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            tx = s.beginTransaction();
            s.merge(livre);
            tx.commit();
        } catch (RuntimeException e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

    public List<Livre> lister() {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.createQuery("SELECT DISTINCT l FROM Livre l LEFT JOIN FETCH l.auteurs WHERE l.archive = false ORDER BY l.titre", Livre.class).list();
        }
    }

    public List<Livre> listerTous() {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.createQuery("SELECT DISTINCT l FROM Livre l LEFT JOIN FETCH l.auteurs ORDER BY l.titre", Livre.class).list();
        }
    }

    public List<Livre> rechercher(String q) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.createQuery(
                            "SELECT DISTINCT l FROM Livre l LEFT JOIN FETCH l.auteurs LEFT JOIN l.traductions t " +
                                    "WHERE l.archive = false AND (LOWER(l.titre) LIKE :q OR LOWER(COALESCE(l.isbn,'')) LIKE :q OR LOWER(COALESCE(l.description,'')) LIKE :q OR LOWER(COALESCE(t.titre,'')) LIKE :q OR LOWER(COALESCE(t.description,'')) LIKE :q) " +
                                    "ORDER BY l.titre", Livre.class)
                    .setParameter("q", "%" + (q != null ? q.toLowerCase() : "") + "%")
                    .list();
        }
    }

    public Livre trouverParId(Long id) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.createQuery("SELECT DISTINCT l FROM Livre l LEFT JOIN FETCH l.auteurs WHERE l.id = :id", Livre.class)
                    .setParameter("id", id)
                    .uniqueResult();
        }
    }

    public boolean existeParIsbn(String isbn) {
        return countIsbn(isbn, null);
    }

    public boolean existeParIsbnPourAutreLivre(String isbn, Long id) {
        return countIsbn(isbn, id);
    }

    private boolean countIsbn(String isbn, Long id) {
        if (isbn == null || isbn.isBlank()) return false;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "SELECT COUNT(l) FROM Livre l WHERE l.isbn = :isbn" + (id == null ? "" : " AND l.id <> :id");
            var query = s.createQuery(hql, Long.class).setParameter("isbn", isbn.trim());
            if (id != null) query.setParameter("id", id);
            Long count = query.uniqueResult();
            return count != null && count > 0;
        }
    }

    /**
     * Supprime physiquement un livre sans historique. S'il a déjà été emprunté,
     * le retire du catalogue en l'archivant afin de conserver les anciennes lignes d'emprunt.
     * @return true si suppression physique, false si archivage nécessaire.
     */
    public boolean supprimer(Long id) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            Transaction tx = s.beginTransaction();
            try {
                Livre livre = s.get(Livre.class, id);
                if (livre == null) {
                    tx.commit();
                    return true;
                }

                Long nombreEmprunts = s.createQuery(
                        "SELECT COUNT(e) FROM Emprunt e WHERE e.livre.id = :livreId", Long.class)
                        .setParameter("livreId", id).uniqueResult();
                if (nombreEmprunts != null && nombreEmprunts > 0) {
                    livre.setArchive(true);
                    tx.commit();
                    return false;
                }

                s.createMutationQuery("DELETE FROM Avis a WHERE a.livre.id = :livreId")
                        .setParameter("livreId", id).executeUpdate();
                s.createNativeMutationQuery("DELETE FROM favoris WHERE livre_id = :livreId")
                        .setParameter("livreId", id).executeUpdate();
                s.createNativeMutationQuery("DELETE FROM livre_auteur WHERE livre_id = :livreId")
                        .setParameter("livreId", id).executeUpdate();
                s.remove(livre);
                tx.commit();
                return true;
            } catch (RuntimeException e) {
                if (tx.isActive()) {
                    try { tx.rollback(); } catch (RuntimeException rollbackError) {
                        e.addSuppressed(rollbackError);
                    }
                }
                throw e;
            }
        }
    }
}
