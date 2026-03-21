import 'package:flutter/material.dart';
import 'package:repent_and_prepare/screens/AdminPushPage.dart';
import 'package:repent_and_prepare/screens/TranscriptionPage.dart';
import 'package:url_launcher/url_launcher.dart';
import '../screens/youtube_screen.dart';
import '../screens/recordings_screen.dart';
import '../screens/album_photos_screen.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});


  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0D0821),
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(Icons.music_note, 'Now Playing', true, context, () {
                  Navigator.pop(context);
                }),
                _buildDrawerItem(Icons.library_music, 'My Recordings', false, context, () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RecordingsScreen()),
                  );
                }),
                _buildDrawerItem(Icons.photo_library, 'Album Photos', false, context, () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AlbumPhotosScreen(title: "Ministry Gallery")),
                  );
                }),
                _buildDrawerItem(Icons.language, 'Website', false, context, () async {
                  Navigator.pop(context);

                  final url = Uri.parse("https://www.jesusislordradio.info/");

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => WebViewScreen(url: url.toString(), title: "Website")),
                  );
                }),

                _buildDrawerItem(Icons.facebook, 'Facebook', false, context, () async {
                  Navigator.pop(context);

                  final url = Uri.parse("https://www.facebook.com/prophetdrdavidowuor");
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => WebViewScreen(url: url.toString(), title: "Facebook")),
                  );
                }),
                _buildDrawerItem(Icons.close, 'x (formerly twitter)', false, context, () async{
                  Navigator.pop(context);
                  final url = Uri.parse("https://x.com/Prophet_DrOwuor");

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => WebViewScreen(url: url.toString(), title: "x (formerly twitter)")),
                  );
                }),

                _buildDrawerItem(Icons.play_circle_filled, 'Youtube', false, context, () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WebViewScreen(url: "https://www.youtube.com/@repentpreparetheway/live", title: "Youtube Live Stream")),
                  );
                }),
                _buildDrawerItem(Icons.email, 'Email', false, context, () {
                  Navigator.pop(context);
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 50, bottom: 20),
      decoration: const BoxDecoration(
        color: Color(0xFFFFD700),
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(50),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              image: const DecorationImage(
                image: AssetImage(
                   "assets/images/repentance_and_holiness.png"
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Repent & Prepare the way',
            style: TextStyle(
              color: Color(0xFF001F3F),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
      IconData icon, String title, bool isSelected, BuildContext context, VoidCallback onTap) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? const Color(0xFFFFD700) : Colors.white70,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? const Color(0xFFFFD700) : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: onTap,
    );
  }
}
