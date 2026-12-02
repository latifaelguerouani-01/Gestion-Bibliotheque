package com.biblio.entities;

import jakarta.persistence.*;

/**
 * Surlignage ou sticker posé par un lecteur sur une page d'un emprunt en cours.
 * Supprimé quand l'emprunt est retourné ou expire : le livre redevient vierge.
 * Les coordonnées sont des pourcentages de la page (0-100).
 */
@Entity
@Table(name = "annotations_lecture", indexes = @Index(name = "idx_annotation_emprunt", columnList = "emprunt_id"))
public class Annotation {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "emprunt_id", nullable = false)
    private Long empruntId;

    @Column(nullable = false)
    private int page;

    /** HIGHLIGHT ou STICKER */
    @Column(nullable = false, length = 12)
    private String type;

    private double x;
    private double y;
    private double w;
    private double h;

    /** Couleur (#rrggbb) pour un surlignage, emoji pour un sticker. */
    @Column(length = 80)
    private String valeur;

    public Long getId() { return id; }
    public Long getEmpruntId() { return empruntId; }
    public void setEmpruntId(Long empruntId) { this.empruntId = empruntId; }
    public int getPage() { return page; }
    public void setPage(int page) { this.page = page; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public double getX() { return x; }
    public void setX(double x) { this.x = x; }
    public double getY() { return y; }
    public void setY(double y) { this.y = y; }
    public double getW() { return w; }
    public void setW(double w) { this.w = w; }
    public double getH() { return h; }
    public void setH(double h) { this.h = h; }
    public String getValeur() { return valeur; }
    public void setValeur(String valeur) { this.valeur = valeur; }
}
