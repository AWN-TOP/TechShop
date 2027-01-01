/// Produits de démonstration pour le catalogue AWN.
/// Sélection réelle de produits Amazon (noms, specs et visuels officiels).
/// Prix convertis approximativement en MAD.
class DemoProduct {
  final String category;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final int stock;
  final double? oldPrice;
  final String? badge;
  final Map<String, String> specs;

  const DemoProduct({
    required this.category,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.stock,
    this.oldPrice,
    this.badge,
    this.specs = const {},
  });
}

String _amazonImage(String asin) =>
    'https://m.media-amazon.com/images/P/$asin.01._SCLZZZZZZZ_.jpg';

const List<DemoProduct> demoProducts = [
  // Setup gamer
  DemoProduct(
    category: 'Setup gamer',
    name: 'Bureau Gamer AON 48" RGB LED avec étagère',
    description:
        'Bureau gaming 48 pouces avec plateau en fibre de carbone, bande LED RGB pilotable par télécommande, étagère surélevée pour écran, porte-gobelet et crochet casque.',
    price: 1499,
    imageUrl: 'https://m.media-amazon.com/images/P/B0G3QPNZPF.01._SCLZZZZZZZ_.jpg',
    stock: 6,
    oldPrice: 1799,
    badge: 'promo',
    specs: {
      'Marque': 'AON',
      'Dimensions': '48 pouces (122 cm)',
      'Surface': 'Fibre de carbone',
      'Éclairage': 'RGB LED + télécommande',
      'Extras': 'Étagère écran, porte-gobelet, crochet casque',
    },
  ),
  DemoProduct(
    category: 'Setup gamer',
    name: 'Casque Gamer HyperX Cloud Stinger',
    description:
        'Casque gaming filaire léger avec coussinets en mousse à mémoire de forme, micro antibruit pivotant et commande de volume intégrée.',
    price: 799,
    imageUrl: 'https://m.media-amazon.com/images/P/B01L2ZRYVE.01._SCLZZZZZZZ_.jpg',
    stock: 20,
    oldPrice: 899,
    badge: 'flash',
    specs: {
      'Marque': 'HyperX',
      'Connexion': 'Filaire 3,5 mm',
      'Coussinets': 'Mousse à mémoire de forme',
      'Micro': 'Antibruit, pivotant 90°',
      'Compatibilité': 'PC, PS4, PS5, Xbox, Switch, mobile',
    },
  ),

  // PC gamers
  DemoProduct(
    category: 'PC gamers',
    name: 'PC Gamer Skytech Nebula — i5-13400F / RTX 4060 / 16 Go / 1 To',
    description:
        'Tour gaming prête à jouer : Intel Core i5-13400F, carte graphique NVIDIA GeForce RTX 4060 8 Go, 16 Go de RAM DDR4 3200 et SSD NVMe de 1 To, dans un boîtier Nebula avec 4 ventilateurs RGB.',
    price: 11499,
    imageUrl: 'https://m.media-amazon.com/images/P/B0C9PNZJCF.01._SCLZZZZZZZ_.jpg',
    stock: 6,
    oldPrice: 12999,
    badge: 'promo',
    specs: {
      'Marque': 'Skytech Gaming',
      'Processeur': 'Intel Core i5-13400F (10 cœurs)',
      'Carte graphique': 'NVIDIA GeForce RTX 4060 8 Go GDDR6X',
      'RAM': '16 Go DDR4 3200 MHz',
      'Stockage': 'SSD NVMe 1 To',
      'Alimentation': '600 W Gold',
      'Système': 'Windows 11 Home 64 bits',
    },
  ),
  DemoProduct(
    category: 'PC gamers',
    name: 'PC Gamer Skytech Shadow — i7-13700F / RTX 4060 / 1 To',
    description:
        'Configuration haut de gamme avec processeur Intel Core i7-13700F, GeForce RTX 4060 8 Go, refroidissement liquide 360 mm AIO et boîtier Shadow en verre trempé.',
    price: 13999,
    imageUrl: 'https://m.media-amazon.com/images/P/B0C9PGC967.01._SCLZZZZZZZ_.jpg',
    stock: 4,
    specs: {
      'Marque': 'Skytech Gaming',
      'Processeur': 'Intel Core i7-13700F',
      'Carte graphique': 'NVIDIA GeForce RTX 4060 8 Go GDDR6X',
      'RAM': '16 Go DDR4 3200 MHz',
      'Stockage': 'SSD NVMe 1 To',
      'Refroidissement': 'Watercooling 360 mm AIO',
      'Système': 'Windows 11 Home',
    },
  ),
  DemoProduct(
    category: 'PC gamers',
    name: 'PC Gamer Skytech Crystal — Ryzen 7 5700 / RTX 5060 / 32 Go',
    description:
        'PC gaming Ryzen 7 5700 avec NVIDIA GeForce RTX 5060 8 Go GDDR7, 32 Go de RAM DDR4, SSD NVMe 1 To et boîtier Crystal en verre trempé triple vitrage.',
    price: 15999,
    imageUrl: 'https://m.media-amazon.com/images/P/B0G2RDTD1Y.01._SCLZZZZZZZ_.jpg',
    stock: 5,
    oldPrice: 17499,
    badge: 'flash',
    specs: {
      'Marque': 'Skytech Gaming',
      'Processeur': 'AMD Ryzen 7 5700',
      'Carte graphique': 'NVIDIA GeForce RTX 5060 8 Go GDDR7',
      'RAM': '32 Go DDR4 3200 MHz',
      'Stockage': 'SSD NVMe 1 To',
      'Alimentation': '650 W Gold',
      'Système': 'Windows 11 Home',
    },
  ),
  DemoProduct(
    category: 'PC gamers',
    name: 'PC Gamer Skytech Blaze 5 — Ryzen 7 9850X3D / RTX 5090 / 32 Go',
    description:
        'Station gaming extrême : AMD Ryzen 7 9850X3D, NVIDIA GeForce RTX 5090 32 Go GDDR7, 32 Go DDR5 6000 RGB, SSD Gen4 4 To et watercooling ARGB 360 mm.',
    price: 89999,
    imageUrl: 'https://m.media-amazon.com/images/P/B0HJ56769F.01._SCLZZZZZZZ_.jpg',
    stock: 2,
    specs: {
      'Marque': 'Skytech Gaming',
      'Processeur': 'AMD Ryzen 7 9850X3D',
      'Carte graphique': 'NVIDIA GeForce RTX 5090 32 Go GDDR7',
      'RAM': '32 Go DDR5 6000 RGB',
      'Stockage': 'SSD NVMe Gen4 4 To',
      'Alimentation': '1000 W Gold ATX 3',
      'Connectivité': 'Wi-Fi 7',
      'Système': 'Windows 11',
    },
  ),

  // PC portables
  DemoProduct(
    category: 'PC portables',
    name: 'Acer Nitro V 15 — i9-13900H / RTX 4060 / 16 Go / 512 Go',
    description:
        'PC portable gaming 15,6" FHD IPS 144 Hz avec Intel Core i9-13900H, NVIDIA GeForce RTX 4060 8 Go, 16 Go DDR5 et SSD 512 Go.',
    price: 14999,
    imageUrl: 'https://m.media-amazon.com/images/P/B0D8JXHZTH.01._SCLZZZZZZZ_.jpg',
    stock: 8,
    oldPrice: 16999,
    badge: 'flash',
    specs: {
      'Marque': 'Acer',
      'Écran': '15,6" FHD (1920 × 1080) IPS 144 Hz',
      'Processeur': 'Intel Core i9-13900H',
      'Carte graphique': 'NVIDIA GeForce RTX 4060 8 Go',
      'RAM': '16 Go DDR5',
      'Stockage': 'SSD 512 Go Gen 4',
      'Système': "Windows 11 Home",
    },
  ),
  DemoProduct(
    category: 'PC portables',
    name: 'Lenovo IdeaPad Slim 3 — Ryzen 3 7320U / 8 Go / 256 Go',
    description:
        'Portable léger 15,6" FHD au design gris arctique, processeur AMD Ryzen 3 7320U, 8 Go de mémoire et 256 Go de stockage SSD.',
    price: 5999,
    imageUrl: 'https://m.media-amazon.com/images/P/B0C3MNPB8P.01._SCLZZZZZZZ_.jpg',
    stock: 12,
    oldPrice: 6499,
    badge: 'promo',
    specs: {
      'Marque': 'Lenovo',
      'Écran': '15,6" FHD',
      'Processeur': 'AMD Ryzen 3 7320U',
      'RAM': '8 Go',
      'Stockage': 'SSD 256 Go',
      'Système': 'Windows 11',
      'Couleur': 'Gris arctique',
    },
  ),
  DemoProduct(
    category: 'PC portables',
    name: 'Lenovo IdeaPad 3 15" — Ryzen 5 5500U / 8 Go / 512 Go',
    description:
        'Ordinateur portable polyvalent avec écran 15,6", processeur AMD Ryzen 5 5500U, 8 Go de RAM DDR4 et SSD 512 Go.',
    price: 7499,
    imageUrl: 'https://m.media-amazon.com/images/P/B09BGB358R.01._SCLZZZZZZZ_.jpg',
    stock: 9,
    specs: {
      'Marque': 'Lenovo',
      'Écran': '15,6" HD+',
      'Processeur': 'AMD Ryzen 5 5500U',
      'RAM': '8 Go DDR4',
      'Stockage': 'SSD 512 Go',
      'Système': 'Windows 11',
    },
  ),

  // PC pro
  DemoProduct(
    category: 'PC pro',
    name: 'Lenovo ThinkPad E16 Gen 3 — Ultra 5 225U / 32 Go / 1 To',
    description:
        'Ordinateur professionnel 16" WUXGA avec Intel Core Ultra 5 225U et NPU intégré, 32 Go de RAM, SSD 1 To, Thunderbolt 4 et clavier rétroéclairé, sous Windows 11 Pro.',
    price: 16999,
    imageUrl: 'https://m.media-amazon.com/images/P/B0FVWJZQ14.01._SCLZZZZZZZ_.jpg',
    stock: 5,
    oldPrice: 18999,
    badge: 'promo',
    specs: {
      'Marque': 'Lenovo',
      'Écran': '16" WUXGA',
      'Processeur': 'Intel Core Ultra 5 225U',
      'RAM': '32 Go',
      'Stockage': 'SSD 1 To',
      'Connectique': 'Thunderbolt 4, Wi-Fi 6E',
      'Système': 'Windows 11 Pro',
      'Audio': 'Dolby Atmos',
    },
  ),

  // Composants
  DemoProduct(
    category: 'Composants',
    name: 'ASUS Dual GeForce RTX 4070 OC Edition 12 Go GDDR6X',
    description:
        'Carte graphique NVIDIA GeForce RTX 4070 overclockée en usine avec 12 Go de GDDR6X, DLSS 3, ray tracing et double ventilateur Axial-tech.',
    price: 9299,
    imageUrl: 'https://m.media-amazon.com/images/P/B0BZTF7LFK.01._SCLZZZZZZZ_.jpg',
    stock: 5,
    oldPrice: 9999,
    badge: 'flash',
    specs: {
      'GPU': 'NVIDIA GeForce RTX 4070',
      'Mémoire': '12 Go GDDR6X',
      'Fréquence boost': '2505 MHz (mode OC)',
      'Sorties': 'HDMI 2.1a, DisplayPort 1.4a',
      'Technologies': 'DLSS 3, ray tracing',
      'Garantie': '3 ans',
    },
  ),
  DemoProduct(
    category: 'Composants',
    name: 'GIGABYTE GeForce RTX 4070 WINDFORCE OC 12G',
    description:
        'RTX 4070 12 Go avec refroidissement WINDFORCE à 3 ventilateurs de 80 mm, Alternate Spinning et backplate métallique.',
    price: 8999,
    imageUrl: 'https://m.media-amazon.com/images/P/B0BZDYZ4V5.01._SCLZZZZZZZ_.jpg',
    stock: 6,
    specs: {
      'GPU': 'NVIDIA GeForce RTX 4070',
      'Mémoire': '12 Go GDDR6X 192-bit',
      'Refroidissement': 'WINDFORCE 3× 80 mm',
      'Fréquence boost': '2490 MHz',
      'Alimentation conseillée': '650 W',
      'Sorties': '3× DisplayPort 1.4a, HDMI 2.1a',
    },
  ),
  DemoProduct(
    category: 'Composants',
    name: 'CORSAIR Vengeance RGB DDR5 32 Go (2×16 Go) 6000 MHz',
    description:
        'Kit mémoire DDR5 32 Go (2×16 Go) pour gaming et création, avec éclairage RGB et compatibilité Intel XMP 3.0.',
    price: 1499,
    imageUrl: 'https://m.media-amazon.com/images/P/B0C4Y3DCL4.01._SCLZZZZZZZ_.jpg',
    stock: 14,
    oldPrice: 1699,
    badge: 'promo',
    specs: {
      'Capacité': '32 Go (2 × 16 Go)',
      'Type': 'DDR5 RGB',
      'Fréquence': '6000 MHz',
      'Profil': 'Intel XMP 3.0',
      'Couleur': 'Blanc',
    },
  ),
  DemoProduct(
    category: 'Composants',
    name: 'Samsung SSD 990 EVO 1 To NVMe M.2',
    description:
        'SSD interne NVMe 1 To au format M.2 2280, compatible PCIe 4.0 x4 et 5.0 x2, jusqu’à 5 000 Mo/s en lecture et 4 200 Mo/s en écriture.',
    price: 1299,
    imageUrl: 'https://m.media-amazon.com/images/P/B0CRCC9863.01._SCLZZZZZZZ_.jpg',
    stock: 18,
    oldPrice: 1399,
    badge: 'promo',
    specs: {
      'Marque': 'Samsung',
      'Capacité': '1 To',
      'Interface': 'PCIe Gen 4x4 / Gen 5x2',
      'Format': 'M.2 2280',
      'Lecture': 'Jusqu’à 5 000 Mo/s',
      'Écriture': 'Jusqu’à 4 200 Mo/s',
    },
  ),

  // Moniteurs
  DemoProduct(
    category: 'Moniteurs',
    name: 'ASUS TUF Gaming VG27AQ 27" QHD 165 Hz IPS',
    description:
        'Écran gaming 27" QHD (2560 × 1440) IPS 165 Hz, 1 ms MPRT, compatible G-SYNC, HDR10 et pied réglable en hauteur.',
    price: 3299,
    imageUrl: 'https://m.media-amazon.com/images/P/B07WQ4FXY9.01._SCLZZZZZZZ_.jpg',
    stock: 8,
    oldPrice: 3799,
    badge: 'promo',
    specs: {
      'Marque': 'ASUS TUF Gaming',
      'Taille': '27 pouces',
      'Résolution': 'QHD 2560 × 1440',
      'Dalle': 'IPS',
      'Fréquence': '165 Hz',
      'Temps de réponse': '1 ms MPRT',
      'HDR': 'HDR10',
      'Connectique': 'DisplayPort, HDMI',
    },
  ),
  DemoProduct(
    category: 'Moniteurs',
    name: 'HP OMEN 27q 27" QHD 165 Hz IPS FreeSync',
    description:
        'Moniteur gaming OMEN 27" QHD avec dalle IPS 99 % sRGB, 165 Hz, 1 ms et FreeSync Premium, pied réglable en hauteur, pivot et inclinaison.',
    price: 3499,
    imageUrl: 'https://m.media-amazon.com/images/P/B0C171KBM3.01._SCLZZZZZZZ_.jpg',
    stock: 6,
    specs: {
      'Marque': 'HP OMEN',
      'Taille': '27 pouces',
      'Résolution': 'QHD 2560 × 1440',
      'Dalle': 'IPS 99 % sRGB',
      'Fréquence': '165 Hz',
      'Synchronisation': 'AMD FreeSync Premium',
      'Luminosité': '400 nits',
    },
  ),
  DemoProduct(
    category: 'Moniteurs',
    name: 'GIGABYTE AORUS FI27Q-P 27" 165 Hz QHD',
    description:
        'Moniteur AORUS 27" QHD 165 Hz IPS, HDR, compatible G-SYNC, avec réduction active du bruit et DisplayPort 1.4 HBR3.',
    price: 3899,
    imageUrl: 'https://m.media-amazon.com/images/P/B07Z196K8Z.01._SCLZZZZZZZ_.jpg',
    stock: 4,
    specs: {
      'Marque': 'GIGABYTE AORUS',
      'Taille': '27 pouces',
      'Résolution': 'QHD 2560 × 1440',
      'Dalle': 'IPS',
      'Fréquence': '165 Hz',
      'Temps de réponse': '1 ms',
      'HDR': 'HDR',
      'Connectique': 'DisplayPort 1.4 HBR3, 2× HDMI 2.0',
    },
  ),
  DemoProduct(
    category: 'Moniteurs',
    name: 'GIGABYTE M27Q 27" 165 Hz QHD KVM',
    description:
        'Écran gaming 27" QHD SS IPS 165 Hz avec KVM intégré, 0,5 ms MPRT, FreeSync Premium et HDR Ready.',
    price: 2999,
    imageUrl: 'https://m.media-amazon.com/images/P/B08JWCHR5N.01._SCLZZZZZZZ_.jpg',
    stock: 7,
    oldPrice: 3399,
    badge: 'flash',
    specs: {
      'Marque': 'GIGABYTE',
      'Taille': '27 pouces',
      'Résolution': 'QHD 2560 × 1440',
      'Dalle': 'SS IPS',
      'Fréquence': '165 Hz',
      'Temps de réponse': '0,5 ms MPRT',
      'Synchronisation': 'FreeSync Premium',
      'Fonction': 'KVM intégré',
    },
  ),

  // Périphériques
  DemoProduct(
    category: 'Périphériques',
    name: 'Clavier Gamer Logitech G213 Prodigy RGB',
    description:
        'Clavier gaming filaire pleine taille avec rétroéclairage RGB sur 5 zones, repose-poignets intégré et touches résistantes aux éclaboussures.',
    price: 899,
    imageUrl: 'https://m.media-amazon.com/images/P/B07QGHK6Q8.01._SCLZZZZZZZ_.jpg',
    stock: 25,
    oldPrice: 999,
    badge: 'promo',
    specs: {
      'Marque': 'Logitech G',
      'Type': 'Clavier gaming filaire',
      'Rétroéclairage': 'RGB LIGHTSYNC 5 zones',
      'Touches': '104 touches, anti-ghosting',
      'Extras': 'Repose-poignets, touches multimédias',
      'Connexion': 'USB',
    },
  ),
  DemoProduct(
    category: 'Périphériques',
    name: 'Souris Gamer Logitech G502 HERO 25 600 DPI',
    description:
        'Souris gaming filaire avec capteur HERO 25K, 11 boutons programmables, poids ajustables et éclairage RGB LIGHTSYNC.',
    price: 699,
    imageUrl: 'https://m.media-amazon.com/images/P/B07GBZ4Q68.01._SCLZZZZZZZ_.jpg',
    stock: 30,
    specs: {
      'Marque': 'Logitech G',
      'Capteur': 'HERO 25K',
      'DPI': '200 à 25 600',
      'Boutons': '11 programmables',
      'Poids': 'Ajustable (5 × 3,6 g)',
      'Connexion': 'USB filaire',
    },
  ),
  DemoProduct(
    category: 'Périphériques',
    name: 'Souris Gamer Sans Fil Logitech G502 Lightspeed',
    description:
        'Souris gaming sans fil LIGHTSPEED 1 ms avec capteur HERO 25K, 11 boutons programmables, poids ajustables et jusqu’à 60 h d’autonomie.',
    price: 1199,
    imageUrl: 'https://m.media-amazon.com/images/P/B07L4BM851.01._SCLZZZZZZZ_.jpg',
    stock: 12,
    oldPrice: 1399,
    badge: 'flash',
    specs: {
      'Marque': 'Logitech G',
      'Connexion': 'Sans fil LIGHTSPEED 1 ms',
      'Capteur': 'HERO 25K',
      'DPI': '100 à 25 600',
      'Boutons': '11 programmables',
      'Autonomie': 'Jusqu’à 60 heures',
    },
  ),

  // Chaise&Bureau
  DemoProduct(
    category: 'Chaise&Bureau',
    name: 'Chaise Gamer Ergonomique UOCFYK avec repose-pieds',
    description:
        'Fauteuil gaming ergonomique avec assise à ressorts, soutien lombaire, repose-pieds rétractable, dossier inclinable de 90° à 135° et roulettes 360°.',
    price: 2499,
    imageUrl: 'https://m.media-amazon.com/images/P/B0DTTWZ9NN.01._SCLZZZZZZZ_.jpg',
    stock: 7,
    oldPrice: 2999,
    badge: 'flash',
    specs: {
      'Marque': 'UOCFYK',
      'Assise': 'Ressorts + mousse haute densité',
      'Inclinaison': '90° à 135°',
      'Maintien': 'Soutien lombaire + repose-pieds',
      'Charge max': '125 kg (275 lb)',
      'Base': 'Métal, roulettes 360°',
    },
  ),

  // Bundles
  DemoProduct(
    category: 'Bundles',
    name: 'Pack Logitech MK270 — Clavier + souris sans fil',
    description:
        'Ensemble clavier pleine taille et souris compacte sans fil 2,4 GHz, avec récepteur nano USB, touches multimédias et longue autonomie.',
    price: 499,
    imageUrl: 'https://m.media-amazon.com/images/P/B079JLY5M5.01._SCLZZZZZZZ_.jpg',
    stock: 20,
    oldPrice: 599,
    badge: 'promo',
    specs: {
      'Marque': 'Logitech',
      'Connexion': 'Sans fil 2,4 GHz (récepteur nano USB)',
      'Composition': 'Clavier pleine taille + souris',
      'Autonomie': '24 mois (clavier), 12 mois (souris)',
      'Extras': '8 touches multimédias, souris compacte',
    },
  ),
  DemoProduct(
    category: 'Bundles',
    name: 'Pack Logitech MK345 — Clavier + souris sans fil confort',
    description:
        'Combo sans fil avec clavier pleine taille, repose-poignets généreux et souris ergonomique pour droitiers. Jusqu’à 3 ans d’autonomie clavier.',
    price: 699,
    imageUrl: 'https://m.media-amazon.com/images/P/B00QXT5T3U.01._SCLZZZZZZZ_.jpg',
    stock: 15,
    specs: {
      'Marque': 'Logitech',
      'Connexion': 'Sans fil 2,4 GHz',
      'Composition': 'Clavier + souris',
      'Autonomie': '3 ans (clavier), 18 mois (souris)',
      'Confort': 'Repose-poignets + souris moulée',
    },
  ),
  DemoProduct(
    category: 'Bundles',
    name: 'Pack Logitech MK470 Slim — Combo sans fil ultra-fin',
    description:
        'Combo clavier et souris sans fil design slim et silencieux, avec touches de raccourcis et récepteur USB unique.',
    price: 899,
    imageUrl: 'https://m.media-amazon.com/images/P/B07VD4Q84X.01._SCLZZZZZZZ_.jpg',
    stock: 10,
    oldPrice: 999,
    badge: 'promo',
    specs: {
      'Marque': 'Logitech',
      'Connexion': 'Sans fil 2,4 GHz',
      'Composition': 'Clavier slim + souris',
      'Design': 'Compact, silencieux',
      'Coloris': 'Graphite',
    },
  ),
];

String demoImage(String asin) => _amazonImage(asin);
