# Jobserve

Jobserve est un agenda d'entreprises et d'offres pour organiser sa recherche d'emploi, réalisé par trois 3 personnes dans le cadre d'un test technique. Le projet comprend :

- un **front Flutter** (`front/`), utilisable en **web** et en **application Android** ;
- une **API Spring Boot** (`back/`) adossée à une base MariaDB.

| Branche | Contenu |
| --- | --- |
| `feat/mobileVersion` | Version **mobile (Android)** à jour du front |
| `feat/securitefront` | Version à jour de la **sécurité côté front** (authentification, stockage du jeton) |
| `feat/back` | API Spring Boot à jour |
| `feat/E1-US01-Front` | Front web historique (données fictives) |

> ⚠️ Les passages marqués **[À VÉRIFIER]** dépendent de l'état exact de vos branches. Relisez-les et ajustez-les avant de publier ce document.

## Sommaire

1. [Présentation](#1-présentation)
2. [Fonctionnalités](#2-fonctionnalités)
3. [Architecture](#3-architecture)
4. [Modèle de données](#4-modèle-de-données)
5. [Front (Flutter)](#5-front-flutter)
6. [Version mobile Android](#6-version-mobile-android)
7. [Back (Spring Boot)](#7-back-spring-boot)
8. [Connexion front ↔ back](#8-connexion-front--back)
9. [Sécurité](#9-sécurité)
10. [Déploiement](#10-déploiement)
11. [Qualité, maintenabilité, portabilité, scalabilité](#11-qualité-maintenabilité-portabilité-scalabilité)
12. [Organisation du travail](#12-organisation-du-travail)
13. [Dépannage](#13-dépannage)
14. [Ce qui n'est pas réalisé](#14-ce-qui-nest-pas-réalisé)

## 1. Présentation

### 1.1 Contexte

Jobserve est un agenda d'entreprises et d'offres pour organiser sa recherche d'emploi. Cette solution sert à ordonner ses pistes, démarches ou intérêts professionnels.

### 1.2 Principe global

- On enregistre des entreprises et des offres.
- On leur donne une note d'intérêt personnel de 1 à 10.
- Un contact dans l'entreprise ou une candidature envoyée ajoute 1 point automatiquement à la note.
- On suit chaque candidature avec un statut.
- Un indice de probabilité résume les chances de réussite selon plusieurs critères.

### 1.3 Exemple de persona

Léa, 20 ans, cherche une alternance et jongle entre 40 offres et des démarches éparpillées. Elle veut voir d'un coup d'œil où elle en est, quelles offres ou entreprises valent le coup et lesquelles relancer, y compris depuis son téléphone.

## 2. Fonctionnalités

**Statuts d'une candidature** : Postulé, Relancé, Entretien, Offre reçue, Accepté, Refusé, Abandonné.

**Indice de probabilité** : ni un chiffre ni un pourcentage, mais un niveau en 5 catégories calculé à partir de 4 critères (contact dans l'entreprise, candidature envoyée, niveau de diplôme adapté, entretien obtenu).

| Critères remplis | Niveau | Libellé |
| --- | --- | --- |
| 0 | 1 | Peu probable |
| 1 | 2 | Probable |
| 2 | 3 | Très probable |
| 3 | 4 | Extrêmement probable |
| 4 | 5 | Fait |

(Les libellés sont indicatifs.)

**État actuel du projet :**

- Le **front** couvre l'ensemble des écrans et des règles métier et fonctionne sur **web** et **Android**.
- L'**authentification** du front appelle le back (`POST /api/user/login`) et conserve le jeton JWT de façon sécurisée (voir [section 9](#9-sécurité)).
- Les autres écrans travaillent encore sur des données fictives gardées en mémoire **[À VÉRIFIER selon la branche]**.
- Le **back** expose une API sur une base MariaDB, sur le port **8091**.

Le détail de ce qui n'est pas fait se trouve dans la [section 14](#14-ce-qui-nest-pas-réalisé).

## 3. Architecture

| Dossier | Contenu |
| --- | --- |
| `front/` | Application Flutter (web et Android) |
| `front/android/` | Projet Android généré par Flutter |
| `back/` | API Spring Boot, base MariaDB et phpMyAdmin via Docker Compose |
| `.github/workflows/` | Intégration continue du front |

```
┌─────────────────────┐        HTTP/JSON (JWT)        ┌──────────────────┐      ┌──────────┐
│ Flutter             │ ────────────────────────────▶ │ Spring Boot      │ ───▶ │ MariaDB  │
│  • Web (navigateur) │                               │ API REST :8091   │      │  :3506   │
│  • Android (APK)    │ ◀──────────────────────────── │                  │ ◀─── │          │
└─────────────────────┘                               └──────────────────┘      └──────────┘
```

**Ports utilisés en local :**

| Service | Port | Remarque |
| --- | --- | --- |
| Front web (Docker, mode développement) | 8080 | |
| Back (Spring Boot) | **8091** | Défini dans `application.properties` **[À VÉRIFIER]** |
| MariaDB | 3506 | Redirigé vers le 3306 du conteneur |
| phpMyAdmin | 9988 | |

## 4. Modèle de données

| Entité | Champs |
| --- | --- |
| User | id, firstname, lastname, username, email, password, createdAt |
| Company | id, name, city, createdAt |
| Offer | id, rating, probability, isSpeculative, hasConnection, hasCorrectDiplomaLevel, gotJobInterview, createdAt, lastUpdatedAt |
| Application | id, appliedForAt, createdAt, lastUpdatedAt |
| Status | id, title |

**Relations :**

- Un utilisateur a 0 à plusieurs offres et 0 à plusieurs entreprises.
- Une entreprise a 0 à plusieurs offres.
- Une offre a 0 à 1 candidature.
- Un statut est porté par 0 à plusieurs candidatures, et une candidature n'a qu'un statut.

**Écarts connus entre le diagramme de départ, le back et le front :**

- Le front ajoute un champ `title` à l'offre, absent du diagramme et du back. Il est à rajouter.
- Le front représente le statut par une chaîne, le back par l'entité `Status`.
- Le front calcule la probabilité, alors que le back la stocke dans un entier. La stocker n'est pas utile.

## 5. Front (Flutter)

### 5.1 Technologies

| Élément | Version / paquet |
| --- | --- |
| Flutter | 3.50.x |
| Dart | 3.14 ou plus |
| Bibliothèque d'interface | `material_ui` |
| Requêtes HTTP | `http` |
| Stockage sécurisé du jeton | `flutter_secure_storage` |
| Analyse statique | `flutter_lints` |
| Image Docker de développement | `ghcr.io/knottx/flutter:3.50.2` |

### 5.2 Organisation du code

| Chemin | Rôle |
| --- | --- |
| `front/lib/main.dart` | Point d'entrée |
| `front/lib/app.dart` | Application, clé de navigation, ouverture de l'accueil et de la connexion |
| `front/lib/config.dart` | Adresse du back (`baseUrl`) **[À VÉRIFIER : à créer si absent]** |
| `front/lib/services/auth_service.dart` | Connexion, stockage et contrôle du jeton JWT **[À VÉRIFIER : chemin]** |
| `front/lib/style_constants.dart` | Couleurs (bleu pour les offres, vert pour les entreprises) et marge |
| `front/lib/models/` | Entreprise, offre, candidature et liste des statuts |
| `front/lib/fake_data/` | Données d'exemple : 6 entreprises, 2 offres |
| `front/lib/screens/` | Écrans |
| `front/lib/widgets/` | Composants réutilisables |
| `front/lib/rating.dart` | Calcul des notes |
| `front/lib/probability.dart` | Calcul de l'indice de probabilité |
| `front/android/` | Projet Android |
| `front/test/` | Tests |

La navigation utilise `Navigator` sans routes nommées. Les écrans se transmettent des fonctions (`onAuthenticated`, `onLogout`) plutôt que de passer par des URL.

### 5.3 Écrans

- **Connexion et inscription** : la connexion appelle le back et enregistre le jeton ; l'inscription vérifie que les cinq champs sont remplis et que l'e-mail contient un `@` **[À VÉRIFIER : appel réel du back pour l'inscription]**.
- **Accueil** : deux colonnes, Offres et Entreprises, côte à côte à partir de 800 px de large et l'une sous l'autre en dessous (ce qui est le cas sur téléphone). Chaque colonne a une recherche par texte et des filtres.
- **Fiche offre** et **fiche entreprise** : informations, notes, modification et suppression avec confirmation.
- **Formulaires** : entreprise (nom obligatoire, ville facultative), offre (titre, entreprise, note de 1 à 10 au curseur, quatre interrupteurs), candidature (offre sans candidature, date d'envoi, statut).
- **Candidatures** : liste avec changement de statut directement sur la carte.

### 5.4 Règles métier

- Note finale d'une offre = note saisie + bonus, plafonnée à 10. Le bonus vaut +1 avec un contact dans l'entreprise et +1 avec une candidature.
- Note d'une entreprise = meilleure note finale de ses offres.
- Indice de probabilité : niveau = nombre de critères remplis + 1.
- Les offres sont triées par date de dernière mise à jour décroissante, les entreprises par date de création décroissante.
- Supprimer une entreprise supprime aussi ses offres et leurs candidatures, après confirmation.

### 5.5 Récupérer le code

```bash
git clone https://github.com/GabrielAlbinet/jobserve.git
cd jobserve
```

Choisissez ensuite la branche selon votre besoin :

```bash
# Version mobile Android
git checkout feat/mobileVersion

# Version avec la sécurité front la plus récente
git checkout feat/securitefront
```

Pour disposer aussi du back, récupérez son dossier depuis sa branche :

```bash
git checkout feat/back -- back
```

### 5.6 Lancer le front en web

Prérequis : Flutter et Chrome,

```bash
cd front
flutter pub get
flutter run -d chrome
```

L'application est alors sur http://localhost:8091

### 5.7 Tests

```bash
cd front
flutter analyze
flutter test
```

15 tests automatisés :

- `test/probability_test.dart` : 4 tests sur l'indice de probabilité.
- `test/rating_test.dart` : 9 tests sur le bonus, la note finale et la note d'entreprise.
- `test/widgets_test.dart` : 2 tests sur l'accueil et sur le formulaire d'offre.

### 5.8 Intégration continue

Le workflow `.github/workflows/ci-front.yaml` (« Front CI ») se déclenche sur les pushs vers `main` et `feat/**`, et sur les pull requests vers `main`. Il installe Flutter, récupère les dépendances, lance `flutter analyze` et `flutter test`, puis compile avec `flutter build web`.

## 6. Version mobile Android

La version mobile se trouve sur la branche **`feat/mobileVersion`**. Le code Dart est le même que pour le web ; seul le dossier `front/android/` et la configuration réseau changent.

### 6.1 Prérequis (Windows)

| Outil | Remarque |
| --- | --- |
| JDK 17 ou plus | `JAVA_HOME` défini |
| Flutter | `flutter doctor` doit être fonctionnel |
| Android SDK | Installable **sans Android Studio** via les *command-line tools* (voir 6.2) |
| Visual C++ Redistributable x64 | Requis par `android.exe` (erreur `VCRUNTIME140.dll` introuvable sinon) |
| Un téléphone Android | Débogage USB activé (recommandé sur un PC lent) |

> Les avertissements `sdkmanager is deprecated` et `UseAllWindowsProcessorGroups` sont **sans gravité**.

### 6.2 Installer le SDK Android sans Android Studio

**1.** Téléchargez les *Command line tools only* sur https://developer.android.com/studio.

**2.** Respectez exactement cette arborescence :

```
C:\Android\sdk\
└── cmdline-tools\
    └── latest\
        ├── bin\
        ├── lib\
        └── ...
```

**3.** Installez les composants. Les `/` remplacent les `;` : le nouveau `sdkmanager` est appelé via PowerShell, qui coupe les arguments au point-virgule.

```powershell
cd C:\Android\sdk\cmdline-tools\latest\bin
.\sdkmanager.bat --sdk_root=C:\Android\sdk "platform-tools" "platforms/android-36" "build-tools/36.0.0"
```

**4.** Installez le **NDK** à la main. Gradle tente de l'installer seul, mais échoue pour la même raison de point-virgule (`Package ndk not found`). Remplacez la version par celle indiquée par l'erreur Gradle le cas échéant :

```powershell
& "C:\Android\sdk\cmdline-tools\latest\bin\sdkmanager.bat" --sdk_root=C:\Android\sdk "ndk/28.2.13676358"
dir C:\Android\sdk\ndk
```

**5.** Déclarez le SDK à Flutter :

```powershell
flutter config --android-sdk C:\Android\sdk
```

**6.** Licences. Le nouvel outil n'a plus besoin de `--licenses`. Si Flutter les réclame encore, créez le fichier de licence :

```powershell
New-Item -ItemType Directory -Force C:\Android\sdk\licenses
Set-Content -NoNewline -Path C:\Android\sdk\licenses\android-sdk-license -Value "24333f8a63b6825ea9c5514f83c2829b004d1fee"
```

> Cette étape revient à accepter les conditions d'utilisation du SDK Android de Google.

### 6.3 Variables d'environnement

Dans *Variables d'environnement* → *Variables utilisateur* :

| Variable | Valeur |
| --- | --- |
| `ANDROID_HOME` | `C:\Android\sdk` |
| `Path` (ajout) | `C:\Android\sdk\platform-tools` |

Rouvrez ensuite le terminal et IntelliJ, puis vérifiez :

```powershell
echo $env:ANDROID_HOME
adb version
flutter doctor -v
```

La section **Android toolchain** doit être cochée. L'erreur « Visual Studio not installed » est sans importance pour Android.

### 6.4 Configuration du projet Android

Si le dossier `front/android/` n'existe pas :

```powershell
cd front
flutter create --platforms=android .
```

Dans `front/android/app/src/main/AndroidManifest.xml`, la permission Internet et l'autorisation du HTTP en clair (**développement uniquement**) :

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET"/>

    <application
        android:label="jobserve"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:usesCleartextTraffic="true">
        <!-- ... reste du fichier inchangé ... -->
    </application>
</manifest>
```

> ⚠️ `usesCleartextTraffic="true"` est à **retirer en production** : utilisez alors HTTPS.

Pour un PC peu puissant, dans `front/android/gradle.properties` :

```properties
org.gradle.jvmargs=-Xmx1536M
org.gradle.daemon=true
```

### 6.5 Brancher le téléphone

1. *Paramètres → À propos du téléphone* : appuyez 7 fois sur **Numéro de build**.
2. *Options pour les développeurs* : activez **Débogage USB**.
3. Branchez un câble USB (données, pas seulement la charge) et acceptez l'autorisation sur l'écran.
4. Vérifiez la détection :

```powershell
adb devices
flutter devices
```

Utilisez la **deuxième colonne** de `flutter devices` (l'identifiant, par exemple `R5CR81ZKRFJ`) pour `-d`, et non le nom du modèle.

### 6.6 Joindre le back depuis le téléphone

Sur le téléphone, `localhost` désigne le téléphone lui-même. Deux solutions :

**Solution A (recommandée) : tunnel USB avec `adb reverse`**

```powershell
adb reverse tcp:8091 tcp:8091
adb reverse --list
```

L'application utilise alors `http://localhost:8091`. À refaire à chaque rebranchement du câble ou redémarrage d'`adb`.

**Solution B : via le Wi-Fi**

1. Récupérez l'adresse IPv4 du PC avec `ipconfig` (carte Wi-Fi, par exemple `192.168.1.157`).
2. Dans `application.properties` du back : `server.address=0.0.0.0`, puis redémarrez le back.
3. Ouvrez le port dans le pare-feu (PowerShell en administrateur) :

```powershell
New-NetFirewallRule -DisplayName "Spring Boot 8091" -Direction Inbound -Protocol TCP -LocalPort 8091 -Action Allow -Profile Any
```

4. Utilisez `http://192.168.1.157:8091` dans `config.dart`. Le PC et le téléphone doivent être sur le **même Wi-Fi**, et l'adresse peut changer (DHCP).

Test rapide : ouvrez l'adresse du back dans le navigateur du téléphone. Même une erreur 401 ou 404 de Spring prouve que la liaison fonctionne.

### 6.7 Lancer l'application sur le téléphone

Ordre recommandé :

1. Démarrer le back Spring Boot (port 8091).
2. `adb reverse tcp:8091 tcp:8091`
3. Depuis `front/` :

```powershell
flutter run -d <identifiant_du_telephone>
```

Le **premier build Gradle est long** (5 à 20 minutes selon la connexion et le PC) : ne l'interrompez pas. Les suivants prennent de quelques secondes à 2 minutes.

Touches utiles dans le terminal : `r` (hot reload), `R` (hot restart, nécessaire si `baseUrl` change), `q` (quitter).

### 6.8 Générer l'APK

```powershell
cd front
flutter build apk --release
```

Fichier produit : `front/build/app/outputs/flutter-apk/app-release.apk`.

Pour le Play Store : `flutter build appbundle`, avec une clé de signature (non configurée dans ce projet).

### 6.9 Particularités du mobile à connaître

- Les paquets propres au web (`dart:html`, `universal_html`) ne compilent pas sur Android.
- Le jeton est stocké avec `flutter_secure_storage`, qui fonctionne sur Android (Keystore) comme sur le web.
- Le **CORS ne concerne que le navigateur** : l'application Android n'en a pas besoin.

## 7. Back (Spring Boot)

Le back à jour se trouve sur la branche `feat/back`.

### 7.1 Technologies

| Élément | Version |
| --- | --- |
| Java | 25 |
| Spring Boot | 4.2.0 |
| Accès aux données | Spring Data JPA, Hibernate |
| Base de données | MariaDB 13.0.2 (Docker) |
| Validation | Bean Validation (`spring-boot-starter-validation`) |
| Documentation d'API | springdoc-openapi 3.2.0 |
| Outils | Lombok, Maven Wrapper |

### 7.2 Organisation du code

Le code est sous `back/src/main/java/com/jobserv/job/` :

| Package | Rôle |
| --- | --- |
| `controller` | Contrôleurs REST |
| `service` et `service/interfaces` | Interfaces de services et implémentations |
| `repository` | Dépôts Spring Data JPA |
| `entity` | Entités JPA |
| `dto` | Objets de validation des données entrantes |
| `view` | Vues Jackson (`@JsonView`) qui limitent les champs renvoyés |

### 7.3 Points d'accès

| Méthode | Chemin | Renvoie |
| --- | --- | --- |
| POST | `/api/user/login` | Connexion : renvoie un jeton (`token`, `accessToken` ou `jwt`) |
| GET | `/api/application` | Liste des candidatures |
| GET | `/api/application/{id}` | Détail d'une candidature, avec son statut |
| GET | `/api/company` | Liste des entreprises |
| GET | `/api/company/{id}` | Détail d'une entreprise, avec ses offres |
| GET | `/api/offer` | Liste des offres |
| GET | `/api/offer/{id}` | Détail d'une offre, avec son entreprise et sa candidature |
| GET | `/api/status` | Liste des statuts |
| GET | `/api/status/{id}` | Détail d'un statut, avec ses candidatures |
| GET | `/api/user/{id}` | Détail d'un utilisateur |

**[À VÉRIFIER]** Les points de création, modification et suppression ne sont pas listés ici : ajoutez-les s'ils existent sur votre branche.

Corps attendu par la connexion :

```json
{ "username": "email@exemple.fr", "password": "motdepasse" }
```

La documentation interactive est disponible sur `http://localhost:8091/swagger-ui.html` (description OpenAPI sur `/v3/api-docs`).

### 7.4 Configuration

Dans `back/src/main/resources/application.properties` : connexion MariaDB sur `localhost:3506`, base `db_jobserv`, utilisateur `root` / `root` **(développement local uniquement)**, port du serveur `8091`.

### 7.5 Lancer le back

```bash
cd back
docker compose up -d        # MariaDB + phpMyAdmin
./mvnw spring-boot:run      # sous Windows : mvnw.cmd spring-boot:run
```

Vérifiez dans la console la ligne `Tomcat started on port 8091`.

## 8. Connexion front ↔ back

L'adresse du back est centralisée dans un seul fichier, `front/lib/config.dart` :

```dart
// lib/config.dart
const String baseUrl = 'http://localhost:8091';

| Cible | Valeur de `baseUrl` |
| --- | --- |
| Web (navigateur du PC) | `http://localhost:8091` |
| Android + `adb reverse` | `http://localhost:8091` |
| Android + Wi-Fi | `http://<IP_DU_PC>:8091` |
| Émulateur Android | `http://10.0.2.2:8091` |

## 9. Sécurité

### 9.1 Côté front (branche `feat/securitefront`)

- **Authentification par jeton JWT** : `AuthService.login` envoie les identifiants à `POST /api/user/login` et extrait le jeton de la réponse.
- **Stockage sécurisé** : le jeton est conservé via `flutter_secure_storage` (et non en clair dans des préférences ou des variables globales).
- **Contrôle d'expiration** : `getToken()` décode la charge utile du JWT, lit `exp` et supprime automatiquement un jeton expiré (`logout`).
- **Gestion des erreurs** : message dédié pour 401/403 (identifiants incorrects), délai maximal de 10 secondes, messages explicites pour un serveur injoignable.
- **Déconnexion** : suppression du jeton stocké.
- Aucun secret n'est codé en dur dans le front.

### 9.2 Côté back

- Validation des données entrantes via Bean Validation dans les DTO.
- `.gitignore` excluant `.env`, les fichiers `*.pem` et le dossier de données de MariaDB.

### 9.3 Points d'attention

- **Mots de passe en clair** côté back : à remplacer par un hachage adaptatif (BCrypt). Spring Security est présent dans le `pom.xml` mais commenté **[À VÉRIFIER]**.
- **HTTP en clair** : `usesCleartextTraffic="true"` et `http://` ne sont acceptables qu'en développement. Prévoir HTTPS/TLS en production.
- **Identifiants de développement** (`root` / `root`) : à ne jamais utiliser en production.
- **CORS** : à configurer côté back pour le front web servi depuis une autre origine.
- **Swagger** : à désactiver ou protéger en production.
- **Autorisations** : vérifier côté back que chaque utilisateur n'accède qu'à ses propres données.
- Le jeton n'est pas encore envoyé sur toutes les requêtes (en-tête `Authorization: Bearer <jeton>`) **[À VÉRIFIER]**.

### 9.4 Sécurité des communications (prévu)

HTTPS terminé par nginx devant le front et le back, avec TLS, redirection du port 80 vers HTTPS et en-têtes de sécurité.

## 10. Déploiement

| Élément | État |
| --- | --- |
| Base MariaDB et phpMyAdmin en conteneurs | Fait (`back/compose.yaml`) |
| Front web en conteneur | Fait, en mode développement (`front/Dockerfile`) |
| APK Android | Génération manuelle (`flutter build apk --release`) |

**Déploiement prévu** : trois conteneurs.

1. **front** : nginx sert la version compilée de Flutter, termine le HTTPS et transmet `/api/` au back.
2. **back** : l'application Spring Boot, jamais exposée directement.
3. **db** : MariaDB avec un volume de données.

Les secrets viendraient d'un fichier `.env`, déjà ignoré par Git.

## 11. Qualité, maintenabilité, portabilité, scalabilité

- **Maintenabilité** : séparation en couches côté back, code front découpé en écrans, composants et services, URL du back centralisée dans `config.dart`, constantes de style communes, 15 tests côté front.
- **Portabilité** : une seule base de code Dart pour le web et Android, versions figées (Flutter, Java 25, Maven Wrapper), bases et outils en conteneurs.
- **Scalabilité** : le back ne garde aucun état de session (jeton JWT) et la base est un service séparé, ce qui permettrait plusieurs instances derrière un répartiteur de charge. Rien n'est mis en place ni mesuré à ce stade.

## 12. Organisation du travail

- Dépôt unique (monorepo) avec un dossier par partie. Un développeur sur le front, un sur le back.
- Une branche par fonctionnalité, fusionnée dans `develop` par pull request avec relecture croisée.
- Messages de commit du front : `feat/E<n>-US<nn>-Front : description`.
- Branches complémentaires : `feat/mobileVersion` (déclinaison Android) et `feat/securitefront` (authentification et sécurité du front).

Pour le front web, les branches se sont faites « en escalier » : chaque User Story naissait de la précédente. La branche E1-US01 (connexion et inscription) a été traitée en dernier et contenait l'ensemble du front. Cette décision a été prise car une seule personne travaillait sur le front, sans mettre en péril `develop` et `main`.

## 13. Dépannage

| Symptôme | Cause probable | Solution |
| --- | --- | --- |
| `VCRUNTIME140.dll` introuvable | Runtime Visual C++ absent | Installer *Visual C++ Redistributable x64* |
| `Package platforms not found` / `Package ndk not found` | Le `;` coupe l'argument sous PowerShell | Utiliser `/` : `"platforms/android-36"`, `"ndk/28.2.13676358"` |
| `Android sdkmanager did not install NDK` | Gradle ne sait pas l'installer seul | Installer le NDK à la main (section 6.2) |
| `Unable to locate Android SDK` | Dossier `platforms` vide ou SDK mal structuré | Vérifier `cmdline-tools\latest\bin` et refaire l'installation |
| `No supported devices found with name or id` | Nom du modèle utilisé à la place de l'identifiant | Utiliser la 2ᵉ colonne de `flutter devices` |
| Téléphone `unauthorized` | Débogage USB non accepté | Accepter la fenêtre sur le téléphone |
| « Impossible de joindre le serveur » | Tunnel absent, back arrêté, mauvais port | `adb reverse tcp:8091 tcp:8091`, vérifier le back et `baseUrl` |
| `Connection refused` | Rien n'écoute à cette adresse | Vérifier le port et `server.address` |
| `timed out` | Pare-feu ou mauvais réseau | Règle de pare-feu, même Wi-Fi, ou passer par `adb reverse` |
| Souligné rouge dans `AndroidManifest.xml` sous IntelliJ | Plugin Android absent (analyse de l'éditeur) | Sans conséquence sur le build ; ouvrir `front/` comme projet Flutter |
| Premier build très long | Téléchargements Gradle | Patienter ; exclure `.gradle` et le SDK de l'antivirus |

## 14. Ce qui n'est pas réalisé

### 14.1 Intégration continue et livraison

Fait : le workflow « Front CI » analyse, teste et compile le front web.

Non fait :

- Compilation de l'APK dans la CI.
- CI du back (compilation et tests avec une base MariaDB de test).
- Construction des images Docker dans la CI.
- Livraison et déploiement continus.

### 14.2 Pistes d'amélioration, par priorité

1. Générer le setup installable et éxécutable et le deployé sur playstore.
2. Transformer l'application mobile en version Iphone.
3. CI du back et de l'APK, construction des images dans la CI.
4. Tests : authentification et écrans côté front, tests d'API côté back.
5. Publication de l'application sur les plateformes de distribution (Google Play Store et Apple App Store), dans ses versions Android et iOS.
