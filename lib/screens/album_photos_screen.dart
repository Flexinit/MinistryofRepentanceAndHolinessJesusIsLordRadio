import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as htmlParser;
import '../constants/app_colors.dart';

class AlbumsGalleryScreen extends StatefulWidget {
  final String title;

  const AlbumsGalleryScreen({
    super.key,
    required this.title,
  });

  @override
  State<AlbumsGalleryScreen> createState() => _AlbumsGalleryScreenState();
}

class _AlbumsGalleryScreenState extends State<AlbumsGalleryScreen> {
  final List<Map<String, dynamic>> albums = [
    {
      "title": "FIJI RAIN",
      "url": "https://mureithi345.github.io/Fiji-Caracas-rain/",
      "images": <String>[],
      "allImages": <String>[],
      "loading": false,
      "expanded": false,
    },
    {
      "title": "CARACAS RAIN",
      "url": "https://mureithi345.github.io/Caracas-rain---New/",
      "images": <String>[],
      "allImages": <String>[],
      "loading": false,
      "expanded": false,
    },
    {
      "title": "MENENGAI THANKSGIVING",
      "url": "https://mureithi345.github.io/Menengai-8-Thanksgiving/",
      "images": <String>[],
      "allImages": <String>[],
      "loading": false,
      "expanded": false,
    },
    {
      "title": "JAPAN REVIVAL",
      "url": "https://mureithi345.github.io/Tokyo-Japan-revival/",
      "images": <String>[],
      "allImages": <String>[],
      "loading": false,
      "expanded": false,
    },
    {
      "title": "HELSINKI REVIVAL",
      "url": "https://mureithi345.github.io/Helsinki-2025/",
      "images": <String>[],
      "allImages": <String>[],
      "loading": false,
      "expanded": false,
    },
  ];

  final int batchSize = 10; // load 10 images at a time
  final Map<int, ScrollController> _controllers = {};

  Future<void> _loadAlbumImages(int index) async {
    final album = albums[index];

    if (album["loading"]) return;

    setState(() {
      album["loading"] = true;
      album["expanded"] = true;
    });

    try {
      final response = await http.get(Uri.parse(album["url"]));
      if (response.statusCode == 200) {
        final document = htmlParser.parse(response.body);
        final imgTags = document.getElementsByTagName('img');

        List<String> images = [];

        for (var img in imgTags) {
          final src = img.attributes['src'];
          if (src != null &&
              src.isNotEmpty &&
              !src.startsWith('data:') &&
              (src.endsWith('.jpg') ||
                  src.endsWith('.jpeg') ||
                  src.endsWith('.png') ||
                  src.endsWith('.webp'))) {
            String fullUrl;
            if (src.startsWith('http')) {
              fullUrl = src;
            } else {
              final baseUri = Uri.parse(album["url"]);
              fullUrl = baseUri.resolve(src).toString();
            }
            if (!fullUrl.contains('icon') && !fullUrl.contains('logo')) {
              images.add(fullUrl);
            }
          }
        }

        setState(() {
          album["allImages"] = images;
          album["images"] = images.take(batchSize).toList(); // first batch
        });
      }
    } catch (e) {
      debugPrint("Error loading album: $e");
    }

    setState(() {
      album["loading"] = false;
    });
  }

  void _loadMoreImages(int index) {
    final album = albums[index];
    final allImages = album["allImages"] as List<String>? ?? [];
    final currentLength = (album["images"] as List<String>).length;

    if (currentLength >= allImages.length) return;

    final nextBatch = allImages.skip(currentLength).take(batchSize).toList();

    setState(() {
      album["images"].addAll(nextBatch);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0821),
      appBar: AppBar(
        title: Text(
          widget.title,
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            color: AppColors.gold,
          ),
        ),
        backgroundColor: const Color(0xFF0D0821),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: albums.length,
        itemBuilder: (context, index) {
          final album = albums[index];

          _controllers[index] ??= ScrollController()
            ..addListener(() {
              if (_controllers[index]!.position.pixels >=
                  _controllers[index]!.position.maxScrollExtent - 200) {
                _loadMoreImages(index);
              }
            });

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  if ((album["images"] as List).isEmpty) {
                    _loadAlbumImages(index);
                  } else {
                    setState(() => album["expanded"] = !album["expanded"]);
                  }
                },
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        album["title"],
                        style: GoogleFonts.cinzel(
                          color: AppColors.gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        album["expanded"] ? Icons.expand_less : Icons.expand_more,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
              if (album["loading"])
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(color: AppColors.gold),
                  ),
                ),
              if (album["expanded"] && (album["images"] as List).isNotEmpty)
                GridView.builder(
                  controller: _controllers[index],
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: (album["images"] as List).length,
                  itemBuilder: (context, imgIndex) {
                    final imageUrl = album["images"][imgIndex];
                    return GestureDetector(
                      onTap: () => _showFullScreen(context, imageUrl),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          cacheWidth: 500,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child:
                              CircularProgressIndicator(color: AppColors.gold),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.white10,
                            child:
                            const Icon(Icons.broken_image, color: Colors.white24),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  void _showFullScreen(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: const Color(0xFF0D0821),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: InteractiveViewer(
              child: Image.network(
                url,
                cacheWidth: 800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}