import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zoozy/components/bottom_navigation_bar.dart';
import 'package:zoozy/components/comment_card.dart';
import 'package:zoozy/components/comment_dialog.dart';
import 'package:zoozy/models/comment.dart';
import 'package:zoozy/models/favori_item.dart';
import 'package:zoozy/screens/chat_conversation_screen.dart';
import 'package:zoozy/screens/profile_screen.dart';
import 'package:zoozy/screens/reguests_screen.dart';
import 'package:zoozy/services/comment_service_http.dart';
import 'package:zoozy/services/favorite_service.dart';
import 'package:zoozy/services/guest_access_service.dart';

// 🎨 Tema Renkleri
const Color primaryPurple = Colors.deepPurple;
const Color statCardColor = Color(0xFFF0EFFF);
const Color skillChipColor = Color(0xFF7E57C2);
const Color accentColor = Color(0xFFF06292);

class CaregiverProfilpage extends StatefulWidget {
  final String displayName;
  final String userName;
  final String location;
  final String bio;
  final String userPhoto;
  final String userSkills;
  final String otherSkills;
  final List<Map<String, dynamic>> moments;
  final List<Map<String, dynamic>> reviews;
  final int followers;
  final int following;

  const CaregiverProfilpage({
    super.key,
    required this.displayName,
    required this.userName,
    required this.location,
    required this.bio,
    required this.userPhoto,
    this.userSkills = "",
    this.otherSkills = "",
    this.moments = const [],
    this.reviews = const [],
    this.followers = 0,
    this.following = 0,
  });

  @override
  State<CaregiverProfilpage> createState() => _CaregiverProfilpageState();
}

class _CaregiverProfilpageState extends State<CaregiverProfilpage> {
  final CommentServiceHttp _commentService = CommentServiceHttp();
  final FavoriteService _favoriteService = FavoriteService();

  List<Comment> _comments = [];
  String? _currentUserName;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadComments();
    _checkIfFavorite();
  }

  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUserName = prefs.getString('username') ?? 'Bilinmeyen Kullanıcı';
    setState(() {});
  }

  Future<void> _checkIfFavorite() async {
    _isFavorite = await _favoriteService.isFavorite(
      title: widget.displayName,
      tip: "caregiver",
    );
    setState(() {});
  }

  Future<void> _loadComments() async {
    // Caregiver profilleri için cardId formatı: "caregiver_username"
    final cardId = "caregiver_${widget.userName}";
    _comments = await _commentService.getCommentsForCard(cardId,
        userName: widget.userName);
    setState(() {});
  }

  Future<void> _onCommentAdded(Comment comment) async {
    // Caregiver profilleri için cardId formatı: "caregiver_username"
    final cardId = "caregiver_${widget.userName}";
    final success = await _commentService.addComment(cardId, comment);
    if (success) {
      await _loadComments();
    }
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    if (!await GuestAccessService.ensureLoggedIn(context)) return;

    final item = FavoriteItem(
      title: widget.displayName,
      subtitle: "Bakıcı - ${widget.userName}",
      imageUrl: widget.userPhoto,
      profileImageUrl: widget.userPhoto,
      tip: "caregiver",
    );

    bool success;
    String message;

    if (_isFavorite) {
      success = await _favoriteService.removeFavorite(
        title: item.title,
        tip: item.tip,
        imageUrl: item.imageUrl,
      );
      message = "Favorilerden çıkarıldı.";
    } else {
      success = await _favoriteService.addFavorite(item);
      message = "Favorilere eklendi.";
    }

    if (success) await _checkIfFavorite();

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final avatarRadius = screenWidth * 0.10;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryPurple, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Zoozy",
          style: TextStyle(
            color: accentColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: accentColor,
            ),
            onPressed: () => _toggleFavorite(context),
          ),
        ],
      ),

      // 🧱 BODY
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB39DDB), Color(0xFFF48FB1)],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: avatarRadius,
                      backgroundImage: AssetImage(widget.userPhoto),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: primaryPurple)),
                          Text('@${widget.userName}',
                              style: const TextStyle(color: Colors.grey)),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  widget.location,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.grey,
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
                const SizedBox(height: 20),
                _buildStatsRow(),
                const SizedBox(height: 24),
                _buildSectionTitle('Hakkımda📚'),
                const SizedBox(height: 8),
                Text(widget.bio),
                const SizedBox(height: 24),
                _buildSectionTitle('Değerlendirmeler ⭐'),
                const SizedBox(height: 12),
                ..._comments.map((c) => CommentCard(comment: c)),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.rate_review),
                    label: const Text("Yorum Ekle"),
                    onPressed: () async {
                      if (!await GuestAccessService.ensureLoggedIn(context))
                        return;
                      showDialog(
                        context: context,
                        builder: (_) => CommentDialog(
                          cardId: "caregiver_${widget.userName}",
                          onCommentAdded: _onCommentAdded,
                          currentUserName: _currentUserName ?? 'Kullanıcı',
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),

      // ✅ DOĞRU YER
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 4,
        selectedColor: primaryPurple,
        unselectedColor: Colors.grey,
        onTap: (index) {
          if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const RequestsScreen()),
            );
          } else if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
      ),
    );
  }

  // 🔧 Yardımcı Widgetlar
  Widget _buildStatsRow() {
    final avgRating = _calculateAverageRating();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: statCardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          /// ⭐ ORTALAMA YILDIZ PUANI
          Text(
            avgRating.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: primaryPurple,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return Icon(
                index < avgRating.round() ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 22,
              );
            }),
          ),
          const SizedBox(height: 6),
          Text(
            "${_comments.length} değerlendirme",
            style: const TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 16),

          /// 📩 İLETİŞİME GEÇ BUTONU
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.message, color: Colors.white),
              label: const Text(
                "İletişime Geç",
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF7E57C2),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                if (!await GuestAccessService.ensureLoggedIn(context)) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatConversationScreen(
                      contactName: widget.displayName,
                      contactUsername: widget.userName,
                      contactAvatar: widget.userPhoto,
                      phoneNumber: widget.userName, // yoksa boş bırakılabilir
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            fontSize: 19, fontWeight: FontWeight.bold, color: primaryPurple));
  }

// 👇 BURAYA EKLE
  double _calculateAverageRating() {
    if (_comments.isEmpty) return 0;

    double total = 0;
    for (var comment in _comments) {
      total += comment.rating;
    }

    return total / _comments.length;
  }
}
