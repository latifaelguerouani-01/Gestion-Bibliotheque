# Verdea — Gestion intelligente de bibliothèque

**Verdea** est une application web de gestion de bibliothèque développée en Java EE. Elle permet aux lecteurs de découvrir des livres, gérer leurs favoris, effectuer des emprunts, lire des documents PDF directement dans l'application, annoter leurs lectures, suivre leur activité et tester leur compréhension grâce à des quiz générés à partir du contenu des livres.

L'application dispose également d'un espace administrateur permettant de gérer le catalogue, les auteurs, les utilisateurs, les emprunts et les avis.

---

## 1. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Java 17 | Langage de développement |
| Maven | Gestion des dépendances et compilation |
| JSP | Interfaces utilisateur |
| Jakarta Servlets | Gestion des requêtes HTTP |
| Hibernate 6 | ORM et persistance des données |
| MySQL 8 | Base de données relationnelle |
| Apache Tomcat 10.1 | Serveur d'application |
| PDFBox | Lecture, extraction de texte et traitement des PDF |
| HTML5 / CSS3 / JavaScript | Interface et interactions |
| BCrypt | Hachage sécurisé des mots de passe |

**Architecture :** MVC (Model – View – Controller), organisée autour des couches Entity, DAO, Service, Controller et View.

## 2. Installation et démarrage

### Prérequis

- JDK 17.
- IntelliJ IDEA.
- Maven.
- MySQL 8.
- Apache Tomcat 10.1.
- MySQL Workbench (recommandé).

### Configuration de la base de données

1. Créer une base de données nommée `gestion_bibliotheque`.
2. Ouvrir `src/main/resources/hibernate.cfg.xml`.
4. Adapter le port, le nom d'utilisateur et le mot de passe selon la configuration MySQL locale.

### Migration SQL

Avant le premier lancement de la version intégrant les nouvelles fonctionnalités de lecture, exécuter le script suivant dans MySQL Workbench :

`database/migrations/2026-12-verdea-lecture.sql`

Cette migration :
- Ajoute la colonne `favoris.date_ajout` si elle n'existe pas.
- Initialise correctement les dates des favoris existants.
- Évite les valeurs datetime invalides.
- Ajoute les colonnes de suivi du temps de lecture.
- Ajoute le compteur des sessions de lecture.
- Préserve les données existantes.

La migration peut être exécutée sur une base contenant déjà des favoris.

Hibernate utilise `hibernate.hbm2ddl.auto=update` pour mettre à jour le schéma au démarrage.

### Lancement avec IntelliJ IDEA

1. Importer le projet en tant que projet Maven.
2. Attendre le téléchargement des dépendances.
3. Configurer Tomcat 10.1.
4. Vérifier la configuration de la base de données.
5. Configurer les codes d'activation administrateur.
6. Démarrer Tomcat.
7. Accéder à l'application :

- `http://localhost:8080/Gestion-Bibliothèque/login`
- `http://localhost:8080/Gestion-Bibliothèque/inscription`

Le context path peut varier selon la configuration de déploiement Tomcat.

---

## 3. Authentification et gestion des rôles

Verdea utilise un système d'authentification centralisé avec une seule page d'inscription et une seule page de connexion.

### Inscription

Tous les utilisateurs utilisent le même formulaire :

- Nom.
- Prénom.
- Adresse e-mail.
- Mot de passe.
- Confirmation du mot de passe.

Le rôle est déterminé côté serveur et ne peut pas être choisi depuis le formulaire.

| Adresse e-mail | Rôle |
|---|---|
| `Latifa@verdea` | ADMIN après activation |
| `Anas@verdea` | ADMIN après activation |
| Toute autre adresse | USER |

Les mots de passe sont hachés avec BCrypt (coût 12).

Les adresses administrateur nécessitent un code d'activation spécifique.

### Configuration des codes administrateur

Les codes sont configurés côté serveur, jamais enregistrés dans le dépôt GitHub.

**Variables d'environnement Windows :**

```powershell
setx VERDEA_LATIFA_ADMIN_CODE "code-secret-de-latifa"
setx VERDEA_ANAS_ADMIN_CODE "code-secret-d-anas"
```

**Ou propriétés JVM dans IntelliJ :**

```text
-Dverdea.latifa.admin.code=code-secret-de-latifa
-Dverdea.anas.admin.code=code-secret-d-anas
```

Les codes doivent être différents et confidentiels.

### Connexion

La connexion utilise l'adresse e-mail et le mot de passe.

Après authentification :
- ADMIN est redirigé vers `/admin/dashboard`.
- USER est redirigé vers `/user/dashboard`.

Les autorisations sont vérifiées côté serveur.

---

## 4. Interface graphique et identité visuelle Verdea

L'application utilise une identité visuelle commune inspirée de la nature, de la lecture et des bibliothèques modernes.

### Charte graphique

Palette principale :

| Couleur | Code |
|---|---|
| Forest Green | `#174d3a` |
| Teal | `#247c78` |
| Gold | `#d49a42` |
| Ivory | `#f5f2e9` |

Typographies :
- DM Sans.
- Playfair Display.

### Composants de l'interface

Les interfaces reposent sur des composants communs :
- Sidebar de navigation.
- Cartes de livres.
- Boutons d'action.
- Formulaires.
- Champs de saisie.
- Menus de sélection.
- Tableaux.
- Alertes et messages.
- Indicateurs de statut.

Les styles principaux sont centralisés dans :

`src/main/webapp/assets/app.css`

### Modes d'affichage

Deux thèmes sont disponibles :

- Light Mode.
- Dark Mode.

Le thème est enregistré dans le profil utilisateur et restauré lors de la connexion.

### Logo et ressources graphiques

Le logo principal est disponible dans :

`src/main/webapp/assets/verdea-logo.png`

Le favicon est disponible dans :

`src/main/webapp/favicon.ico`

---

## 5. Gestion multilingue

Verdea prend en charge trois langues :

- Français.
- Anglais.
- Arabe.

Les préférences linguistiques sont enregistrées dans le compte utilisateur.

Les fichiers de traduction sont :

```text
src/main/resources/messages_fr.properties
src/main/resources/messages_en.properties
src/main/resources/messages_ar.properties
```

Le filtre `I18nFilter` transmet les traductions aux pages JSP.

La langue est restaurée après chaque connexion.

### Support de l'arabe

Lorsque la langue arabe est sélectionnée :
- La direction du texte passe en RTL.
- L'attribut `dir="rtl"` est appliqué aux interfaces concernées.
- Les textes arabes utilisent les ressources de traduction disponibles.

La couverture des traductions dépend des pages et des clés déjà définies dans les fichiers de ressources.

---

## 6. Espace utilisateur

Le lecteur dispose d'un tableau de bord personnel permettant d'accéder aux principales fonctionnalités de la bibliothèque.

### Tableau de bord USER

Il permet notamment de consulter :
- Les livres empruntés.
- Les livres favoris.
- Les informations de lecture disponibles.
- Les accès rapides au catalogue.
- Les activités liées au compte.

### Catalogue des livres

Le catalogue permet de :
- Consulter les livres disponibles.
- Rechercher des livres.
- Filtrer par catégorie.
- Consulter les couvertures.
- Accéder aux informations détaillées.
- Consulter les auteurs.
- Voir la disponibilité des livres.
- Ajouter ou retirer un livre des favoris.

Les administrateurs disposent en plus des actions de gestion du catalogue.

### Page détail d'un livre

La page détail présente :
- Titre.
- Couverture.
- Auteur(s).
- Catégorie.
- ISBN.
- Description.
- Disponibilité.
- Note moyenne.
- Avis des lecteurs.

Le lecteur peut emprunter le livre ou continuer sa lecture lorsqu'un emprunt est déjà actif.

---

## 7. Gestion des favoris

Le module Favoris permet à chaque lecteur de sauvegarder les livres qui l'intéressent.

Fonctionnalités :
- Ajouter un livre aux favoris.
- Retirer un livre des favoris.
- Consulter sa liste personnelle.
- Accéder aux détails d'un livre.
- Consulter un aperçu.
- Emprunter un livre depuis les favoris.

Chaque favori est associé à un utilisateur et à un livre.

Un même livre ne peut pas être ajouté plusieurs fois aux favoris du même utilisateur.

La table `favoris` utilise notamment la colonne `date_ajout` pour enregistrer la date d'ajout et permettre le tri chronologique.

Les administrateurs ne peuvent pas accéder aux fonctionnalités personnelles des lecteurs.

---

## 8. Panier de lecture et gestion des emprunts

La fonctionnalité « Mon panier » permet au lecteur de gérer ses emprunts.

### Emprunter un livre

Un lecteur peut emprunter un livre depuis :
- Le catalogue.
- La page détail.
- La page Favoris.

La durée d'emprunt est choisie entre 1 et 90 jours.

Un livre indisponible ne peut pas être emprunté.

### Gestion des emprunts

La page `/emprunts` affiche :
- Les livres empruntés.
- Les dates d'emprunt.
- Les dates de retour prévues.
- Les statuts des emprunts.
- Les accès à l'espace de lecture.
- Les possibilités de retour anticipé.

### Retour anticipé

Le lecteur peut retourner un livre avant la date prévue.

Le système :
- Enregistre la date effective du retour.
- Met à jour le statut de l'emprunt.
- Rend le livre disponible.
- Supprime les annotations associées à cet emprunt.

### Expiration automatique

Le traitement `EmpruntExpirationListener` vérifie périodiquement les emprunts expirés.

La vérification est effectuée chaque heure et également lors de l'ouverture du panier et de l'espace de lecture.

Les emprunts dépassant leur date limite sont clôturés automatiquement.

---

## 9. Gestion des fichiers et téléversements

Les administrateurs peuvent ajouter des livres avec :
- Un document PDF.
- Une image de couverture.

Limites de téléversement :
- PDF : 50 Mo.
- Couverture : 5 Mo.

Les fichiers sont stockés en dehors du répertoire public de l'application.

Le dossier par défaut est :

```text
${user.home}/verdea-uploads/
```

Organisation :

```text
verdea-uploads/
├── pdf/
├── covers/
└── avatars/
```

Le dossier peut être personnalisé avec :

```text
-Dverdea.upload.dir=C:\verdea-uploads
```

Ou avec la variable d'environnement :

```text
VERDEA_UPLOAD_DIR
```

Les fichiers privés ne sont pas exposés directement comme des ressources publiques.

---

## 10. Aperçu des livres

Le module Aperçu permet de consulter un extrait d'un livre avant de l'emprunter.

L'accès est réservé aux utilisateurs ayant ajouté le livre à leurs favoris.

Caractéristiques :
- Accès depuis la page Favoris.
- Affichage des dix premières pages maximum.
- Conversion des pages PDF en images.
- Utilisation de PDFBox.
- Aucun accès aux pages suivantes.
- Aucune annotation dans le mode aperçu.

Le serveur ne transmet pas le document PDF complet au navigateur pour cette fonctionnalité.

---

## 11. Espace de lecture privé

L'espace de lecture constitue une fonctionnalité centrale de Verdea.

Il permet de lire les livres empruntés directement dans l'application.

### Accès sécurisé

L'accès est réservé au propriétaire d'un emprunt actif.

Le lecteur ne peut pas accéder au document d'un autre utilisateur.

Les fichiers PDF sont récupérés depuis leur stockage privé.

L'espace de lecture ne propose pas de bouton de téléchargement du PDF.

### Progression de lecture

La progression est enregistrée automatiquement.

La colonne `derniere_page` de la table `emprunts` permet de :
- Mémoriser la dernière page consultée.
- Restaurer la progression.
- Reprendre la lecture au dernier emplacement enregistré.

### Barre de navigation

L'interface de lecture conserve deux actions principales :
- Retourner.
- Mon panier.

### Annotations

Le lecteur dispose d'outils permettant de personnaliser son expérience :

**Surlignage**
- Quatre couleurs de surlignage.
- Sélection de texte par glissement sur la page.

**Stickers**
- Six symboles d'annotation.
- Placement sur les pages du document.
- Enregistrement de leur position.

**Gomme**
- Suppression des annotations.

Les annotations sont enregistrées dans la table `annotations_lecture` et associées à un emprunt et à une page.

Elles sont supprimées lors du retour du livre ou de son expiration.

Un nouvel emprunt commence donc avec une nouvelle session d'annotations.

### Avis après lecture

À la dernière page, le lecteur peut accéder à la fonctionnalité d'évaluation du livre.

---

## 12. Quiz de lecture automatique

Verdea intègre un module de quiz permettant au lecteur de tester sa compréhension du contenu des livres qu'il a terminés.

Le quiz est accessible via :

`/quiz`

### Sélection du livre

Le module affiche les livres déjà retournés par l'utilisateur.

Seuls les livres associés à un emprunt terminé et disposant d'un fichier PDF peuvent être sélectionnés.

### Génération automatique des questions

Le système utilise :
- Apache PDFBox.
- PDFTextStripper.
- L'extraction du texte du document PDF.
- Une analyse des phrases et du vocabulaire.

Le serveur analyse jusqu'aux trente premières pages du document pour générer les questions.

### Format du quiz

- Jusqu'à cinq questions.
- Questions à compléter.
- Quatre propositions de réponse.
- Une seule réponse correcte par question.
- Choix mélangés automatiquement.

Les questions sont construites à partir de phrases présentes dans le contenu du livre.

### Résultats

Après validation :
- Calcul du score.
- Affichage du nombre de bonnes réponses.
- Affichage des réponses correctes.
- Possibilité de choisir un autre livre.

### Limites techniques

La génération automatique nécessite un PDF contenant du texte exploitable.

Les PDF numérisés uniquement sous forme d'images, sans couche de texte sélectionnable, ne permettent pas nécessairement de générer des questions.

En cas de document invalide, inaccessible ou insuffisamment exploitable, un message d'erreur est affiché.

---

## 13. Statistiques et suivi du temps de lecture

Verdea intègre un mécanisme de suivi du temps passé dans l'espace de lecture.

Les nouvelles données sont enregistrées dans la table `emprunts`.

Colonnes concernées :

| Colonne | Description |
|---|---|
| `temps_lecture_secondes` | Temps de lecture cumulé en secondes |
| `sessions_lecture` | Nombre de sessions de lecture enregistrées |

Le suivi permet de mesurer :
- Le temps total passé en lecture.
- Le nombre de sessions.
- Le temps moyen par session.

Les données sont basées sur les sessions réellement enregistrées dans l'espace de lecture et non sur des valeurs fictives.

---

## 14. Avis et évaluations des lecteurs

Un utilisateur ayant emprunté un livre peut laisser un avis.

Fonctionnalités :
- Notation de 1 à 5 étoiles.
- Commentaire de 2 000 caractères maximum.
- Modification d'un avis existant.
- Affichage des avis sur la page détail.
- Modération des avis par l'administrateur.

Un seul avis est autorisé par utilisateur et par livre.

Les avis peuvent être publiés depuis l'espace de lecture ou depuis la page Mon panier.

---

## 15. Profil et paramètres

Chaque utilisateur dispose d'une page personnelle accessible via `/profil`.

Elle permet de gérer :

### Informations personnelles
- Prénom.
- Nom.
- Photo de profil.

L'adresse e-mail utilisée pour la connexion n'est pas modifiable.

### Mot de passe

La modification nécessite :
- Le mot de passe actuel.
- Le nouveau mot de passe.
- La confirmation du nouveau mot de passe.

Le nouveau mot de passe doit contenir au minimum huit caractères.

Le stockage utilise BCrypt.

### Préférences

L'utilisateur peut choisir :
- La langue : français, anglais ou arabe.
- Le thème : clair ou sombre.

Ces préférences sont enregistrées dans la base de données et restaurées lors de la connexion.

### Photo de profil

Formats acceptés :
- PNG.
- JPG.
- GIF.
- WebP.

Taille maximale : 2 Mo.

Les avatars sont stockés dans le dossier privé `verdea-uploads/avatars/` et servis uniquement aux utilisateurs connectés.

---

## 16. Espace administrateur

L'espace administrateur permet de gérer les principales ressources de la bibliothèque.

### Tableau de bord ADMIN

Il présente des indicateurs concernant :
- Les comptes utilisateurs.
- Les emprunts en cours.
- Les avis des lecteurs.
- Les accès aux différents modules de gestion.

### Gestion du catalogue

L'administrateur peut :
- Ajouter des livres.
- Modifier les informations.
- Supprimer des livres.
- Ajouter des couvertures.
- Téléverser des documents PDF.
- Gérer les catégories et la disponibilité.

### Gestion des auteurs

Le module Auteurs permet :
- Ajouter un auteur.
- Modifier une fiche.
- Consulter la liste des auteurs.
- Gérer les informations des auteurs.

### Gestion des utilisateurs

Accessible via `/admin/users`.

Fonctionnalités :
- Consulter les comptes.
- Activer ou désactiver un compte.
- Modifier les rôles.

Le compte administrateur connecté et le dernier administrateur actif sont protégés.

Les comptes sont désactivés plutôt que supprimés afin de préserver l'historique et les relations avec les autres entités.

### Gestion des avis

Accessible via `/admin/avis`.

L'administrateur peut consulter et modérer les avis publiés par les lecteurs.

### Gestion des emprunts

L'administrateur peut consulter les emprunts et suivre les opérations de prêt et de retour.

### Rapport administratif

Accessible via :

`/admin/report`

Le rapport PDF regroupe les informations disponibles concernant :
- Le catalogue.
- Les auteurs.
- Les comptes utilisateurs.
- L'historique des emprunts et des retours.
- Les avis enregistrés.

Le rapport représente les données conservées dans la base. Les anciennes suppressions ne peuvent pas être reconstituées si elles n'ont pas été enregistrées dans un journal d'audit.

---

## 17. Sécurité et protection des données

Verdea applique plusieurs mécanismes de sécurité :

- Authentification par e-mail et mot de passe.
- Hachage BCrypt des mots de passe.
- Contrôle des rôles côté serveur.
- Protection des routes administrateur.
- Vérification de la propriété des emprunts.
- Accès privé aux fichiers PDF.
- Stockage des fichiers en dehors du répertoire public.
- Vérification des droits d'accès aux favoris et annotations.
- Protection des comptes administrateur.
- Conservation des relations historiques lors de la désactivation des comptes.

Les fichiers PDF des emprunts ne sont pas proposés en téléchargement direct depuis l'espace de lecture.

---

## 18. Structure générale du projet

```text
Gestion-Bibliotheque/
│
├── src/
│   └── main/
│       ├── java/
│       │   └── com/biblio/
│       │       ├── controller/
│       │       ├── dao/
│       │       ├── entities/
│       │       ├── filter/
│       │       ├── service/
│       │       └── util/
│       │
│       ├── resources/
│       │   ├── hibernate.cfg.xml
│       │   ├── messages_fr.properties
│       │   ├── messages_en.properties
│       │   └── messages_ar.properties
│       │
│       └── webapp/
│           ├── assets/
│           │   ├── app.css
│           │   ├── verdea-logo.png
│           │   └── logo.ico
│           │
│           ├── WEB-INF/
│           │   └── views/
│           │       ├── partials/
│           │       ├── user-dashboard.jsp
│           │       ├── admin-dashboard.jsp
│           │       ├── profil.jsp
│           │       └── quiz.jsp
│           │
│           ├── Livres/
│           ├── Auteurs/
│           ├── Favoris/
│           ├── Emprunts/
│           ├── login.jsp
│           └── inscription.jsp
│
├── database/
│   └── migrations/
│       └── 2026-12-verdea-lecture.sql
│
├── pom.xml
└── README.md
```

---

## 19. Principales routes de l'application

| Fonctionnalité | Route |
|---|---|
| Connexion | `/login` |
| Inscription | `/inscription` |
| Déconnexion | `/logout` |
| Dashboard lecteur | `/user/dashboard` |
| Dashboard administrateur | `/admin/dashboard` |
| Catalogue | `/livres` |
| Détail d'un livre | `/livre?id=...` |
| Auteurs | `/auteurs` |
| Favoris | `/favoris` |
| Emprunts / panier | `/emprunts` |
| Aperçu | `/apercu` |
| Espace de lecture | `/lecture?empruntId=...` |
| Quiz | `/quiz` |
| Profil | `/profil` |
| Gestion des utilisateurs | `/admin/users` |
| Modération des avis | `/admin/avis` |
| Rapport administratif | `/admin/report` |

---

## 20. Évolutions du projet

Le projet Verdea a évolué progressivement autour de plusieurs axes :

1. Mise en place de l'architecture Java EE et de la connexion MySQL.
2. Développement de l'authentification et de la gestion des rôles.
3. Création des espaces administrateur et lecteur.
4. Développement du catalogue et de la gestion des auteurs.
5. Ajout des favoris et du système d'emprunt.
6. Intégration du lecteur PDF privé.
7. Développement des annotations et de la progression de lecture.
8. Ajout des avis et de la modération.
9. Développement du profil et des préférences.
10. Ajout des traductions françaises, anglaises et arabes.
11. Mise en place du suivi du temps de lecture.
12. Intégration du quiz automatique à partir du contenu PDF.
13. Amélioration progressive de l'interface et des thèmes.

---

## 21. Auteur du projet

**Projet :** Gestion-Bibliothèque — Verdea  
**Technologies principales :** Java 17, Maven, JSP, Servlets, Hibernate 6, MySQL et Tomcat 10.1.

**Verdea — Read, Discover, Grow.**