import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../providers/app_state.dart';
//import '../models/types.dart';

class SignItem {
  final String id;
  final String word;
  final String category;
  final String difficulty;
  final String description;

  const SignItem({
    required this.id,
    required this.word,
    required this.category,
    required this.difficulty,
    required this.description,
  });
}

const List<SignItem> _mockSigns = [
  SignItem(
    id: '1',
    word: 'Hello',
    category: 'Greetings',
    difficulty: 'beginner',
    description: 'Wave your hand with palm facing forward',
  ),
  SignItem(
    id: '2',
    word: 'Thank you',
    category: 'Gratitude',
    difficulty: 'beginner',
    description: 'Touch fingers to chin, then move hand forward',
  ),
  SignItem(
    id: '3',
    word: 'Please',
    category: 'Courtesy',
    difficulty: 'beginner',
    description: 'Rub hand in circular motion on chest',
  ),
  SignItem(
    id: '4',
    word: 'Yes',
    category: 'Responses',
    difficulty: 'beginner',
    description: 'Nod fist up and down like nodding head',
  ),
  SignItem(
    id: '5',
    word: 'No',
    category: 'Responses',
    difficulty: 'beginner',
    description: 'Snap index and middle fingers together',
  ),
  SignItem(
    id: '6',
    word: 'Help',
    category: 'Emergency',
    difficulty: 'beginner',
    description: 'Place fist on open palm and lift together',
  ),
  SignItem(
    id: '7',
    word: 'Sorry',
    category: 'Emotions',
    difficulty: 'beginner',
    description: 'Rub fist in circular motion on chest',
  ),
  SignItem(
    id: '8',
    word: 'Love',
    category: 'Emotions',
    difficulty: 'beginner',
    description: 'Cross arms over chest',
  ),
  SignItem(
    id: '9',
    word: 'Friend',
    category: 'Relationships',
    difficulty: 'intermediate',
    description: 'Interlock index fingers twice, switching positions',
  ),
  SignItem(
    id: '10',
    word: 'Family',
    category: 'Relationships',
    difficulty: 'intermediate',
    description: 'Form F handshapes and circle around',
  ),
];

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'all';

  final List<String> _categories = [
    'all',
    'Greetings',
    'Gratitude',
    'Courtesy',
    'Responses',
    'Emergency',
    'Emotions',
    'Relationships',
  ];

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'beginner':
        return Colors.green.shade700;
      case 'intermediate':
        return Colors.orange.shade700;
      case 'advanced':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Color _getDifficultyBgColor(String difficulty) {
    switch (difficulty) {
      case 'beginner':
        return Colors.green.shade50;
      case 'intermediate':
        return Colors.orange.shade50;
      case 'advanced':
        return Colors.red.shade50;
      default:
        return Colors.grey.shade50;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    final filteredSigns = _mockSigns.where((sign) {
      final matchesSearch =
          sign.word.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          sign.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'all' || sign.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    final favoritePhrases = appState.savedPhrases
        .where((p) => p.isFavorite)
        .toList();

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF2563EB),
                  Color(0xFF9333EA),
                ], // blue-600 to purple-600
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dictionary',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${appState.selectedLanguage.name.toUpperCase()} • ${_mockSigns.length} signs available',
                  style: TextStyle(color: Colors.blue.shade100, fontSize: 12),
                ),
              ],
            ),
          ),

          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search signs...',
                prefixIcon: const Icon(LucideIcons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ),

          // Tabs
          Container(
            color: Colors.white,
            child: const TabBar(
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.blue,
              tabs: [
                Tab(text: 'All Signs'),
                Tab(text: 'Favorites'),
                Tab(text: 'Phrases'),
              ],
            ),
          ),

          // Content
          Expanded(
            child: TabBarView(
              children: [
                // All Signs Tab
                Column(
                  children: [
                    // Categories
                    Container(
                      height: 56,
                      color: Colors.white,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final isSelected = _selectedCategory == category;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(category == 'all' ? 'All' : category),
                              selected: isSelected,
                              onSelected: (val) {
                                setState(() {
                                  _selectedCategory = category;
                                });
                              },
                              backgroundColor: Colors.white,
                              selectedColor: Colors.blue.shade600,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected
                                      ? Colors.blue.shade600
                                      : Colors.grey.shade300,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredSigns.length,
                        itemBuilder: (context, index) {
                          final sign = filteredSigns[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.blue.shade100,
                                          Colors.purple.shade100,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        LucideIcons.play,
                                        color: Colors.blue.shade600,
                                        size: 32,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              sign.word,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const Icon(
                                              LucideIcons.star,
                                              size: 20,
                                              color: Colors.grey,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          sign.description,
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade100,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                sign.category,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _getDifficultyBgColor(
                                                  sign.difficulty,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                sign.difficulty,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: _getDifficultyColor(
                                                    sign.difficulty,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                // Favorites Tab
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: 3, // Mocking favorite signs
                  itemBuilder: (context, index) {
                    final sign = _mockSigns[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.orange.shade100,
                                    Colors.deepOrange.shade100,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Icon(
                                  LucideIcons.play,
                                  color: Colors.orange.shade600,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        sign.word,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(
                                        LucideIcons.star,
                                        size: 20,
                                        color: Colors.orange.shade500,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    sign.description,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                // Phrases Tab
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favoritePhrases.length,
                  itemBuilder: (context, index) {
                    final phrase = favoritePhrases[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    phrase.phrase,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    LucideIcons.heart,
                                    color: phrase.isFavorite
                                        ? Colors.red.shade500
                                        : Colors.grey,
                                  ),
                                  onPressed: () =>
                                      appState.toggleFavorite(phrase.id),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    phrase.category,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(LucideIcons.play, size: 14),
                                  label: const Text('Play'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(60, 24),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    textStyle: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
