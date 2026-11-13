package com.biblio.dao;

import com.biblio.entities.Auteur;
import com.biblio.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;
import java.util.function.Consumer;

public class AuteurDAO {

    public void ajouter(Auteur a) {
        execute(s -> s.persist(a));
    }

    public List<Auteur> lister() {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.createQuery("FROM Auteur a ORDER BY a.nom, a.prenom", Auteur.class).list();
        }
    }

    public Auteur trouverParId(Long id) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            return s.get(Auteur.class, id);
        }
    }

    public Auteur trouverParNomComplet(String nom, String prenom) {
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "FROM Auteur a WHERE lower(trim(a.nom)) = lower(:nom) AND ( (:prenom IS NULL AND a.prenom IS NULL) OR lower(trim(a.prenom)) = lower(:prenom) )";
            return s.createQuery(hql, Auteur.class)
                    .setParameter("nom", nom.trim())
                    .setParameter("prenom", (prenom == null || prenom.isBlank()) ? null : prenom.trim())
                    .uniqueResult();
        }
    }

    public void modifier(Auteur a) {
        execute(s -> s.merge(a));
    }

    public void supprimer(Long id) {
        execute(s -> {
            Auteur a = s.get(Auteur.class, id);
            if (a != null) {
                s.createNativeMutationQuery("DELETE FROM livre_auteur WHERE auteur_id = :id")
                        .setParameter("id", id)
                        .executeUpdate();
                s.remove(a);
            }
        });
    }

    private void execute(Consumer<Session> action) {
        Transaction tx = null;
        try (Session s = HibernateUtil.getSessionFactory().openSession()) {
            tx = s.beginTransaction();
            action.accept(s);
            tx.commit();
        } catch (RuntimeException e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw e;
        }
    }
}