package com.biblio.entities;

import jakarta.persistence.*;
import java.util.HashSet;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;

@Entity
@Table(name = "auteurs")
public class Auteur {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String nom;

    @Column(length = 100)
    private String prenom;

    @Column(length = 2000)
    private String biographie;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "auteur_traductions", joinColumns = @JoinColumn(name = "auteur_id"))
    @MapKeyColumn(name = "langue", length = 5)
    private Map<String, TraductionAuteur> traductions = new HashMap<>();

    @ManyToMany(mappedBy = "auteurs")
    private Set<Livre> livres = new HashSet<>();

    public Auteur() {
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }

    public String getBiographie() { return biographie; }
    public void setBiographie(String biographie) { this.biographie = biographie; }

    public Map<String, TraductionAuteur> getTraductions() { return traductions; }
    public void setTraductions(Map<String, TraductionAuteur> traductions) { this.traductions = traductions; }

    @Transient
    public String getBiographieAffiche() {
        TraductionAuteur t = traductions.get(com.biblio.util.LangueCourante.get());
        return t != null && t.getBiographie() != null && !t.getBiographie().isBlank() ? t.getBiographie() : biographie;
    }

    @Transient
    public String getBiographieHtmlAffiche() {
        return com.biblio.util.HtmlContenu.nettoyer(getBiographieAffiche());
    }

    public Set<Livre> getLivres() { return livres; }
    public void setLivres(Set<Livre> livres) { this.livres = livres; }
}
