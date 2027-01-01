/// Produits de démonstration pour remplir le catalogue AWN.
/// Images Unsplash (libres d'utilisation). Prix en MAD.
class DemoProduct {
  final String category;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final int stock;
  final double? oldPrice;
  final String? badge;

  const DemoProduct({
    required this.category,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.stock,
    this.oldPrice,
    this.badge,
  });
}

const List<DemoProduct> demoProducts = [
  // Setup gamer
  DemoProduct(
    category: 'Setup gamer',
    name: 'Setup Gamer RGB Complet',
    description:
        'Configuration gaming complète : PC RGB, écran incurvé, clavier mécanique, souris et tapis XXL. Prêt à jouer.',
    price: 12999,
    imageUrl: 'https://images.unsplash.com/photo-1593640408182-31c70c8268f5?w=600',
    stock: 5,
    oldPrice: 14999,
    badge: 'promo',
  ),
  DemoProduct(
    category: 'Setup gamer',
    name: 'Setup Gamer Streamer Pro',
    description:
        'Setup orienté streaming : double écran, micro à condensateur, ring light et PC haute performance.',
    price: 18999,
    imageUrl: 'https://images.unsplash.com/photo-1547394765-185e1e68f34e?w=600',
    stock: 3,
  ),
  // PC gamers
  DemoProduct(
    category: 'PC gamers',
    name: 'PC Gamer RTX 4070',
    description:
        'Tour gaming avec carte graphique RTX 4070, 32 Go de RAM DDR5 et SSD NVMe 1 To. Idéal pour le 1440p.',
    price: 15499,
    imageUrl: 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=600',
    stock: 8,
    oldPrice: 17999,
    badge: 'promo',
  ),
  DemoProduct(
    category: 'PC gamers',
    name: 'PC Gamer Ryzen 7 Édition',
    description:
        'Processeur Ryzen 7, refroidissement liquide RGB et boîtier vitré. Silencieux et puissant.',
    price: 11999,
    imageUrl: 'https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=600',
    stock: 6,
  ),
  // PC portables
  DemoProduct(
    category: 'PC portables',
    name: 'Laptop Gamer 15" RTX 4060',
    description:
        'PC portable gaming 15,6" 144 Hz, RTX 4060, 16 Go RAM, SSD 512 Go. Pour jouer partout.',
    price: 13499,
    imageUrl: 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=600',
    stock: 10,
    oldPrice: 14999,
    badge: 'flash',
  ),
  DemoProduct(
    category: 'PC portables',
    name: 'Ultrabook 14" Léger',
    description:
        'Ultrabook 14" Full HD, processeur dernière génération, autonomie 12 h, châssis aluminium.',
    price: 8999,
    imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600',
    stock: 12,
    oldPrice: 9999,
    badge: 'promo',
  ),
  // PC pro
  DemoProduct(
    category: 'PC pro',
    name: 'Station de Travail Pro',
    description:
        'Station de travail pour la CAO et le montage vidéo : Xeon, 64 Go RAM ECC, Quadro.',
    price: 24999,
    imageUrl: 'https://images.unsplash.com/photo-1593640495253-23196b27a87f?w=600',
    stock: 4,
  ),
  DemoProduct(
    category: 'PC pro',
    name: 'Mini PC Bureau',
    description:
        'Mini PC compact pour la bureautique : silencieux, faible consommation, double sortie écran.',
    price: 4499,
    imageUrl: 'https://images.unsplash.com/photo-1591405351990-4726e331f141?w=600',
    stock: 15,
  ),
  // Composants
  DemoProduct(
    category: 'Composants',
    name: 'Carte Graphique RTX 4070 Ti',
    description:
        'GPU haut de gamme 12 Go GDDR6X, ray tracing et DLSS 3. Pour une expérience gaming ultime.',
    price: 8999,
    imageUrl: 'https://images.unsplash.com/photo-1591488320449-011701bb6704?w=600',
    stock: 7,
    oldPrice: 9999,
    badge: 'flash',
  ),
  DemoProduct(
    category: 'Composants',
    name: 'Kit RAM DDR5 32 Go RGB',
    description:
        'Kit mémoire DDR5 6000 MHz (2×16 Go) avec éclairage RGB synchronisable.',
    price: 1499,
    imageUrl: 'https://images.unsplash.com/photo-1541029071515-84cc54f84dc5?w=600',
    stock: 20,
  ),
  // Moniteurs
  DemoProduct(
    category: 'Moniteurs',
    name: 'Écran Incurvé 27" 165 Hz',
    description:
        'Moniteur gaming incurvé 27" QHD, 165 Hz, 1 ms, FreeSync. Immersion totale.',
    price: 3299,
    imageUrl: 'https://images.unsplash.com/photo-1547082299-de196ea013d6?w=600',
    stock: 9,
    oldPrice: 3899,
    badge: 'promo',
  ),
  DemoProduct(
    category: 'Moniteurs',
    name: 'Écran 34" UltraWide',
    description:
        'Moniteur ultra-large 34" UWQHD, idéal pour le multitâche et la productivité.',
    price: 5499,
    imageUrl: 'https://images.unsplash.com/photo-1585792180666-f7347c490ee2?w=600',
    stock: 5,
    oldPrice: 6299,
    badge: 'promo',
  ),
  // Périphériques
  DemoProduct(
    category: 'Périphériques',
    name: 'Clavier Mécanique RGB',
    description:
        'Clavier mécanique switches rouges, rétroéclairage RGB par touche, repose-poignet inclus.',
    price: 899,
    imageUrl: 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=600',
    stock: 25,
    oldPrice: 1099,
    badge: 'promo',
  ),
  DemoProduct(
    category: 'Périphériques',
    name: 'Souris Gamer 16000 DPI',
    description:
        'Souris gaming filaire, capteur 16000 DPI, 8 boutons programmables, RGB.',
    price: 499,
    imageUrl: 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=600',
    stock: 30,
  ),
  // Chaise&Bureau
  DemoProduct(
    category: 'Chaise&Bureau',
    name: 'Chaise Gamer Ergonomique',
    description:
        'Fauteuil gaming avec soutien lombaire, appuie-tête, accoudoirs 4D et inclinaison 180°.',
    price: 2499,
    imageUrl: 'https://images.unsplash.com/photo-1598550476439-6847785fcea6?w=600',
    stock: 11,
    oldPrice: 2999,
    badge: 'flash',
  ),
  DemoProduct(
    category: 'Chaise&Bureau',
    name: 'Bureau Gaming Réglable',
    description:
        'Bureau gaming avec plateau en fibre de carbone, passe-câbles et support casque.',
    price: 1999,
    imageUrl: 'https://images.unsplash.com/photo-1595079676339-1534801ad6cf?w=600',
    stock: 7,
  ),
  // Bundles
  DemoProduct(
    category: 'Bundles',
    name: 'Pack Clavier + Souris + Tapis',
    description:
        'Bundle périphériques RGB : clavier mécanique, souris gamer et grand tapis de souris.',
    price: 1299,
    imageUrl: 'https://images.unsplash.com/photo-1618384887929-16ec33fab9ef?w=600',
    stock: 18,
    oldPrice: 1599,
    badge: 'promo',
  ),
  DemoProduct(
    category: 'Bundles',
    name: 'Pack Streaming Complet',
    description:
        'Bundle streamer : webcam 1080p, micro USB à condensateur et bras articulé.',
    price: 1799,
    imageUrl: 'https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=600',
    stock: 8,
    oldPrice: 2199,
    badge: 'flash',
  ),
];
