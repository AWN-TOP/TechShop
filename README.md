# AWN — Application E-commerce Flutter

Boutique tech **AWN** développée avec **Flutter / Dart**, **Firebase Authentication** et **Cloud Firestore**.

- Dépôt : https://github.com/AWN-TOP/TechShop
- Application en ligne : https://techshop-c9812.web.app

## Fonctionnalités

- **Authentification** : inscription, connexion, déconnexion, modification du profil (Firebase Authentication)
- **Interface** : thèmes sombre / clair, français / anglais / arabe (RTL), animations (`flutter_animate`)
- **Catalogue** : logo AWN, recherche avec debounce, filtres, carrousel, ventes flash / promotions, menu catégories
- **Fiche produit** : galerie d'images, caractéristiques, stock, produits similaires, avis clients avec note moyenne
- **Favoris** : cœur sur chaque produit, stockage local (`SharedPreferences`) synchronisé par utilisateur dans Firestore
- **Panier** : quantités, suppression, sous-total, code promo `AWN10` (−10 %)
- **Commande** : page de paiement (nom, téléphone, adresse, ville), paiement CMI à la livraison, historique des commandes
- **Services** : diagnostic, réparation, nettoyage, upgrade, montage PC avec formulaire de réservation
- **Configurateur PC** : choix des composants avec dépendances et ajout au panier
- **Contact** : formulaire, magasins et coordonnées
- **Administration** : CRUD produits / catégories, upload d'images, badges et anciens prix, spécifications, mise en avant Vente Flash, gestion des commandes (statuts, livraison, paiement), statistiques

## Technologies

| Couche | Technologie |
|---|---|
| Application | Flutter / Dart |
| Authentification | Firebase Authentication (email / mot de passe) |
| Base de données | Cloud Firestore |
| État | Provider |
| Navigation | go_router |
| Animations | flutter_animate |
| Images | cached_network_image, image_picker, flutter_svg |
| Préférences locales | shared_preferences |
| Hébergement | Firebase Hosting |

## Architecture

```
lib/
├── app.dart                       # Routeur et thème
├── main.dart                      # Initialisation Firebase + providers
├── firebase_options.dart          # Configuration Firebase (générée par FlutterFire)
├── core/                          # Thème, palette, traductions, préférences
├── shared/
│   ├── home_shell.dart            # Barre de navigation principale
│   └── widgets/                   # Cartes produit, carrousel, footer, logo AWN, etc.
└── features/
    ├── auth/                      # AuthProvider + écrans connexion / inscription
    ├── catalog/                   # Modèles Product / ProductCategory, services, catalogue, produit, avis
    ├── wishlist/                  # WishlistProvider + écran favoris
    ├── cart/                      # CartProvider + écran panier
    ├── checkout/                  # Page de finalisation de commande
    ├── orders/                    # Modèle Order, service, écran commandes
    ├── configurator/              # Configurateur PC
    ├── services/                  # Services et réservation
    ├── contact/                   # Page contact
    ├── profile/                   # Écran profil
    └── admin/                     # Administration (produits, catégories, commandes, stats)
```

### Modèle de données Firestore

- `users/{uid}` : `name`, `email`, `role` (`client` ou `admin`)
- `categories/{id}` : `name`
- `products/{id}` : `name`, `description`, `price`, `oldPrice`, `badge`, `categoryId`, `imageUrl`, `images` (max 4), `specs`, `stock`
- `carts/{uid}` : `items` (liste de produits + quantités), `updatedAt`
- `wishlists/{uid}` : `productIds`, `updatedAt`
- `reviews/{productId}_{userId}` : `productId`, `userId`, `userName`, `rating`, `comment`, `createdAt`, `updatedAt`
- `orders/{id}` : `userId`, `userName`, `items`, `total`, `status`, `address`, `phone`, `city`, `paymentMethod`, `promoCode`, `discount`, `createdAt`

> Les images produit uploadées depuis l'admin sont compressées et stockées en data URI base64 dans le document produit (pas de Firebase Storage requis).

## Installation

### 1. Prérequis

- Flutter SDK (stable)
- Un projet Firebase avec **Authentication (Email/Mot de passe)** et **Cloud Firestore** activés

### 2. Cloner et installer les dépendances

```bash
git clone https://github.com/AWN-TOP/TechShop.git
cd TechShop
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

```bash
firebase deploy --only firestore:rules --project techshop-c9812
```

Ou copier le contenu de `firestore.rules` dans **Firestore Database → Règles** de la console Firebase.

### 5. Créer un compte administrateur

1. Créer un compte via l'application (rôle `client` par défaut).
2. Dans la console Firestore, ouvrir `users/{uid}` et passer `role` à `admin`.
3. L'onglet **Admin** apparaît dans la navigation.

### 6. Lancer l'application

```bash
flutter run
```

### 7. Déployer sur Firebase Hosting

```bash
flutter build web --release
firebase deploy --only hosting --project techshop-c9812
```

## Rôles

| Rôle | Accès |
|---|---|
| Client | Catalogue, favoris, panier, commande, avis, commandes, profil |
| Admin | Tout le client + gestion des produits, catégories, commandes et statistiques |

## Sécurité

- Le dépôt est **public** : ne jamais committer de mot de passe, jeton d'API privé, clé de compte de service ni fichier `.env`.
- Les clés `apiKey` de `lib/firebase_options.dart` et `android/app/google-services.json` sont des identifiants **publics** propres aux applications Firebase (il est normal qu'elles soient visibles sur le web) ; la sécurité repose sur les **règles Firestore** dans `firestore.rules`.
- Les règles Firestore imposent : lecture/écriture du panier et des favoris uniquement par leur propriétaire, création de commande uniquement pour soi avec le statut initial, lecture des commandes par leur auteur ou un admin, écriture du catalogue et changement de statut réservés aux admins, avis modifiables uniquement par leur auteur, rôle `admin` non modifiable par un client.
- Avant toute publication, vérifier que les règles sont déployées et que le test mode Firestore n'est pas resté actif.
