# AWN — Boutique tech Flutter

Application e-commerce développée avec **Flutter**, **Firebase Authentication** et **Cloud Firestore**.

- Dépôt : https://github.com/AWN-TOP/TechShop
- Application en ligne : https://techshop-c9812.web.app

## Fonctionnalités

- **Authentification** : inscription, connexion, profil, rôles client / admin
- **Interface** : thèmes sombre et clair, FR / EN / AR, animations
- **Catalogue** : recherche, catégories, carrousel, promotions et ventes flash
- **Produit** : galerie, caractéristiques, stock, produits similaires, avis et note moyenne
- **Favoris** : synchronisés par utilisateur
- **Panier** : quantités, suppression, code promo `AWN10` (−10 %)
- **Commande** : livraison, paiement CMI à la livraison, historique
- **Services** : diagnostic, réparation, nettoyage, upgrade, montage PC, prise de rendez-vous
- **Configurateur PC** : choix des composants et ajout au panier
- **Administration** : produits, images, catégories, commandes, statistiques

## Technologies

| Couche | Technologie |
|---|---|
| Application | Flutter / Dart |
| Authentification | Firebase Authentication |
| Base de données | Cloud Firestore |
| État | Provider |
| Navigation | go_router |
| Animations | flutter_animate |
| Hébergement | Firebase Hosting |

## Installation

```bash
git clone https://github.com/AWN-TOP/TechShop.git
cd TechShop
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure
flutter run
```

Pour donner le rôle admin à un compte : créer un compte dans l'application, puis passer `role` à `admin` dans `users/{uid}` sur la console Firestore.

## Déploiement

```bash
flutter build web --release
firebase deploy --only hosting --project techshop-c9812
```

## Structure

```
lib/
├── app.dart            # Routeur et thème
├── main.dart           # Initialisation Firebase
├── core/               # Thème, palette, traductions, préférences
├── shared/             # Widgets communs et navigation
└── features/           # auth, catalog, wishlist, cart, checkout, orders,
                        # configurator, services, contact, profile, admin
```

## Sécurité

Ne jamais committer de secrets (mots de passe, clés privées, fichiers `.env`). Les accès aux données sont contrôlés par les règles Firestore dans `firestore.rules`.
