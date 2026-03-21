import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AlbumPhotosScreen extends StatelessWidget {
  final String title;
  final List<String> imageUrls;

  const AlbumPhotosScreen({
    super.key,
    required this.title,
    this.imageUrls = const [
      // Example Google Drive sharing link
      'https://drive.google.com/file/d/1-0123456789abcdefghijklmnopqrstuv/view?usp=sharing',
      'https://picsum.photos/800/600?random=1',
      'https://picsum.photos/800/600?random=2',
      'https://picsum.photos/800/600?random=3',
      'https://picsum.photos/800/600?random=4',
      'https://picsum.photos/800/600?random=5',
      'https://picsum.photos/800/600?random=6',
      'https://picsum.photos/800/600?random=7',
      //'https://picsum.photos/800/600?random=8',
      'https://picsum.photos/800/600?random=9',
      'https://picsum.photos/800/600?random=10',
    ],
  });

  /// Converts a standard Google Drive sharing link to a direct image link
  String _getDirectLink(String url) {
    if (url.contains('drive.google.com')) {
      final regExp = RegExp(r'\/d\/([a-zA-Z0-9_-]+)');
      final match = regExp.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        final fileId = match.group(1);
        // Using lh3.googleusercontent.com which is often more reliable for direct display
        return 'https://lh3.googleusercontent.com/d/$fileId';
      }
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0821),
      appBar: AppBar(
        title: Text(
          title,
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            color: AppColors.gold,
          ),
        ),
        backgroundColor: const Color(0xFF0D0821),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemCount: imageUrls.length,
        itemBuilder: (context, index) {
          final directUrl = _getDirectLink(imageUrls[index]);
          return _buildPhotoCard(context, directUrl);
        },
      ),
    );
  }

  Widget _buildPhotoCard(BuildContext context, String imageUrl) {
    return GestureDetector(
      onTap: () => _showFullScreenImage(context, imageUrl),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            // Images are fetched from network and cached in memory for the session.
            // They are not saved to the device's permanent storage (Gallery/Documents).
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  color: AppColors.gold,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.white.withOpacity(0.05),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.broken_image, color: Colors.white24, size: 40),
                    const SizedBox(height: 8),
                    Text(
                      "Link Error",
                      style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10),
                    )
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Color(0xFF0D0821),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4,
              child: Image.network(
                imageUrl,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator(color: AppColors.gold));
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
