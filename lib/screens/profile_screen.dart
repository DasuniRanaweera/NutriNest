import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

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
  String? _profileImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _nameController =
  TextEditingController();

  User? get currentUser => _auth.currentUser;

  @override
  void initState() {
    super.initState();
    _nameController.text = currentUser?.displayName ?? '';
    _loadProfilePhoto();
  }

  // Load the saved profile photo for the signed-in user.
  Future<void> _loadProfilePhoto() async {
    final user = currentUser;
    if (user == null) return;

    final preferences = await SharedPreferences.getInstance();
    final savedPath = preferences.getString('profile_photo_${user.uid}');

    if (savedPath != null && await File(savedPath).exists() && mounted) {
      setState(() {
        _profileImagePath = savedPath;
      });
    }
  }

  // Open the phone gallery and save the selected photo path.
  Future<void> _chooseProfilePhoto() async {
    try {
      final XFile? selectedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (selectedImage == null) return;

      final user = currentUser;
      if (user == null) return;

      // Copy the selected photo into app storage so it is not lost
      // when the gallery picker temporary file is cleared.
      final appDirectory = await getApplicationDocumentsDirectory();
      final photoDirectory = Directory(
        '${appDirectory.path}/profile_photos',
      );
      if (!await photoDirectory.exists()) {
        await photoDirectory.create(recursive: true);
      }

      final fileExtension = selectedImage.name.contains('.')
          ? selectedImage.name.split('.').last
          : 'jpg';
      final savedFile = File(
        '${photoDirectory.path}/profile_${user.uid}_${DateTime.now().millisecondsSinceEpoch}.$fileExtension',
      );
      await File(selectedImage.path).copy(savedFile.path);

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'profile_photo_${user.uid}',
        savedFile.path,
      );

      if (!mounted) return;
      setState(() {
        _profileImagePath = savedFile.path;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select photo: $e')),
      );
    }
  }

  // Remove the saved photo and return to the default person icon.
  Future<void> _removeProfilePhoto() async {
    final user = currentUser;
    if (user == null) return;

    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('profile_photo_${user.uid}');

    if (!mounted) return;
    setState(() {
      _profileImagePath = null;
    });
  }

  // Show photo actions when the customer taps the avatar edit icon.
  void _showProfilePhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: AppTheme.botanicalGreen),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _chooseProfilePhoto();
                },
              ),
              if (_profileImagePath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline,
                      color: AppTheme.botanicalGreen),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _removeProfilePhoto();
                  },
                ),
              ListTile(
                leading: const Icon(Icons.close, color: AppTheme.deepForest),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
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
        screen = HomeScreen();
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
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      'assets/images/onboarding/login_register_background.png',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Botanical profile header.
                      Container(
                        height: 220,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color:  Color(0xDDE8F2E5),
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
                                        radius: 49,
                                        backgroundColor: Colors.white,
                                        backgroundImage: _profileImagePath != null
                                            ? FileImage(File(_profileImagePath!))
                                            : null,
                                        child: _profileImagePath == null
                                            ? const Icon(
                                          Icons.person,
                                          size: 56,
                                          color: AppTheme.botanicalGreen,
                                        )
                                            : null,
                                      ),
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: CircleAvatar(
                                          radius: 18,
                                          backgroundColor: Colors.white,
                                          child: IconButton(
                                            padding: EdgeInsets.zero,
                                            iconSize: 20,
                                            onPressed: _showProfilePhotoOptions,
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
                                            fontSize: 25,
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
                                            fontSize: 19,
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
                                            fontSize: 14,
                                            color: Colors.black87,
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
                          20,
                          18,
                          26,
                        ),
                        child: Column(
                          children: [
                            profileOption(
                              icon: Icons.person_outline,
                              title: 'Edit Profile',
                              subtitle: 'Update your personal information',
                              onTap: editProfile,
                            ),

                            const SizedBox(height: 13),

                            profileOption(
                              icon: Icons.restaurant_menu,
                              title: 'Preferences',
                              subtitle: 'Diet, calorie goal, meal plan',
                              onTap: showPreferences,
                            ),

                            const SizedBox(height: 13),

                            // Notification setting.
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 14,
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
                                    size: 31,
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Notifications',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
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

                            const SizedBox(height: 13),

                            profileOption(
                              icon: Icons.settings_outlined,
                              title: 'App Settings',
                              onTap: showAppSettings,
                            ),

                            const SizedBox(height: 13),

                            profileOption(
                              icon: Icons.help_outline,
                              title: 'Help & Support',
                              onTap: showHelp,
                            ),

                            const SizedBox(height: 13),

                            profileOption(
                              icon: Icons.info_outline,
                              title: 'About NutriNest',
                              onTap: showAbout,
                            ),

                            const SizedBox(height: 18),

                            // Logout button.
                            SizedBox(
                              width: double.infinity,
                              height: 60,
                              child: ElevatedButton.icon(
                                onPressed: logout,
                                icon: const Icon(Icons.logout, size: 25),
                                label: const Text(
                                  'Log Out',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF123D2B),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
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
                selectedFontSize: 13,
                unselectedFontSize: 12,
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
            horizontal: 16,
            vertical: 17,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 31,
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
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.deepForest,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.deepForest,
                size: 29,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
