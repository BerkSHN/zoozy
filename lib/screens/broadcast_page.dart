import 'package:flutter/material.dart';
import 'package:zoozy/components/CaregiverCard.dart';
import 'package:zoozy/components/bottom_navigation_bar.dart';
import 'package:zoozy/screens/CaregiverProfilpage.dart';
import 'package:zoozy/screens/backers_list_screen.dart';
import 'package:zoozy/screens/favori_page.dart';

// Tema Renkleri
const Color _primaryColor = Colors.deepPurple;
const Color _accentColor = Color(0xFFF06292);

class BackersNearbyScreen extends StatefulWidget {
  const BackersNearbyScreen({super.key});

  @override
  State<BackersNearbyScreen> createState() => _BackersNearbyScreenState();
}

class _BackersNearbyScreenState extends State<BackersNearbyScreen> {
  final List<Map<String, dynamic>> _backers = [
    {
      'name': 'Tanks Corner Daycare',
      'imagePath': 'assets/images/caregiver3.jpg',
      'suitability': 'Köpekler',
      'price': 45.00,
      'isFavorite': false,
    },
    {
      'name': 'Istanbul Pet Buddy',
      'imagePath': 'assets/images/caregiver1.png',
      'suitability': 'Kediler',
      'price': 30.50,
      'isFavorite': true,
    },
    {
      'name': 'Can dost Pansiyonu',
      'imagePath': 'assets/images/caregiver2.jpeg',
      'suitability': 'Tüm Hayvanlar',
      'price': 65.00,
      'isFavorite': false,
    },
    {
      'name': 'Juliet Wan Gezdirme',
      'imagePath': 'assets/images/caregiver1.png',
      'suitability': 'Gezdirme',
      'price': 35.00,
      'isFavorite': true,
    },
  ];

  void _navigateToCaregiverProfile(int index) {
    final backer = _backers[index];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CaregiverProfilpage(
          displayName: backer['name'],
          userName:
              backer['name'].toLowerCase().replaceAll(RegExp(r'[^\w]+'), '_'),
          userPhoto: backer['imagePath'],
          location: "İstanbul / Kadıköy",
          bio:
              "7 yılı aşkın süredir evcil hayvan bakımı yapıyorum. Güvenli ve sevgi dolu bir ortam sağlarım.",
          userSkills: "Köpek Gezdirme, Kedi Pansiyonu",
          otherSkills: "İlk Yardım Sertifikası",
          followers: 125,
          following: 30,
          reviews: const [],
          moments: const [],
        ),
      ),
    );
  }

  void _updateFavoriteStatus(int index) {
    setState(() {
      _backers[index]['isFavorite'] = !_backers[index]['isFavorite'];
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth * 0.05;

    return Scaffold(
      body: Stack(
        children: [
          // 🔹 PetSizePage ile AYNI arka plan gradient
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

          // 🔹 Sayfa içeriği
          SafeArea(
            child: Column(
              children: [
                AppBar(
                  backgroundColor: Colors.white,
                  elevation: 2,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: _primaryColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: const Text(
                    "Yakınınızdaki Bakıcılar",
                    style: TextStyle(
                      color: _primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon:
                          const Icon(Icons.favorite_border, color: Colors.red),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FavoriPage(
                              favoriTipi: "caregivers",
                              previousScreen: const BackersListScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),

                        // 🔹 Broadcast Card

                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _backers.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.7,
                            ),
                            itemBuilder: (context, index) {
                              final backer = _backers[index];
                              return GestureDetector(
                                onTap: () => _navigateToCaregiverProfile(index),
                                child: CaregiverCardAsset(
                                  name: backer['name'],
                                  imagePath: backer['imagePath'],
                                  suitability: backer['suitability'],
                                  price: backer['price'],
                                  isFavorite: backer['isFavorite'],
                                  onFavoriteChanged: () =>
                                      _updateFavoriteStatus(index),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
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
  // 🔹 Broadcast Card
 
                    
