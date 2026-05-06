import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repent_and_prepare/screens/TranscriptionPage.dart';
import 'package:repent_and_prepare/screens/contact_us_screen.dart';
import '../screens/youtube_screen.dart';
import '../screens/recordings_screen.dart';
import '../screens/album_photos_screen.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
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
                  title: 'Now Playing',
                  isSelected: true,
                  context: context,
                  onTap: () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  icon: Icons.library_music,
                  title: 'My Recordings',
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
                  title: 'Album Photos',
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
                  title: 'Website',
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
                  title: 'Facebook',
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
                  title: 'x (formerly twitter)',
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
                  title: 'Youtube',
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
                  title: 'Contact us',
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
                  icon: Icons.power_settings_new,
                  title: 'Exit',
                  isSelected: false,
                  context: context,
                  onTap: () {
                    Navigator.pop(context);
                    _showExitConfirmation(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit App'),
        content: const Text('Are you sure you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              SystemNavigator.pop();
            },
            child: const Text('Yes'),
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
