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

/// 🎨 RENKLER
const Color primaryPurple = Color.fromARGB(255, 142, 85, 196);
const Color softLilac = Color.fromARGB(255, 119, 73, 161);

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
    _currentUserName = prefs.getString('username') ?? 'Kullanıcı';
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
    final cardId = "caregiver_${widget.userName}";
    _comments = await _commentService.getCommentsForCard(
      cardId,
      userName: widget.userName,
    );
    setState(() {});
  }

  Future<void> _onCommentAdded(Comment comment) async {
    final cardId = "caregiver_${widget.userName}";
    final success = await _commentService.addComment(cardId, comment);
    if (success) await _loadComments();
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

    if (_isFavorite) {
      await _favoriteService.removeFavorite(
        title: item.title,
        tip: item.tip,
        imageUrl: item.imageUrl,
      );
    } else {
      await _favoriteService.addFavorite(item);
    }

    await _checkIfFavorite();
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Zoozy",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.pinkAccent,
            ),
            onPressed: () => _toggleFavorite(context),
          ),
        ],
      ),

      /// BODY
      body: Stack(
        children: [
          /// FULL BACKGROUND GRADIENT
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFB2A4FF),
                    Color(0xFFFFC1C1),
                  ],
                ),
              ),
            ),
          ),

          /// CONTENT
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 130, 16, 110),
            child: Column(
              children: [
                /// PROFİL KARTI
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 30,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: sw * 0.19,
                        backgroundImage: AssetImage(widget.userPhoto),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.displayName,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 22),

                      /// MESAJ BUTONU
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color.fromARGB(255, 152, 134, 250),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          onPressed: () async {
                            if (!await GuestAccessService.ensureLoggedIn(
                                context)) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatConversationScreen(
                                  contactName: widget.displayName,
                                  contactUsername: widget.userName,
                                  contactAvatar: widget.userPhoto,
                                  phoneNumber: widget.userName,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            "Mesaj Gönder 💬",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                _sectionCard(
                  "Hakkında",
                  Text(widget.bio, style: const TextStyle(height: 1.6)),
                ),

                _sectionCard(
                  "Yorumlar",
                  Column(
                    children: [
                      ..._comments.map((c) => CommentCard(comment: c)),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.rate_review),
                        label: const Text("Yorum Ekle"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF1EFFF),
                          foregroundColor: primaryPurple,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      /// BOTTOM NAV
      bottomNavigationBar: Container(
        color: Colors.transparent,
        child: CustomBottomNavBar(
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
      ),
    );
  }

  Widget _sectionCard(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 25,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
