package com.biblio.dao;

import com.biblio.entities.Annotation;
import com.biblio.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class AnnotationDAO {

    public static final int MAX_PAR_EMPRUNT = 500;

    public List<Annotation> listerParEmprunt(Long empruntId) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.createQuery("FROM Annotation a WHERE a.empruntId = :id ORDER BY a.id", Annotation.class)
                    .setParameter("id", empruntId).list();
        }
    }

    /** @return l'annotation enregistrée, ou null si la limite est atteinte. */
    public Annotation ajouter(Annotation a) {
        Transaction tx = null;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            tx = s.beginTransaction();
            Long n = s.createQuery("SELECT COUNT(a) FROM Annotation a WHERE a.empruntId = :id", Long.class)
                    .setParameter("id", a.getEmpruntId()).uniqueResult();
            if (n != null && n >= MAX_PAR_EMPRUNT) { tx.rollback(); return null; }
            s.persist(a);
            tx.commit();
            return a;
        } catch (RuntimeException e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

    public void supprimer(Long id, Long empruntId) {
        Transaction tx = null;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            tx = s.beginTransaction();
            s.createMutationQuery("DELETE FROM Annotation a WHERE a.id = :id AND a.empruntId = :eid")
                    .setParameter("id", id).setParameter("eid", empruntId).executeUpdate();
            tx.commit();
        } catch (RuntimeException e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

    /** Efface toutes les annotations d'un emprunt, dans la session/transaction de l'appelant. */
    public static void supprimerParEmprunt(Session s, Long empruntId) {
        s.createMutationQuery("DELETE FROM Annotation a WHERE a.empruntId = :id")
                .setParameter("id", empruntId).executeUpdate();
    }
}
