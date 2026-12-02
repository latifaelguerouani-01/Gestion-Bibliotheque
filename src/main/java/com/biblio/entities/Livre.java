package com.biblio.entities;

import jakarta.persistence.*;
import java.util.HashSet;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;

@Entity
@Table(name = "livres")
public class Livre {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String titre;

    @Column(unique = true, length = 30)
    private String isbn;

    @Column(length = 3000)
    private String description;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "livre_traductions", joinColumns = @JoinColumn(name = "livre_id"))
    @MapKeyColumn(name = "langue", length = 5)
    private Map<String, TraductionLivre> traductions = new HashMap<>();

    @Column(length = 100)
    private String categorie;

    @Column
    private String couverture;

    @Column(name = "pdf_path")
    private String pdfPath;

    @Column(nullable = false)
    private boolean disponible = true;

    @Column(nullable = false)
    private boolean archive = false;

    @ManyToMany
    @JoinTable(
            name = "livre_auteur",
            joinColumns = @JoinColumn(name = "livre_id"),
            inverseJoinColumns = @JoinColumn(name = "auteur_id")
    )
    private Set<Auteur> auteurs = new HashSet<>();

    public Livre() {
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }

    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Map<String, TraductionLivre> getTraductions() { return traductions; }
    public void setTraductions(Map<String, TraductionLivre> traductions) { this.traductions = traductions; }

    @Transient
    public String getTitreAffiche() {
        TraductionLivre t = traductions.get(com.biblio.util.LangueCourante.get());
        return t != null && t.getTitre() != null && !t.getTitre().isBlank() ? t.getTitre() : titre;
    }

    @Transient
    public String getDescriptionAffiche() {
        TraductionLivre t = traductions.get(com.biblio.util.LangueCourante.get());
        return t != null && t.getDescription() != null && !t.getDescription().isBlank() ? t.getDescription() : description;
    }

    @Transient
    public String getDescriptionHtmlAffiche() {
        return com.biblio.util.HtmlContenu.nettoyer(getDescriptionAffiche());
    }

    public String getCategorie() { return categorie; }
    public void setCategorie(String categorie) { this.categorie = categorie; }

    public String getCouverture() { return couverture; }
    public void setCouverture(String couverture) { this.couverture = couverture; }

    @Transient
    public boolean isCouvertureLocale() {
        return couverture != null && couverture.startsWith("media/covers/");
    }

    public String getPdfPath() { return pdfPath; }
    public void setPdfPath(String pdfPath) { this.pdfPath = pdfPath; }

    public boolean isDisponible() { return disponible; }
    public void setDisponible(boolean disponible) { this.disponible = disponible; }

    public boolean isArchive() { return archive; }
    public void setArchive(boolean archive) { this.archive = archive; }

    public Set<Auteur> getAuteurs() { return auteurs; }
    public void setAuteurs(Set<Auteur> auteurs) { this.auteurs = auteurs; }

    // Synchronisation de la relation bidirectionnelle
    public void addAuteur(Auteur auteur) {
        if (auteur != null) {
            this.auteurs.add(auteur);
            auteur.getLivres().add(this);
        }
    }

    public void removeAuteur(Auteur auteur) {
        if (auteur != null) {
            this.auteurs.remove(auteur);
            auteur.getLivres().remove(this);
        }
    }
}
