# TechShop — Application E-commerce Flutter

Application mobile e-commerce développée avec **Flutter / Dart**, **Firebase Authentication** et **Cloud Firestore**.

## Fonctionnalités

- **Authentification** : inscription, connexion, déconnexion, modification du profil (Firebase Authentication)
- **Catalogue** : affichage des produits, recherche, filtrage par catégorie
- **Fiche produit** : détail, stock, choix de la quantité
- **Panier** : ajout / suppression, modification des quantités, total calculé
- **Commandes** : validation de la commande et historique par utilisateur
- **Administration** : CRUD produits et catégories, suivi des commandes avec changement de statut

## Technologies

| Couche | Technologie |
|---|---|
| Application | Flutter / Dart |
| Authentification | Firebase Authentication (email / mot de passe) |
| Base de données | Cloud Firestore |
| État | Provider |
| Navigation | go_router |

## Architecture

```
lib/
├── app.dart                  # Routeur et thème
├── main.dart                 # Initialisation Firebase
├── firebase_options.dart     # Configuration Firebase (générée par FlutterFire)
├── core/
│   └── theme.dart            # Thème Material 3
├── shared/
│   └── home_shell.dart       # Barre de navigation principale
└── features/
    ├── auth/                 # AuthProvider + écrans connexion / inscription
    ├── catalog/              # Modèles Product / ProductCategory, service, écrans
    ├── cart/                 # CartProvider + écran panier
    ├── orders/               # Modèle Order, service, écran commandes
    ├── profile/              # Écran profil
    └── admin/                # Administration (produits, catégories, commandes)
```

### Modèle de données Firestore

- `users/{uid}` : `name`, `email`, `role` (`client` ou `admin`)
- `categories/{id}` : `name`
- `products/{id}` : `name`, `description`, `price`, `categoryId`, `imageUrl`, `stock`
- `carts/{uid}` : `items` (liste de produits + quantités)
- `orders/{id}` : `userId`, `userName`, `items`, `total`, `status`, `createdAt`

## Installation

### 1. Prérequis

- Flutter SDK (stable)
- Un projet Firebase avec **Authentication (Email/Mot de passe)** et **Cloud Firestore** activés

### 2. Cloner et installer les dépendances

```bash
git clone <URL_DU_REPOSITORY>
cd tech_shop
flutter pub get
```

### 3. Configurer Firebase

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Cette commande génère `lib/firebase_options.dart` (et `android/app/google-services.json` pour Android).
Sans cette étape, l'application affiche un écran expliquant la configuration à effectuer.

### 4. Déployer les règles de sécurité Firestore

Copier le contenu de `firestore.rules` dans **Firestore Database → Règles** de la console Firebase.

### 5. Créer un compte administrateur

1. Créer un compte via l'application (rôle `client` par défaut).
2. Dans la console Firestore, ouvrir `users/{uid}` et passer `role` à `admin`.
3. L'onglet **Admin** apparaît dans la navigation.

### 6. Lancer l'application

```bash
flutter run
```

## Rôles

| Rôle | Accès |
|---|---|
| Client | Catalogue, panier, commandes, profil |
| Admin | Tout le client + gestion des produits, catégories et commandes |
