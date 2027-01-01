import 'package:material_ui/material_ui.dart';

class StoreLocation {
  final String city;
  final String mall;
  final String phone;
  const StoreLocation(this.city, this.mall, this.phone);
}

const List<StoreLocation> storeLocations = [
  StoreLocation('Casablanca', '2 Mars', '0522 22 47 56'),
  StoreLocation('Rabat', 'Agdal', '0537 77 93 42'),
  StoreLocation('Marrakech', 'Massar', '0524 33 66 76'),
  StoreLocation('Agadir', 'Dakhla', '0528 22 97 37'),
  StoreLocation('Tanger', 'City Mall', '0539 94 35 33'),
  StoreLocation('Marrakech', 'Charaf', '0524 305 467'),
];

class ServiceItem {
  final String id;
  final String name;
  final String description;
  final String price;
  final IconData icon;
  final double fromPrice;

  const ServiceItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    required this.fromPrice,
  });
}

const List<ServiceItem> serviceItems = [
  ServiceItem(
    id: 'diagnostic',
    name: 'Diagnostic',
    description:
        'Analyse complète de votre appareil (matériel et logiciel) pour identifier la panne et proposer une solution adaptée.',
    price: 'À partir de 150 MAD',
    icon: Icons.troubleshoot,
    fromPrice: 150,
  ),
  ServiceItem(
    id: 'reparation',
    name: 'Réparation',
    description:
        'Réparation de pannes matérielles : écran, clavier, alimentation, carte mère, connectique et plus encore.',
    price: 'À partir de 299 MAD',
    icon: Icons.build_outlined,
    fromPrice: 299,
  ),
  ServiceItem(
    id: 'nettoyage',
    name: 'Nettoyage',
    description:
        'Nettoyage interne complet, changement de pâte thermique et optimisation des performances de votre PC.',
    price: '249 MAD',
    icon: Icons.cleaning_services_outlined,
    fromPrice: 249,
  ),
  ServiceItem(
    id: 'upgrade',
    name: 'Upgrade matériel',
    description:
        'Ajout ou remplacement de composants : mémoire RAM, SSD, carte graphique, alimentation...',
    price: 'À partir de 399 MAD',
    icon: Icons.upgrade,
    fromPrice: 399,
  ),
  ServiceItem(
    id: 'montage',
    name: 'Montage PC',
    description:
        'Assemblage complet de votre PC sur mesure, installation du système et tests de stabilité.',
    price: '299 MAD',
    icon: Icons.computer_outlined,
    fromPrice: 299,
  ),
];
