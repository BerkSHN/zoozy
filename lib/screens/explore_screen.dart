import 'package:flutter/material.dart';
import 'package:zoozy/components/CaregiverCard.dart';
import 'package:zoozy/components/bottom_navigation_bar.dart';
import 'package:zoozy/screens/backers_list_screen.dart';
import 'package:zoozy/screens/caregiverProfilPage.dart';
import 'package:zoozy/services/favorite_service.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int selectedCategoryIndex = -1;
  Set<String> favoriIsimleri = {};

  static const Color primaryPurple = Color(0xFF8E7CC3);
  static const Color accentPurple = Color.fromARGB(255, 219, 180, 195);
  static const Color softBg = Color(0xFFF3EDFF); // Açık lila arka plan

  final caregivers = [
    {
      "name": "İstanbul, Juliet Wan",
      "image": "assets/images/caregiver1.png",
      "suitability": "Gezdirme",
      "price": 315.0
    },
    {
      "name": "Emy Pansiyon",
      "image": "assets/images/caregiver2.jpeg",
      "suitability": "Pansiyon",
      "price": 1600.0
    },
    {
      "name": "Animal Care Pro",
      "image": "assets/images/caregiver3.jpg",
      "suitability": "Gündüz Bakımı",
      "price": 1175.0
    },
  ];

  final categories = [
    {"icon": Icons.house_rounded, "label": "Pansiyon"},
    {"icon": Icons.wb_sunny_rounded, "label": "Gündüz"},
    {"icon": Icons.chair_alt_rounded, "label": "Evde Bakım"},
    {"icon": Icons.directions_walk_rounded, "label": "Gezdirme"},
    {"icon": Icons.local_taxi_rounded, "label": "Taksi"},
    {"icon": Icons.cut_rounded, "label": "Bakım"},
    {"icon": Icons.school_rounded, "label": "Eğitim"},
    {"icon": Icons.grid_view_rounded, "label": "Hepsi"},
  ];

  @override
  void initState() {
    super.initState();
    _favorileriYukle();
  }

  Future<void> _favorileriYukle() async {
    final service = FavoriteService();
    final favorites = await service.getUserFavorites(tip: "caregiver");
    setState(() => favoriIsimleri = favorites.map((e) => e.title).toSet());
  }

  void _onCategoryTap(int index) async {
    setState(() => selectedCategoryIndex = index);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BackersListScreen()),
    );
    setState(() => selectedCategoryIndex = -1);
  }

  void _navigateToCaregiverProfile(int index) {
    final c = caregivers[index];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CaregiverProfilpage(
          displayName: c["name"] as String,
          userName: (c["name"] as String)
              .toLowerCase()
              .replaceAll(RegExp(r'[^\w]+'), '_'),
          location: "İstanbul",
          bio: "Hayvan dostlarınıza sevgiyle bakıyorum 🐾",
          userPhoto: c["image"] as String,
          userSkills: c["suitability"] as String,
          otherSkills: "Oyun, Beslenme, İlk Yardım",
          moments: const [],
          reviews: const [],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: softBg,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildTopSection(sh),
            const SizedBox(height: 30),
            _sectionTitleWithButton("Popüler Bakıcılar"),
            _buildCaregiverSection(sw),
            const SizedBox(height: 30),
            _sectionTitle("Zoozy Farkı"),
            _buildInfoCards(),
            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(
        currentIndex: 0,
        selectedColor: primaryPurple,
        unselectedColor: Colors.grey,
      ),
    );
  }

  // Üst bölüm
  Widget _buildTopSection(double sh) {
    final headerHeight = sh < 700 ? 320.0 : sh * 0.40;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: headerHeight,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB2A4FF), Color(0xFFFFC1C1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              bottomRight: Radius.circular(50),
            ),
          ),
          child: const SafeArea(
            child: Column(
              children: [
                SizedBox(height: 100),
                Text(
                  "ZOOZY'ye Hoş Geldin 💜",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Dostun için güvenle seç",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding:
              EdgeInsets.only(top: headerHeight - 130, left: 16, right: 16),
          child: _buildServiceSelector(),
        ),
      ],
    );
  }

  Widget _buildServiceSelector() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.12),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Hizmet Seç",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 22,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, i) {
              final cat = categories[i];
              return InkWell(
                onTap: () => _onCategoryTap(i),
                borderRadius: BorderRadius.circular(40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3EDFF),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        cat["icon"] as IconData,
                        size: 30,
                        color: primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cat["label"] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCaregiverSection(double sw) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 25,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: SizedBox(
          height: 290,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16),
            itemCount: caregivers.length,
            itemBuilder: (context, i) {
              final c = caregivers[i];
              return Container(
                width: sw * 0.65,
                margin: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _navigateToCaregiverProfile(i),
                  child: CaregiverCardAsset(
                    name: c["name"] as String,
                    imagePath: c["image"] as String,
                    suitability: c["suitability"] as String,
                    price: c["price"] as double,
                    isFavorite: favoriIsimleri.contains(c["name"]),
                    onFavoriteChanged: _favorileriYukle,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCards() {
    return SizedBox(
      height: 160,
      child: PageView(
        controller: PageController(viewportFraction: 0.9),
        children: [
          _infoCard(Icons.verified_rounded, "Güvenli Patiler",
              "Tüm bakıcılar doğrulanır"),
          _infoCard(Icons.support_agent_rounded, "7/24 Destek",
              "Zoozy her an yanında"),
        ],
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String desc) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 162, 94, 226),
            Color.fromARGB(255, 223, 59, 141),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Icon(icon, size: 36, color: Colors.white),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(desc,
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  Widget _sectionTitleWithButton(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4B3C8C),
            ),
          ),
          TextButton(
            onPressed: () {
              // Şimdilik tüm bakıcılar ikonlarının olduğu yere scroll
            },
            style: TextButton.styleFrom(
              backgroundColor: primaryPurple.withOpacity(0.1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              "Tüm Bakıcılar",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: primaryPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
