import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(InspoGalleryApp());
}

class InspoGalleryApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interior Design Gallery',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: GalleryHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- Data Model ---
class DesignItem {
  final String id;
  final String title;
  final String author;
  final String category;
  final String imageUrl;
  final List<String> tags;
  final String description;

  DesignItem({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.imageUrl,
    required this.tags,
    required this.description,
  });
}

final Map<String, String> categoryImages = {
  'Living Room':
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTZ1Uawk4ILDlFALRVYLeNnqZdmzvfb_ZJGew&s',
  'Bedroom':
      'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=900&q=80',
  'Kitchen':
      'https://jumanji.livspace-cdn.com/magazine/wp-content/uploads/sites/2/2021/04/11175424/Cover-1.jpg',
  'Bathroom':
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTzjlgIzf5zkM96KhW27t2Hr8VKBUaQjYeuLA&s',
  'Workspace':
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSuR0sW779cr69evryx-3rkDMwMCjN-V-xc-Q&s',
};

final List<DesignItem> sampleItems = [
  for (var category in categoryImages.keys)
    for (int i = 1; i <= 3; i++)
      DesignItem(
        id: '${category.toLowerCase()}_$i',
        title: '$category Design $i',
        author: 'Designer ${i}',
        category: category,
        imageUrl: categoryImages[category]!,
        tags: ['modern', '2025', i % 2 == 0 ? 'cozy' : 'minimal'],
        description:
            'A curated ${category.toLowerCase()} design highlighting textures, lighting, and layout. Perfect for inspiration boards.',
      ),
];

class GalleryHomePage extends StatefulWidget {
  const GalleryHomePage({super.key});

  @override
  State<GalleryHomePage> createState() => _GalleryHomePageState();
}

class _GalleryHomePageState extends State<GalleryHomePage> {
  List<DesignItem> items = sampleItems;
  Set<String> favorites = {};
  String searchQuery = '';
  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Living Room',
    'Bedroom',
    'Kitchen',
    'Bathroom',
    'Workspace',
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = items.where((item) {
      final matchesQuery =
          (item.title + item.author + item.tags.join(' ') + item.description)
              .toLowerCase()
              .contains(searchQuery.toLowerCase());
      final matchesCategory =
          selectedCategory == 'All' || item.category == selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspiration Gallery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: () => _openFavorites(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _buildSearchBar(),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildCategoryChips(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 800
                      ? 4
                      : 2,
                  childAspectRatio: 3 / 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final isFav = favorites.contains(item.id);
                  return GestureDetector(
                    onTap: () => _openDetail(context, item),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.hardEdge,
                      elevation: 3,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.broken_image, size: 48),
                            ),
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.black54, Colors.transparent],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          item.author,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFav
                                          ? Colors.redAccent
                                          : Colors.white,
                                    ),
                                    onPressed: () => setState(() {
                                      if (isFav) {
                                        favorites.remove(item.id);
                                      } else {
                                        favorites.add(item.id);
                                      }
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.shuffle),
        label: const Text('Shuffle'),
        onPressed: () => setState(() => items.shuffle()),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search designs, tags or authors...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      onChanged: (v) => setState(() => searchQuery = v),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final cat = categories[idx];
          return ChoiceChip(
            label: Text(cat),
            selected: selectedCategory == cat,
            onSelected: (_) => setState(() => selectedCategory = cat),
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, DesignItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          item: item,
          isFavorite: favorites.contains(item.id),
          onToggle: _toggleFavorite,
        ),
      ),
    );
  }

  void _openFavorites(BuildContext context) {
    final favItems = items.where((it) => favorites.contains(it.id)).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            FavoritesPage(items: favItems, onToggle: _toggleFavorite),
      ),
    );
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (favorites.contains(id)) {
        favorites.remove(id);
      } else {
        favorites.add(id);
      }
    });
  }
}

// --- Detail Page ---
class DetailPage extends StatelessWidget {
  final DesignItem item;
  final bool isFavorite;
  final void Function(String) onToggle;

  const DetailPage({
    required this.item,
    required this.isFavorite,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : null,
            ),
            onPressed: () => onToggle(item.id),
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Center(child: Icon(Icons.broken_image, size: 64)),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      item.author,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(width: 8),
                    Chip(label: Text(item.category)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(item.description),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: item.tags.map((t) => Chip(label: Text(t))).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Favorites Page ---
class FavoritesPage extends StatelessWidget {
  final List<DesignItem> items;
  final void Function(String) onToggle;

  const FavoritesPage({required this.items, required this.onToggle, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Favorites (${items.length})')),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'No favorites yet — tap the heart icon to save designs.',
              ),
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, idx) {
                final it = items[idx];
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      it.imageUrl,
                      width: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(it.title),
                  subtitle: Text(it.author),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.redAccent),
                    onPressed: () => onToggle(it.id),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        item: it,
                        isFavorite: true,
                        onToggle: onToggle,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
