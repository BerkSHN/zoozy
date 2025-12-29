import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zoozy/components/bottom_navigation_bar.dart';
import 'package:zoozy/components/caregivercardModern.dart';
import 'package:zoozy/screens/CaregiverProfilpage.dart';

const Color _primaryColor = Colors.deepPurple;
const Color _accentColor = Color(0xFFF06292);

class BackersListScreen extends StatefulWidget {
  const BackersListScreen({super.key});

  @override
  State<BackersListScreen> createState() => _BackersListScreenState();
}

class _BackersListScreenState extends State<BackersListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  String _selectedService = 'Tümü';

  final List<Map<String, dynamic>> _backers = [
    {
      'name': 'Can Dost Pansiyon',
      'imagePath': 'assets/images/caregiver2.jpeg',
      'service': 'Pansiyon',
      'isFavorite': false,
    },
    {
      'name': 'Istanbul Pet Buddy',
      'imagePath': 'assets/images/caregiver1.png',
      'service': 'Gündüz Bakımı',
      'isFavorite': true,
    },
    {
      'name': 'Juliet Wan Gezdirme',
      'imagePath': 'assets/images/caregiver1.png',
      'service': 'Gezdirme',
      'isFavorite': true,
    },
    {
      'name': 'Kadıköy Evde Bakım',
      'imagePath': 'assets/images/caregiver3.jpg',
      'service': 'Evde Bakım',
      'isFavorite': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // 🔥 FAVORİLERİ YÜKLE
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList('favorite_backers') ?? [];

    setState(() {
      for (var b in _backers) {
        b['isFavorite'] = favs.contains(b['name']);
      }
    });
  }

  // ❤️ FAVORİ EKLE / KALDIR (DİNAMİK)
  Future<void> _updateFavoriteStatus(int index) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _backers[index]['isFavorite'] = !_backers[index]['isFavorite'];
    });

    final favs = _backers
        .where((b) => b['isFavorite'] == true)
        .map<String>((b) => b['name'])
        .toList();

    await prefs.setStringList('favorite_backers', favs);
  }

  // 🔍 FİLTRELEME
  List<Map<String, dynamic>> get _filteredBackers {
    return _backers.where((b) {
      final searchOk =
          b['name'].toLowerCase().contains(_searchQuery.toLowerCase());
      final serviceOk =
          _selectedService == 'Tümü' ? true : b['service'] == _selectedService;
      return searchOk && serviceOk;
    }).toList();
  }

  void _showServiceFilterSheet() {
    final services = [
      'Tümü',
      'Pansiyon',
      'Gündüz Bakımı',
      'Evde Bakım',
      'Gezdirme',
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ListView(
        padding: const EdgeInsets.all(20),
        children: services
            .map(
              (s) => ListTile(
                title: Text(s),
                trailing: s == _selectedService
                    ? const Icon(Icons.check, color: _primaryColor)
                    : null,
                onTap: () {
                  setState(() => _selectedService = s);
                  Navigator.pop(context);
                },
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBackers;
    final double horizontalPadding = MediaQuery.of(context).size.width * 0.05;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: _isSearching
            ? TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Bakıcı ara...',
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : const Text(
                'Tüm Bakıcılar',
                style: TextStyle(color: _primaryColor),
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: _primaryColor,
            ),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                _searchQuery = '';
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: _accentColor),
            onPressed: _showServiceFilterSheet,
          ),
        ],
      ),

      // 🎨 GRADIENT ARKA PLAN
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFB39DDB),
                  Color(0xFFF48FB1),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                horizontalPadding, 16, horizontalPadding, 20),
            child: GridView.builder(
              itemCount: filtered.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, i) {
                final backer = filtered[i];
                final realIndex = _backers.indexOf(backer);

                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CaregiverProfilpage(
                        displayName: backer['name'],
                        userName:
                            backer['name'].toLowerCase().replaceAll(' ', '_'),
                        userPhoto: backer['imagePath'],
                        location: "İstanbul / Kadıköy",
                        bio: "Profesyonel hizmet",
                        userSkills: backer['service'],
                        otherSkills: "",
                        followers: 120,
                        following: 30,
                        reviews: const [],
                        moments: const [],
                      ),
                    ),
                  ),
                  child: CaregiverCardBalanced(
                    key: ValueKey('${backer['name']}_${backer['isFavorite']}'),
                    name: backer['name'],
                    imagePath: backer['imagePath'],
                    suitability: backer['service'],
                    isFavorite: backer['isFavorite'],
                    onFavoriteChanged: () => _updateFavoriteStatus(realIndex),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
        selectedColor: _primaryColor,
        unselectedColor: Colors.grey,
      ),
    );
  }
}
