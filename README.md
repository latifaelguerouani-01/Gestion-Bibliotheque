# Gestion-Bibliothèque (Verdea)

Application Java 17 / Maven WAR / JSP-Servlets / Hibernate 6 / MySQL.

## Lancement
1. Vérifier les paramètres MySQL dans `src/main/resources/hibernate.cfg.xml` (port 3305 et identifiants locaux).
2. Importer le projet Maven dans IntelliJ IDEA.
3. Définir les deux codes d'activation administrateur (voir ci-dessous).
4. Lancer avec Tomcat 10.1, puis ouvrir `/login` ou `/inscription`.

## Authentification : une seule inscription, une seule connexion

**Inscription (`/inscription`)** : le même formulaire pour tout le monde (nom, prénom, e-mail, mot de passe, confirmation).
Le rôle n'existe pas dans le formulaire ; il est décidé côté serveur (`UtilisateursService.inscrire`) :

| E-mail saisi | Rôle |
|---|---|
| `Latifa@verdea` | ADMIN (après code d'activation de Latifa) |
| `Anas@verdea` | ADMIN (après code d'activation d'Anas) |
| tout autre e-mail | USER |

- Chacun choisit son propre mot de passe pendant l'inscription (haché avec BCrypt, coût 12).
- Un rôle envoyé dans la requête est ignoré. Une adresse déjà inscrite est refusée (même en cas de double clic).
- Les deux adresses `@verdea` ne sont pas de vraies boîtes mail : leur première inscription exige un code d'activation propre à chacun, pour que personne ne puisse s'inscrire à leur place et obtenir le rôle ADMIN.
- `AdminSetupServlet` et `admin-setup.jsp` ont été supprimés définitivement.

**Connexion (`/login`)** : une seule page, identifiant = adresse e-mail + mot de passe. Le rôle enregistré en base
dirige vers `/admin/dashboard` (ADMIN) ou `/user/dashboard` (USER).

## Codes d'activation administrateur
Chaque code est lu côté serveur, jamais stocké dans le dépôt. Deux options au choix :

**Variables d'environnement** (Windows PowerShell, puis redémarrer IntelliJ / Tomcat) :
```powershell
setx VERDEA_LATIFA_ADMIN_CODE "code-secret-de-latifa"
setx VERDEA_ANAS_ADMIN_CODE "code-secret-d-anas"
```

**Ou propriétés JVM** (IntelliJ > Run/Debug Configuration > Tomcat > VM options) :
```
-Dverdea.latifa.admin.code=code-secret-de-latifa -Dverdea.anas.admin.code=code-secret-d-anas
```

Utiliser deux codes différents et confidentiels. Si le code n'est pas configuré, l'inscription administrateur est refusée.

## Interface
- Une seule feuille de style : `src/main/webapp/assets/app.css` (palette Verdea centralisée dans `:root`).
- Même Sidebar, mêmes boutons et mêmes cartes sur Login, Inscription, Dashboards, Catalogue, Auteurs et Emprunts.
- Icônes SVG de trait pour la navigation ; quelques emojis sont utilisés pour les stickers de lecture et certains boutons.
- Mode clair / sombre : variables CSS surchargées par `[data-theme="dark"]` sur la balise `<html>`.
- Logo : `src/main/webapp/assets/verdea-logo.png` (fond transparent). Favicon : `favicon.ico`.

## État du développement
Connexion, inscription, dashboards, catalogue, auteurs, emprunts, favoris, lecteur PDF, aperçu, annotations de lecture, avis des lecteurs et page Profil & paramètres sont en place. Les quiz et la traduction complète de toutes les pages restent à intégrer et tester (voir « Langues »).

## Module Favoris
- Accès utilisateur via `/favoris` et le lien « Mes favoris » dans la sidebar.
- Ajout d'un livre depuis le catalogue et retrait depuis la page Favoris.
- Chaque favori est associé à un utilisateur et à un livre ; un même livre ne peut être enregistré deux fois dans les favoris du même utilisateur.
- La table `favoris` est créée/mise à jour par Hibernate grâce à `hibernate.hbm2ddl.auto=update` et au mapping `Favori`.
- Les administrateurs ne peuvent pas accéder à cette fonctionnalité utilisateur.
- Depuis « Mes favoris », chaque livre propose : **Détails**, **Aperçu** (10 pages), **Emprunter** (durée au choix) et **Retirer**.
- Le catalogue permet aussi d'ajouter / retirer un favori (bouton ♡ / ♥) sans quitter la page.


## Panier de lecture et emprunts
- L'utilisateur peut emprunter un livre depuis le Catalogue ou depuis ses Favoris.
- La durée est choisie au moment de l'emprunt, entre 1 et 90 jours.
- Le livre est marqué indisponible pendant l'emprunt ; un livre indisponible ne peut pas être emprunté.
- La page « Mon panier » (`/emprunts`) affiche les emprunts de l'utilisateur, les dates, le statut, le lien de lecture PDF et le retour anticipé.
- Le retour anticipé enregistre la date effective et rend le livre disponible.
- Un traitement serveur (`EmpruntExpirationListener`) vérifie chaque heure les emprunts dont la date prévue est dépassée et les clôture automatiquement. La vérification est également exécutée à l'ouverture du panier et du lecteur.
- Ajout d'un livre (ADMIN) : dans le catalogue, le formulaire permet de choisir le PDF et l'image de couverture directement depuis l'ordinateur (« Choisir un fichier »). Le chemin du fichier est enregistré en base de données (`pdf_path`, `couverture`).
- Les fichiers téléversés sont stockés hors de l'application, dans `${user.home}/verdea-uploads/` (sous-dossiers `pdf/` et `covers/`). Ce dossier peut être changé avec `-Dverdea.upload.dir=...` ou la variable d'environnement `VERDEA_UPLOAD_DIR`. Limites : PDF 50 Mo, couverture 5 Mo.
- Les anciens livres avec un chemin `/uploads/mon-livre.pdf` ou une URL HTTP(S) continuent de fonctionner.
- L'accès au lecteur est réservé au propriétaire d'un emprunt actif.

## Catalogue et page détail d'un livre
- Le catalogue propose des puces de **catégories** (`/livres?categorie=...`) pour filtrer les livres.
- Pour un lecteur, chaque carte n'a que **Voir détails** et **Favoris** ; la couverture et le titre mènent aussi à la page détail. Les boutons Modifier / Supprimer restent réservés à l'administrateur.
- La page détail (`/livre?id=...`, `LivreDetailServlet`, `Livres/detail.jsp`) affiche les informations complètes (couverture, auteurs, catégorie, ISBN, description, disponibilité), la note moyenne et les avis des lecteurs. Le lecteur peut y **ajouter / retirer des favoris** et **emprunter** le livre (ou « Continuer la lecture » s'il l'a déjà en cours).
- Le tableau de bord lecteur renvoie lui aussi vers cette page (« Voir détails »).

## Aperçu (favoris uniquement)
- Le bouton « Aperçu » n'existe que dans **Mes favoris** : `ApercuServlet` (`/apercu`) refuse l'accès si le livre n'est pas dans les favoris de l'utilisateur.
- Seules les **10 premières pages** sont servies, en images ; le serveur n'envoie ni le PDF ni les pages suivantes (constante `NB_PAGES_APERCU`). Nécessite PDFBox (déjà dans `pom.xml`).
- L'espace d'aperçu n'a qu'un seul bouton : **Mes favoris**. Aucune annotation n'y est possible.

## Espace de lecture (panier)
- Accessible uniquement au propriétaire d'un emprunt actif (`/lecture?empruntId=...`). La page lue est enregistrée automatiquement (colonne `derniere_page` de `emprunts`) et la lecture reprend à cet endroit.
- Barre du haut réduite à deux boutons : **Retourner** (avec confirmation) et **Mon panier**.
- **Annotations** : 4 surligneurs de couleur (glisser sur la page), 6 stickers (⭐ ❤️ 👍 💡 ❓ ❗, un clic pour poser) et une **gomme**. Elles sont enregistrées par page dans la table `annotations_lecture` (entité `Annotation`, créée par Hibernate), limitées à 500 par emprunt.
- Les annotations sont **supprimées au retour du livre** (bouton Retourner, retour anticipé ou expiration automatique) : un nouvel emprunt du même livre est vierge.
- À la dernière page, un bloc permet de laisser son **avis** (voir ci-dessous).

## Avis des lecteurs
- Un lecteur ayant emprunté un livre peut noter de 1 à 5 étoiles et commenter (2000 caractères max) : depuis la dernière page de l'espace de lecture ou via « ★ Donner mon avis » dans Mon panier (`/avis`, `AvisServlet`).
- Un seul avis par lecteur et par livre ; il peut être modifié.
- Les avis apparaissent dans **Admin > Avis** (`/admin/avis`), où l'administrateur peut les modérer, et sur la page détail du livre.

## Profil et paramètres
- Page `/profil` (`ProfilServlet`, lien « Profil & paramètres » dans la sidebar ou clic sur le nom), ouverte aux lecteurs et aux administrateurs.
- **Informations** : photo de profil (PNG, JPG, GIF, WebP, 2 Mo max), prénom et nom. L'e-mail (identifiant de connexion) n'est pas modifiable.
- **Mot de passe** : mot de passe actuel requis, nouveau mot de passe de 8 caractères minimum avec confirmation (BCrypt).
- **Langue** (français, anglais, arabe) et **mode** (clair / sombre) : enregistrés sur le compte (colonnes `photo`, `theme`, `langue` de `utilisateurs`, ajoutées par Hibernate) et restaurés à la connexion.
- Les photos sont stockées dans `${user.home}/verdea-uploads/avatars/` et servies uniquement aux utilisateurs connectés (`/avatar/*`).

## Langues
Les traductions sont dans `messages_fr/en/ar.properties` et exposées aux JSP par `I18nFilter` sous la forme `${t['cle']}`. Pour l'instant, le changement de langue traduit la sidebar, la page Profil, les avis et les messages d'erreur ; les autres pages restent en français. En arabe, le texte est affiché de droite à gauche (la sidebar reste à gauche).

## Administration (mise à jour)

Le tableau de bord administrateur propose maintenant des accès directs vers :
- **Catalogue** (`/livres`) : ajout, modification et suppression des livres, avec une catégorie/genre renseignée lors de l'ajout.
- **Auteurs** (`/auteurs`) : gestion des fiches auteurs.
- **Utilisateurs** (`/admin/users`) : consultation des comptes, activation/désactivation et changement de rôle. Le compte connecté et le dernier administrateur actif sont protégés. Les comptes sont désactivés plutôt que supprimés afin de préserver les références dans l'historique.
- **Avis** (`/admin/avis`) : consultation et modération des avis.
- **Rapport global** (`/admin/report`) : export CSV compatible avec Excel regroupant le catalogue, les auteurs, les comptes, l'historique des emprunts/retours et les avis enregistrés.

La catégorie des livres est ajoutée automatiquement par Hibernate avec `hibernate.hbm2ddl.auto=update`. Le rapport représente les données encore présentes en base et les historiques conservés par l'application ; les suppressions antérieures à cette mise à jour ne peuvent pas être reconstituées, car l'ancien projet ne possédait pas de journal d'audit.
# Gestion-Bibliothèque (Verdea)

Application Java 17 / Maven WAR / JSP-Servlets / Hibernate 6 / MySQL.

## Lancement
1. Vérifier les paramètres MySQL dans `src/main/resources/hibernate.cfg.xml` (port 3305 et identifiants locaux).
2. Importer le projet Maven dans IntelliJ IDEA.
3. Définir les deux codes d'activation administrateur (voir ci-dessous).
4. Lancer avec Tomcat 10.1, puis ouvrir `/login` ou `/inscription`.

## Authentification : une seule inscription, une seule connexion

**Inscription (`/inscription`)** : le même formulaire pour tout le monde (nom, prénom, e-mail, mot de passe, confirmation).
Le rôle n'existe pas dans le formulaire ; il est décidé côté serveur (`UtilisateursService.inscrire`) :

| E-mail saisi | Rôle |
|---|---|
| `Latifa@verdea` | ADMIN (après code d'activation de Latifa) |
| `Anas@verdea` | ADMIN (après code d'activation d'Anas) |
| tout autre e-mail | USER |

- Chacun choisit son propre mot de passe pendant l'inscription (haché avec BCrypt, coût 12).
- Un rôle envoyé dans la requête est ignoré. Une adresse déjà inscrite est refusée (même en cas de double clic).
- Les deux adresses `@verdea` ne sont pas de vraies boîtes mail : leur première inscription exige un code d'activation propre à chacun, pour que personne ne puisse s'inscrire à leur place et obtenir le rôle ADMIN.
- `AdminSetupServlet` et `admin-setup.jsp` ont été supprimés définitivement.

**Connexion (`/login`)** : une seule page, identifiant = adresse e-mail + mot de passe. Le rôle enregistré en base
dirige vers `/admin/dashboard` (ADMIN) ou `/user/dashboard` (USER).

## Codes d'activation administrateur
Chaque code est lu côté serveur, jamais stocké dans le dépôt. Deux options au choix :

**Variables d'environnement** (Windows PowerShell, puis redémarrer IntelliJ / Tomcat) :
```powershell
setx VERDEA_LATIFA_ADMIN_CODE "code-secret-de-latifa"
setx VERDEA_ANAS_ADMIN_CODE "code-secret-d-anas"
```

**Ou propriétés JVM** (IntelliJ > Run/Debug Configuration > Tomcat > VM options) :
```
-Dverdea.latifa.admin.code=code-secret-de-latifa -Dverdea.anas.admin.code=code-secret-d-anas
```

Utiliser deux codes différents et confidentiels. Si le code n'est pas configuré, l'inscription administrateur est refusée.

## Interface
- Une seule feuille de style : `src/main/webapp/assets/app.css` (palette Verdea centralisée dans `:root`).
- Même Sidebar, mêmes boutons et mêmes cartes sur Login, Inscription, Dashboards, Catalogue, Auteurs et Emprunts.
- Icônes SVG de trait pour la navigation ; quelques emojis sont utilisés pour les stickers de lecture et certains boutons.
- Mode clair / sombre : variables CSS surchargées par `[data-theme="dark"]` sur la balise `<html>`.
- Logo : `src/main/webapp/assets/verdea-logo.png` (fond transparent). Favicon : `favicon.ico`.

## État du développement
Connexion, inscription, dashboards, catalogue, auteurs, emprunts, favoris, lecteur PDF, aperçu, annotations de lecture, avis des lecteurs et page Profil & paramètres sont en place. Les quiz et la traduction complète de toutes les pages restent à intégrer et tester (voir « Langues »).

## Module Favoris
- Accès utilisateur via `/favoris` et le lien « Mes favoris » dans la sidebar.
- Ajout d'un livre depuis le catalogue et retrait depuis la page Favoris.
- Chaque favori est associé à un utilisateur et à un livre ; un même livre ne peut être enregistré deux fois dans les favoris du même utilisateur.
- La table `favoris` est créée/mise à jour par Hibernate grâce à `hibernate.hbm2ddl.auto=update` et au mapping `Favori`.
- Les administrateurs ne peuvent pas accéder à cette fonctionnalité utilisateur.
- Depuis « Mes favoris », chaque livre propose : **Détails**, **Aperçu** (10 pages), **Emprunter** (durée au choix) et **Retirer**.
- Le catalogue permet aussi d'ajouter / retirer un favori (bouton ♡ / ♥) sans quitter la page.


## Panier de lecture et emprunts
- L'utilisateur peut emprunter un livre depuis le Catalogue ou depuis ses Favoris.
- La durée est choisie au moment de l'emprunt, entre 1 et 90 jours.
- Le livre est marqué indisponible pendant l'emprunt ; un livre indisponible ne peut pas être emprunté.
- La page « Mon panier » (`/emprunts`) affiche les emprunts de l'utilisateur, les dates, le statut, le lien de lecture PDF et le retour anticipé.
- Le retour anticipé enregistre la date effective et rend le livre disponible.
- Un traitement serveur (`EmpruntExpirationListener`) vérifie chaque heure les emprunts dont la date prévue est dépassée et les clôture automatiquement. La vérification est également exécutée à l'ouverture du panier et du lecteur.
- Ajout d'un livre (ADMIN) : dans le catalogue, le formulaire permet de choisir le PDF et l'image de couverture directement depuis l'ordinateur (« Choisir un fichier »). Le chemin du fichier est enregistré en base de données (`pdf_path`, `couverture`).
- Les fichiers téléversés sont stockés hors de l'application, dans `${user.home}/verdea-uploads/` (sous-dossiers `pdf/` et `covers/`). Ce dossier peut être changé avec `-Dverdea.upload.dir=...` ou la variable d'environnement `VERDEA_UPLOAD_DIR`. Limites : PDF 50 Mo, couverture 5 Mo.
- Les anciens livres avec un chemin `/uploads/mon-livre.pdf` ou une URL HTTP(S) continuent de fonctionner.
- L'accès au lecteur est réservé au propriétaire d'un emprunt actif.

## Catalogue et page détail d'un livre
- Le catalogue propose des puces de **catégories** (`/livres?categorie=...`) pour filtrer les livres.
- Pour un lecteur, chaque carte n'a que **Voir détails** et **Favoris** ; la couverture et le titre mènent aussi à la page détail. Les boutons Modifier / Supprimer restent réservés à l'administrateur.
- La page détail (`/livre?id=...`, `LivreDetailServlet`, `Livres/detail.jsp`) affiche les informations complètes (couverture, auteurs, catégorie, ISBN, description, disponibilité), la note moyenne et les avis des lecteurs. Le lecteur peut y **ajouter / retirer des favoris** et **emprunter** le livre (ou « Continuer la lecture » s'il l'a déjà en cours).
- Le tableau de bord lecteur renvoie lui aussi vers cette page (« Voir détails »).

## Aperçu (favoris uniquement)
- Le bouton « Aperçu » n'existe que dans **Mes favoris** : `ApercuServlet` (`/apercu`) refuse l'accès si le livre n'est pas dans les favoris de l'utilisateur.
- Seules les **10 premières pages** sont servies, en images ; le serveur n'envoie ni le PDF ni les pages suivantes (constante `NB_PAGES_APERCU`). Nécessite PDFBox (déjà dans `pom.xml`).
- L'espace d'aperçu n'a qu'un seul bouton : **Mes favoris**. Aucune annotation n'y est possible.

## Espace de lecture (panier)
- Accessible uniquement au propriétaire d'un emprunt actif (`/lecture?empruntId=...`). La page lue est enregistrée automatiquement (colonne `derniere_page` de `emprunts`) et la lecture reprend à cet endroit.
- Barre du haut réduite à deux boutons : **Retourner** (avec confirmation) et **Mon panier**.
- **Annotations** : 4 surligneurs de couleur (glisser sur la page), 6 stickers (⭐ ❤️ 👍 💡 ❓ ❗, un clic pour poser) et une **gomme**. Elles sont enregistrées par page dans la table `annotations_lecture` (entité `Annotation`, créée par Hibernate), limitées à 500 par emprunt.
- Les annotations sont **supprimées au retour du livre** (bouton Retourner, retour anticipé ou expiration automatique) : un nouvel emprunt du même livre est vierge.
- À la dernière page, un bloc permet de laisser son **avis** (voir ci-dessous).

## Avis des lecteurs
- Un lecteur ayant emprunté un livre peut noter de 1 à 5 étoiles et commenter (2000 caractères max) : depuis la dernière page de l'espace de lecture ou via « ★ Donner mon avis » dans Mon panier (`/avis`, `AvisServlet`).
- Un seul avis par lecteur et par livre ; il peut être modifié.
- Les avis apparaissent dans **Admin > Avis** (`/admin/avis`), où l'administrateur peut les modérer, et sur la page détail du livre.

## Profil et paramètres
- Page `/profil` (`ProfilServlet`, lien « Profil & paramètres » dans la sidebar ou clic sur le nom), ouverte aux lecteurs et aux administrateurs.
- **Informations** : photo de profil (PNG, JPG, GIF, WebP, 2 Mo max), prénom et nom. L'e-mail (identifiant de connexion) n'est pas modifiable.
- **Mot de passe** : mot de passe actuel requis, nouveau mot de passe de 8 caractères minimum avec confirmation (BCrypt).
- **Langue** (français, anglais, arabe) et **mode** (clair / sombre) : enregistrés sur le compte (colonnes `photo`, `theme`, `langue` de `utilisateurs`, ajoutées par Hibernate) et restaurés à la connexion.
- Les photos sont stockées dans `${user.home}/verdea-uploads/avatars/` et servies uniquement aux utilisateurs connectés (`/avatar/*`).

## Langues
Les traductions sont dans `messages_fr/en/ar.properties` et exposées aux JSP par `I18nFilter` sous la forme `${t['cle']}`. Pour l'instant, le changement de langue traduit la sidebar, la page Profil, les avis et les messages d'erreur ; les autres pages restent en français. En arabe, le texte est affiché de droite à gauche (la sidebar reste à gauche).

## Administration (mise à jour)

Le tableau de bord administrateur propose maintenant des accès directs vers :
- **Catalogue** (`/livres`) : ajout, modification et suppression des livres, avec une catégorie/genre renseignée lors de l'ajout.
- **Auteurs** (`/auteurs`) : gestion des fiches auteurs.
- **Utilisateurs** (`/admin/users`) : consultation des comptes, activation/désactivation et changement de rôle. Le compte connecté et le dernier administrateur actif sont protégés. Les comptes sont désactivés plutôt que supprimés afin de préserver les références dans l'historique.
- **Avis** (`/admin/avis`) : consultation et modération des avis.
- **Rapport global** (`/admin/report`) : export rapport en format pdf regroupant le catalogue, les auteurs, les comptes, l'historique des emprunts/retours et les avis enregistrés.

La catégorie des livres est ajoutée automatiquement par Hibernate avec `hibernate.hbm2ddl.auto=update`. Le rapport représente les données encore présentes en base et les historiques conservés par l'application ; les suppressions antérieures à cette mise à jour ne peuvent pas être reconstituées, car l'ancien projet ne possédait pas de journal d'audit.
