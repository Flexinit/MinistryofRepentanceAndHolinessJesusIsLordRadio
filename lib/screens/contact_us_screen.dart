import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
//import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../widgets/player_background.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  final String email = "repentoffice@gmail.com";
  final String phone = "+254715276091";
  final String whatsapp = "254712345678"; // no +

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception("Could not launch $url");
    }
  }

  void _email() => _launch("mailto:$email");
  void _call() => _launch("tel:$phone");
  void _whatsapp() =>
      _launch("https://wa.me/$whatsapp?text=Hello, I need help");

  Widget _contactTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: AppColors.whiteOpacity10,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 20,
            spreadRadius: 1,
          )
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.15),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Arial',
            fontWeight: FontWeight.bold,
            color: AppColors.white,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontFamily: 'Arial',
            fontWeight: FontWeight.bold,
            color: Colors.white.withOpacity(0.7),
            fontSize: 13,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios,
            size: 16, color: AppColors.gold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0D0821),
      body: Stack(
        children: [
          const PlayerBackground(),

          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context, l10n),

                const SizedBox(height: 30),

                /// HEADER
                Text(
                  l10n.getInTouch,
                  style: const TextStyle(
                    fontFamily: 'Arial',
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: AppColors.gold,
                  ),
                ),

                const SizedBox(height: 10),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    l10n.prayerAndCounselling,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                /// CONTACT OPTIONS
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _contactTile(
                        icon: Icons.email_outlined,
                        title: l10n.emailUs,
                        subtitle: email,
                        onTap: _email,
                        color: Colors.blueAccent,
                      ),

                      _contactTile(
                        icon: Icons.phone,
                        title: l10n.callUs,
                        subtitle: phone,
                        onTap: _call,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                /// FOOTER
                Column(
                  children: [
                    Text(
                      l10n.ministryName,
                      style: const TextStyle(
                        fontFamily: 'Arial',
                        fontWeight: FontWeight.bold,
                        color: AppColors.gold,
                        fontSize: 12,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.available247,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🔥 SAME STYLE AS PLAYER SCREEN APPBAR
  Widget _buildAppBar(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back,
                color: AppColors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.contactUsTitle,
              style: const TextStyle(
                fontFamily: 'Arial',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AppColors.gold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
