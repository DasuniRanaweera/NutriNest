
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'meal_planner_screen.dart';
import 'recipe_library_screen.dart';
import 'kitchen_inventory_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool notificationsEnabled = true;

  final TextEditingController _nameController =
  TextEditingController();

  User? get currentUser => _auth.currentUser;

  @override
  void initState() {
    super.initState();
    _nameController.text = currentUser?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Edit profile information.
  void editProfile() {
    _nameController.text = currentUser?.displayName ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text('Edit Profile'),
          content: TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Enter your name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = _nameController.text.trim();

                if (name.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your name.'),
                    ),
                  );
                  return;
                }

                try {
                  await currentUser?.updateDisplayName(name);
                  await currentUser?.reload();

                  if (!mounted || !dialogContext.mounted) return;

                  setState(() {});
                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile updated successfully.'),
                    ),
                  );
                } catch (e) {
                  if (!mounted || !dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepForest,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Show food preference information.
  void showPreferences() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text(
            'Preferences',
            style: TextStyle(color: AppTheme.deepForest),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Diet Preference',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text('Choose your preferred diet.'),
              SizedBox(height: 15),
              Text(
                'Meal Plan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text('Manage your meal planning preferences.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Show application settings.
  void showAppSettings() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text('App Settings'),
          content: const Text(
            'NutriNest helps you plan meals, manage recipes '
                'and organise your kitchen.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Show help information.
  void showHelp() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text('Help & Support'),
          content: const Text(
            'Use NutriNest to manage your meals, recipes, '
                'kitchen inventory and shopping list.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Show application information.
  void showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'NutriNest',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.eco,
        color: AppTheme.botanicalGreen,
        size: 40,
      ),
      children: const [
        Text(
          'Plan, Cook, Save and Eat Healthy.',
        ),
      ],
    );
  }

  // Sign out of Firebase.
  Future<void> logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text('Log Out'),
          content: const Text(
            'Are you sure you want to log out?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepForest,
                foregroundColor: Colors.white,
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await _auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to log out: $e')),
      );
    }
  }

  // Navigate to another application screen.
  void navigateTo(int index) {
    Widget screen;

    switch (index) {
      case 0:
        screen = const HomeScreen();
        break;
      case 1:
        screen = const MealPlannerScreen();
        break;
      case 2:
        screen = const RecipeLibraryScreen();
        break;
      case 3:
        screen = const KitchenInventoryScreen();
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;

    final String displayName =
    user?.displayName?.isNotEmpty == true
        ? user!.displayName!
        : 'NutriNest User';

    final String email = user?.email ?? 'No email available';

    return Scaffold(
      backgroundColor: AppTheme.warmCream,

      body: SafeArea(
        child: Column(
          children: [
            // Main profile page content.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Botanical profile header.
                    Container(
                      height: 190,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppTheme.softSage,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                      ),
                      child: Stack(
                        children: [
                          const Positioned(
                            top: -30,
                            left: -15,
                            child: Icon(
                              Icons.eco,
                              size: 125,
                              color: Color(0xFFD5E6C9),
                            ),
                          ),
                          const Positioned(
                            top: 5,
                            right: 15,
                            child: Icon(
                              Icons.spa,
                              size: 85,
                              color: Color(0xFFB6D5A8),
                            ),
                          ),
                          const Positioned(
                            bottom: 0,
                            right: 100,
                            child: Icon(
                              Icons.eco,
                              size: 70,
                              color: Color(0xFFD5E6C9),
                            ),
                          ),

                          // Profile information.
                          Positioned(
                            left: 20,
                            right: 15,
                            bottom: 22,
                            child: Row(
                              children: [
                                Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 43,
                                      backgroundColor: Colors.white,
                                      child: const Icon(
                                        Icons.person,
                                        size: 48,
                                        color: AppTheme.botanicalGreen,
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: CircleAvatar(
                                        radius: 15,
                                        backgroundColor: Colors.white,
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          iconSize: 16,
                                          onPressed: editProfile,
                                          icon: const Icon(
                                            Icons.edit,
                                            color:
                                            AppTheme.botanicalGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(width: 15),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'My Profile',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.deepForest,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.deepForest,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Profile options.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        18,
                        16,
                        18,
                        20,
                      ),
                      child: Column(
                        children: [
                          profileOption(
                            icon: Icons.person_outline,
                            title: 'Edit Profile',
                            subtitle: 'Update your personal information',
                            onTap: editProfile,
                          ),

                          const SizedBox(height: 9),

                          profileOption(
                            icon: Icons.restaurant_menu,
                            title: 'Preferences',
                            subtitle: 'Diet, calorie goal, meal plan',
                            onTap: showPreferences,
                          ),

                          const SizedBox(height: 9),

                          // Notification setting.
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.notifications_none,
                                  color: AppTheme.botanicalGreen,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Notifications',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.deepForest,
                                    ),
                                  ),
                                ),
                                Switch(
                                  value: notificationsEnabled,
                                  activeThumbColor:
                                  AppTheme.botanicalGreen,
                                  onChanged: (value) {
                                    setState(() {
                                      notificationsEnabled = value;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 9),

                          profileOption(
                            icon: Icons.settings_outlined,
                            title: 'App Settings',
                            onTap: showAppSettings,
                          ),

                          const SizedBox(height: 9),

                          profileOption(
                            icon: Icons.help_outline,
                            title: 'Help & Support',
                            onTap: showHelp,
                          ),

                          const SizedBox(height: 9),

                          profileOption(
                            icon: Icons.info_outline,
                            title: 'About NutriNest',
                            onTap: showAbout,
                          ),

                          const SizedBox(height: 18),

                          // Logout button.
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: logout,
                              icon: const Icon(Icons.logout),
                              label: const Text(
                                'Log Out',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.naturalBeige,
                                foregroundColor: AppTheme.deepForest,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom navigation.
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFEAEAEA)),
                ),
              ),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                currentIndex: 4,
                selectedItemColor: AppTheme.botanicalGreen,
                unselectedItemColor: Colors.grey,
                backgroundColor: Colors.white,
                elevation: 0,
                selectedFontSize: 11,
                unselectedFontSize: 10,
                onTap: navigateTo,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_month_outlined),
                    label: 'Meals',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.restaurant_menu),
                    label: 'Recipes',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.inventory_2_outlined),
                    label: 'Inventory',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable profile option card.
  Widget profileOption({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 11,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 23,
                color: AppTheme.botanicalGreen,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.deepForest,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.deepForest,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
