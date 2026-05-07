import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
//import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:repent_and_prepare/screens/TranscriptionPage.dart';
import 'package:repent_and_prepare/screens/contact_us_screen.dart';
import '../l10n/app_localizations.dart';
import '../screens/youtube_screen.dart';
import '../screens/recordings_screen.dart';
import '../screens/album_photos_screen.dart';
import '../services/locale_provider.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(
                  icon: Icons.music_note,
                  title: l10n.nowPlaying,
                  isSelected: true,
                  context: context,
                  onTap: () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  icon: Icons.library_music,
                  title: l10n.myRecordings,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RecordingsScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.photo_library,
                  title: l10n.albumPhotos,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AlbumsGalleryScreen(
                          title: "Ministry Gallery",
                        ),
                      ),
                    );
                  },
                ),

                _buildDrawerItem(
                  icon: Icons.language,
                  title: l10n.website,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WebViewScreen(
                          url: "https://www.jesusislordradio.info/",
                          title: "Website",
                        ),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.facebook,
                  title: l10n.facebook,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WebViewScreen(
                          url: "https://www.facebook.com/prophetdrdavidowuor",
                          title: "Facebook",
                        ),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.close,
                  title: l10n.xTwitter,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WebViewScreen(
                          url: "https://x.com/Prophet_DrOwuor",
                          title: "x (formerly twitter)",
                        ),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.play_circle_filled,
                  title: l10n.menuYoutube,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WebViewScreen(
                          url: "https://www.youtube.com/@repentpreparetheway/live",
                          title: "Youtube Live Stream",
                        ),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.contact_page,
                  title: l10n.contactUs,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ContactUsPage()),
                    );
                  },
                ),
                
                const Divider(),
                
                _buildDrawerItem(
                  icon: Icons.translate,
                  title: l10n.language,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    _showLanguageDialog(context, localeProvider, l10n);
                  },
                ),

                _buildDrawerItem(
                  icon: Icons.power_settings_new,
                  title: l10n.exit,
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    _showExitConfirmation(context, l10n);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, LocaleProvider localeProvider, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.selectLanguage),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(context, localeProvider, const Locale('en'), l10n.english),
            _buildLanguageOption(context, localeProvider, const Locale('sw'), l10n.swahili),
            _buildLanguageOption(context, localeProvider, const Locale('es'), l10n.spanish),
            _buildLanguageOption(context, localeProvider, const Locale('he'), l10n.hebrew),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, LocaleProvider localeProvider, Locale locale, String languageName) {
    final isSelected = localeProvider.locale?.languageCode == locale.languageCode;
    return ListTile(
      title: Text(languageName, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      trailing: isSelected ? const Icon(Icons.check, color: Color(0xFFB71C1C)) : null,
      onTap: () {
        localeProvider.setLocale(locale);
        Navigator.pop(context); // Close dialog
        Navigator.pop(context); // Close drawer
      },
    );
  }

  void _showExitConfirmation(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.exit),
        content: Text(l10n.exitConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.no),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              SystemNavigator.pop();
            },
            child: Text(l10n.yes),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 40, bottom: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF0D0821),
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              image: DecorationImage(
                image: AssetImage("assets/images/repentance_and_holiness.png"),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required bool isSelected,
    required BuildContext context,
    required VoidCallback onTap,
  }) {
    final Color itemColor = isSelected ? const Color(0xFFB71C1C) : const Color(0xFF0D0821);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFCE4E4) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          dense: true,
          leading: Icon(icon, color: itemColor, size: 22),
          title: Text(
            title,
            style: TextStyle(
              color: itemColor,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 15,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
