import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gameapp_skiezui/widget/notifier.dart';

import '../screens/login.dart';

class ProfileBottombar extends StatefulWidget {
  const ProfileBottombar({super.key});

  @override
  State<ProfileBottombar> createState() => _ProfileBottombarState();
}

class _ProfileBottombarState extends State<ProfileBottombar> {
  // Get current user ID safely
  String? getCurrentUserId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (e) {
      return null;
    }
  }

  // Sign out function
  Future<void> _signOut() async {
    try {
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
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error signing out: ${e.toString()}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = getCurrentUserId();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 18,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xff675b5b),
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _signOut,
            icon: const Icon(
              Icons.logout,
              color: Colors.white,
              size: 20,
            ),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: currentUserId != null
          ? StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("gameApp")
            .doc(currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {});
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('User data not found'),
            );
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>?;

          // Safely extract user data with fallbacks
          final userName = userData?['name'] as String? ?? 'Guest User';
          final userEmail = userData?['email'] as String? ?? 'No email provided';
          final userImage = userData?['image'] as String? ?? '';

          return _buildProfileContent(
            userName: userName,
            userEmail: userEmail,
            userImage: userImage,
          );
        },
      )
          : _buildGuestProfile(),
    );
  }

  Widget _buildProfileContent({
    required String userName,
    required String userEmail,
    required String userImage,
  }) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 10),
          _buildProfileHeader(userName, userEmail, userImage),
          const SizedBox(height: 8),
          _buildStatsRow(),
          const Divider(thickness: 1, height: 20),
          _buildSettingsList(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(String userName, String userEmail, String userImage) {
    return Column(
      children: [
        CircleAvatar(
          radius: 35,
          backgroundColor: Colors.grey.shade200,
          backgroundImage: userImage.isNotEmpty
              ? NetworkImage(userImage) as ImageProvider
              : null,
          child: userImage.isEmpty
              ? const Icon(Icons.person, size: 35, color: Colors.grey)
              : null,
        ),
        const SizedBox(height: 8),
        Text(
          userName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          userEmail,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatCard(
            icon: Icons.gamepad_outlined,
            value: "27",
            label: "Game wins",
            color: Colors.purple,
          ),
          _buildStatCard(
            icon: Icons.attach_money,
            value: "50",
            label: "Points",
            color: Colors.grey.shade700,
          ),
          _buildMedalCard(),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      height: 100,
      width: 100,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(width: 1, color: Colors.black12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 30,
            color: Colors.white,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedalCard() {
    return Container(
      height: 100,
      width: 100,
      decoration: BoxDecoration(
        color: Colors.brown.shade800,
        border: Border.all(width: 1, color: Colors.black12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            "assets/image/bronze-medal (1).png",
            height: 50,
            width: 50,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.emoji_events,
                size: 40,
                color: Colors.white,
              );
            },
          ),
          const SizedBox(height: 4),
          const Text(
            "Bronze",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList() {
    final settingsItems = [
      {
        'title': 'Notifications',
        'icon': '⏰',
        'onTap': () {
          // Handle notifications tap
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Notifications feature coming soon'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      },
      {
        'title': 'Settings',
        'icon': '🔑',
        'onTap': () {
          // Handle settings tap
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Settings feature coming soon'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      },
      {
        'title': 'Privacy',
        'icon': '🙈',
        'onTap': () {
          // Handle privacy tap
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Privacy feature coming soon'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      },
      {
        'title': 'Invite Friends',
        'icon': '🤝',
        'onTap': () {
          // Handle invite friends tap
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invite friends feature coming soon'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      },
      {
        'title': 'Feedback',
        'icon': '💬',
        'onTap': () {
          // Handle feedback tap
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Feedback feature coming soon'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      },
      {
        'title': 'About App',
        'icon': '📚',
        'onTap': () {
          // Handle about app tap
          _showAboutDialog();
        },
      },
    ];

    return Column(
      children: settingsItems.map((item) {
        return Column(
          children: [
            ListTile(
              onTap: item['onTap'] as VoidCallback,
              leading: Text(
                item['title'] as String,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              tileColor: Colors.white,
              trailing: Text(
                item['icon'] as String,
                style: const TextStyle(fontSize: 20),
              ),
              minTileHeight: 47,
            ),
            const Divider(thickness: 1, height: 1),
          ],
        );
      }).toList(),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('About App'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('GameApp SkiezUI'),
              SizedBox(height: 8),
              Text('Version: 1.0.0'),
              SizedBox(height: 8),
              Text('A fun quiz game to test your knowledge!'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGuestProfile() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 35,
            backgroundColor: Colors.grey,
            child: Icon(
              Icons.person,
              size: 35,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Guest User',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Not signed in',
            style: TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const Login(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff675b5b),
              foregroundColor: Colors.white,
              minimumSize: const Size(200, 45),
            ),
            child: const Text('Login'),
          ),
          const SizedBox(height: 20),
          const Divider(thickness: 1),
          _buildSettingsList(),
        ],
      ),
    );
  }
}