import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/settings_provider.dart';
import 'awn_logo.dart';

class StoreFooter extends StatefulWidget {
  const StoreFooter({super.key});

  @override
  State<StoreFooter> createState() => _StoreFooterState();
}

class _StoreFooterState extends State<StoreFooter> {
  final _newsletterCtrl = TextEditingController();

  @override
  void dispose() {
    _newsletterCtrl.dispose();
    super.dispose();
  }

  void _subscribe() {
    FocusScope.of(context).unfocus();
    if (_newsletterCtrl.text.trim().isEmpty) return;
    _newsletterCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Merci ! Vous êtes inscrit à la newsletter.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsProvider>().isDark;
    final bg = isDark ? const Color(0xFF0B0B10) : const Color(0xFF16161E);
    const light = Color(0xFFCCCCCC);
    const dim = Color(0xFF8A8A99);
    const accent = primaryColor;

    return Container(
      color: bg,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
          defaultPadding, defaultPadding * 1.5, defaultPadding, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Marque + adresses
          const Center(child: AwnLogo(size: 36, onDark: true)),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              '117 Avenue du 2 Mars, Casablanca\n'
              'RDC Magasin 08, Angle Avenue Atlas et Rue Tansift, Agdal, Rabat\n'
              '0522 22 47 56  /  0537 77 93 42  /  0524 33 66 75\n'
              'contact@awn.ma',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: light, fontSize: 11.5, height: 1.6),
            ),
          ),
          const SizedBox(height: defaultPadding),
          Divider(color: Colors.white12),
          // Liens de service
          _FooterRow('Service client', '0524 33 66 75'),
          _FooterRow('Service technique', '0524 33 66 54'),
          _FooterRow('Facturation', '0524 20 06 40'),
          _FooterRow('Magasin Massar', '0524 33 66 76'),
          _FooterRow('Magasin Charaf', '0524 30 54 67'),
          _FooterRow('Magasin Rabat', '0537 77 93 42'),
          const SizedBox(height: defaultPadding),
          Divider(color: Colors.white12),
          // Paiement sécurisé
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, color: light, size: 15),
              SizedBox(width: 6),
              Text('PAIEMENT SÉCURISÉ',
                  style: TextStyle(
                      color: light,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5)),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PayBadge('assets/payments/cmi.png', width: 42, height: 24),
              SizedBox(width: 10),
              _PayBadge('assets/payments/visa.png', width: 38, height: 24),
              SizedBox(width: 10),
              _PayBadge('assets/payments/mastercard.png', width: 42, height: 24),
            ],
          ),
          const SizedBox(height: defaultPadding),
          Divider(color: Colors.white12),
          // Colonnes de liens
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _LinkColumn(
                  title: 'Informations',
                  links: const [
                    'Livraisons et retours',
                    'Garantie satisfaction',
                    'Paiement sécurisé',
                    'Crédit gratuit 0 %',
                    'Demande de retour',
                    'Plan du site',
                  ],
                  onTap: _showSoon,
                ),
              ),
              Expanded(
                child: _LinkColumn(
                  title: 'Nos produits',
                  links: const [
                    'Promotions',
                    'Nouveautés',
                    'Meilleures ventes',
                    'Liste des marques',
                  ],
                  onTap: _showSoon,
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding),
          // Newsletter
          const Center(
            child: Text('Newsletter',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Inscrivez-vous à notre newsletter pour recevoir des offres exclusives',
              textAlign: TextAlign.center,
              style: TextStyle(color: dim, fontSize: 11),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newsletterCtrl,
                  keyboardType: TextInputType.emailAddress,
                  onSubmitted: (_) => _subscribe(),
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Votre adresse e-mail',
                    hintStyle:
                        const TextStyle(color: dim, fontSize: 12),
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          defaultBorderRadius * 0.6),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          defaultBorderRadius * 0.6),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                          defaultBorderRadius * 0.6),
                      borderSide: const BorderSide(color: accent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: _subscribe,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  backgroundColor: accent,
                ),
                child: const Text('OK',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding),
          // Réseaux sociaux
          const Center(
            child: Text('Suivez-nous',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _SocialIcon(Icons.facebook),
              _SocialIcon(Icons.camera_alt_outlined),
              _SocialIcon(Icons.play_circle_outline),
              _SocialIcon(Icons.integration_instructions_outlined),
              _SocialIcon(Icons.work_outline),
            ],
          ),
          const SizedBox(height: defaultPadding * 1.5),
          // Points forts
          const _HighlightCard(
            icon: Icons.flash_on,
            title: 'Livraison',
            text: 'Votre commande est préparée et livrée chez vous.',
          ),
          const SizedBox(height: 8),
          const _HighlightCard(
            icon: Icons.sentiment_satisfied_alt,
            title: 'Paiement',
            text: 'Les moyens de paiement proposés sont totalement sécurisés.',
          ),
          const SizedBox(height: 8),
          const _HighlightCard(
            icon: Icons.thumb_up_alt_outlined,
            title: 'Satisfaction',
            text: 'Nous sommes toujours là pour que vous soyez satisfait de vos achats.',
          ),
          const SizedBox(height: 8),
          const _HighlightCard(
            icon: Icons.support_agent,
            title: 'Service client',
            text:
                'Nous sommes à votre disposition du Lundi au Samedi de 10h à 19h.',
          ),
          const SizedBox(height: defaultPadding),
          const Center(
            child: Text('© 2027 AWN S.A.R.L',
                style: TextStyle(color: dim, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  void _showSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Bientôt disponible'),
          duration: Duration(milliseconds: 1200)),
    );
  }
}

class _FooterRow extends StatelessWidget {
  final String label;
  final String value;
  const _FooterRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(color: Color(0xFFCCCCCC), fontSize: 12)),
          ),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _PayBadge extends StatelessWidget {
  final String asset;
  final double width;
  final double height;
  const _PayBadge(this.asset, {required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Image.asset(
        asset,
        width: width,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _LinkColumn extends StatelessWidget {
  final String title;
  final List<String> links;
  final VoidCallback onTap;
  const _LinkColumn({
    required this.title,
    required this.links,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final l in links)
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(l,
                  style: const TextStyle(color: Color(0xFFCCCCCC), fontSize: 12)),
            ),
          ),
      ],
    );
  }
}

class _SocialIcon extends StatelessWidget {
  final IconData icon;
  const _SocialIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.white, size: 19),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const _HighlightCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(defaultBorderRadius),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16161E))),
                const SizedBox(height: 2),
                Text(text,
                    style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF737378),
                        height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
