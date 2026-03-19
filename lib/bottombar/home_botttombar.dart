import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_image_viewer/easy_image_viewer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gameapp_skiezui/bottombar/tool_bottombar.dart';
import 'package:gameapp_skiezui/screens/helpsupport.dart';
import 'package:gameapp_skiezui/screens/login.dart';
import 'package:gameapp_skiezui/screens/selectplayers.dart';

import '../widget/notifier.dart';

class HomeBotttombar extends StatefulWidget {
  const HomeBotttombar({super.key});

  @override
  State<HomeBotttombar> createState() => _HomeBotttombarState();
}

class _HomeBotttombarState extends State<HomeBotttombar> {
  final CarouselSliderController myCarouselController = CarouselSliderController();

  final List<Map<String, dynamic>> myGameclass1 = [
    {"text1": "🙃", "text": "Maths", "color": Colors.green.shade900},
    {"text1": "☕", "text": "Programming", "color": Colors.purple.shade900},
    {"text1": "😀", "text": "Database", "color": Colors.red.shade900},
    {
      "text1": "💀",
      "text": "Operating system",
      "color": Colors.pink.shade900,
    },
    {"text1": "🤯", "text": "Networking", "color": Colors.blue.shade900},
    {"text1": "😎", "text": "Computer Basics", "color": Colors.red.shade700},
  ];

  final List<Map<String, dynamic>> myCarulslider1 = [
    {"image": "assets/image/stock-vector-quiz-game-menu-test.jpg"},
    {"image": "assets/image/database-mcqs-set-1.jpg"},
    {"image": "assets/image/images.jpg"},
    {"image": "assets/image/hq720.jpg"},
    {"image": "assets/image/public.jpg"},
    {"image": "assets/image/quiz-questions-upto-class-8-17.jpg"},
    {"image": "assets/image/children-multiple_choice-test-ex.jpg"},
  ];

  // Get current user ID safely
  String? getCurrentUserId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = getCurrentUserId();

    return Scaffold(
      backgroundColor: Colors.white54,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: const Color(0xff675b5b),
        iconTheme: const IconThemeData(color: Colors.white, size: 25),
        title: currentUserId != null
            ? StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("gameApp")
              .doc(currentUserId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator(color: Colors.white);
            }

            if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
              return const Text(
                "Hi, Guest",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 21,
                  color: Colors.white,
                ),
              );
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>?;
            final userName = userData?['name'] as String? ?? 'Guest';

            return RichText(
              text: TextSpan(
                text: "Hi, ",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 21,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(
                    text: userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 21,
                      color: Colors.white,
                    ),
                  ),
                  const TextSpan(
                    text: "\nLets play and Learn",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          },
        )
            : const Text(
          "Hi, Guest",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 21,
            color: Colors.white,
          ),
        ),
        actions: [
          if (currentUserId != null)
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("gameApp")
                  .doc(currentUserId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return _buildDefaultAvatar();
                }

                final userData = snapshot.data!.data() as Map<String, dynamic>?;
                final imageUrl = userData?['image'] as String?;

                if (imageUrl == null || imageUrl.isEmpty) {
                  return _buildDefaultAvatar();
                }

                return Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(60),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(60),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildDefaultAvatar();
                      },
                    ),
                  ),
                );
              },
            )
          else
            _buildDefaultAvatar(),
        ],
        actionsPadding: const EdgeInsets.all(10),
      ),
      drawer: currentUserId != null
          ? _buildDrawer(currentUserId)
          : _buildGuestDrawer(),
      body: Padding(
        padding: const EdgeInsets.only(left: 10, right: 3, top: 10),
        child: Column(
          children: [
            _buildPointsAndRank(),
            const SizedBox(height: 10),
            _buildCarouselSlider(),
            const SizedBox(height: 5),
            _buildSectionTitle("Show Me the Money!"),
            _buildMedalsRow(),
            const SizedBox(height: 10),
            _buildSectionTitle("Choose your battle field"),
            const SizedBox(height: 7),
            _buildBattleFieldGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(60),
        color: Colors.grey.shade300,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: const Icon(
        Icons.person,
        color: Colors.grey,
        size: 30,
      ),
    );
  }

  Widget _buildDrawer(String userId) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("gameApp")
          .doc(userId)
          .snapshots(),
      builder: (context, snapshot) {
        String userName = 'Guest';
        String imageUrl = '';

        if (snapshot.hasData && snapshot.data!.exists) {
          final userData = snapshot.data!.data() as Map<String, dynamic>?;
          userName = userData?['name'] as String? ?? 'Guest';
          imageUrl = userData?['image'] as String? ?? '';
        }

        return Material(
          child: Container(
            width: 250,
            color: Colors.white,
            child: ListView(
              children: [
                _buildDrawerHeader(userName, imageUrl),
                _buildDrawerItem(
                  icon: Icons.book,
                  title: "Tools",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ToolBottombar(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.headphones,
                  title: "Help & Support",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Helpsupport(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.logout,
                  title: "Logout",
                  onTap: () async {
                    Navigator.pop(context);
                    await FirebaseAuth.instance.signOut();
                    selectPageNotifier.value = 0;
                    if (mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Login(),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGuestDrawer() {
    return Material(
      child: Container(
        width: 250,
        color: Colors.white,
        child: ListView(
          children: [
            _buildDrawerHeader('Guest', ''),
            _buildDrawerItem(
              icon: Icons.book,
              title: "Tools",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ToolBottombar(),
                  ),
                );
              },
            ),
            _buildDrawerItem(
              icon: Icons.headphones,
              title: "Help & Support",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Helpsupport(),
                  ),
                );
              },
            ),
            _buildDrawerItem(
              icon: Icons.login,
              title: "Login",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Login(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(String name, String imageUrl) {
    return DrawerHeader(
      decoration: BoxDecoration(
        color: const Color(0xff675b5b),
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(80),
          topLeft: Radius.circular(80),
        ),
      ),
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 35,
                backgroundColor: Colors.white,
                backgroundImage: imageUrl.isNotEmpty
                    ? NetworkImage(imageUrl) as ImageProvider
                    : null,
                child: imageUrl.isEmpty
                    ? const Icon(Icons.person, size: 35, color: Colors.grey)
                    : null,
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(title),
      onTap: onTap,
    );
  }

  Widget _buildPointsAndRank() {
    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text(
            "Points: 50",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
          Text(
            "Rank: Bronze",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselSlider() {
    return Container(
      height: 190,
      width: double.infinity,
      child: CarouselSlider(
        carouselController: myCarouselController,
        options: CarouselOptions(
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 4),
          aspectRatio: 2,
          viewportFraction: 1,
          enlargeCenterPage: false,
        ),
        items: myCarulslider1.map((item) {
          final imagePath = item['image'] as String? ?? '';
          return GestureDetector(
            onTap: () {
              try {
                showImageViewer(
                  context,
                  AssetImage(imagePath),
                  onViewerDismissed: () {
                    print("Viewer dismissed");
                  },
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Unable to load image'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Builder(
              builder: (context) {
                return Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(0),
                    image: imagePath.isNotEmpty
                        ? DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.fill,
                      onError: (exception, stackTrace) {
                        print('Error loading image: $exception');
                      },
                    )
                        : null,
                    color: Colors.grey.shade300,
                  ),
                  child: imagePath.isEmpty
                      ? const Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 50,
                      color: Colors.grey,
                    ),
                  )
                      : null,
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildMedalsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildMedalCard("assets/image/bronze-medal (1).png", isUnlocked: true),
          _buildMedalCard("assets/image/silver-medal (1).png", isLocked: true),
          _buildMedalCard("assets/image/gold-medal (1).png", isLocked: true),
          _buildMedalCard("assets/image/platinum (1).png", isLocked: true),
          _buildMedalCard("assets/image/diamond (1).png", isLocked: true),
          _buildMedalCard("assets/image/dragon (1).png", isLocked: true),
          _buildMedalCard("assets/image/great-sphinx-of-giza (1).png", isLocked: true),
        ],
      ),
    );
  }

  Widget _buildMedalCard(String imagePath, {bool isUnlocked = false, bool isLocked = false}) {
    return Card(
      elevation: 5,
      child: Container(
        height: 110,
        width: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          image: isUnlocked
              ? DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.contain,
          )
              : DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.contain,
            colorFilter: const ColorFilter.mode(Colors.black38, BlendMode.srcIn),
          ),
        ),
        child: isLocked
            ? const Center(
          child: Icon(Icons.lock, size: 38, color: Colors.black87),
        )
            : null,
      ),
    );
  }

  Widget _buildBattleFieldGrid() {
    return Expanded(
      child: GridView.builder(
        shrinkWrap: true,
        itemCount: myGameclass1.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (context, index) {
          return _buildBattleFieldCard(myGameclass1[index]);
        },
      ),
    );
  }

  Widget _buildBattleFieldCard(Map<String, dynamic> data) {
    final emoji = data["text1"] as String? ?? '📚';
    final title = data["text"] as String? ?? 'Unknown';
    final color = data["color"] as Color? ?? Colors.blue.shade900;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const Selectplayers(),
          ),
        );
      },
      child: Card(
        elevation: 5,
        child: Container(
          height: 100,
          width: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(width: 0.5, color: Colors.black12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 35, fontWeight: FontWeight.bold),
              ),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}