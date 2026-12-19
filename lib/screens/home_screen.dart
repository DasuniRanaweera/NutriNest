
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

import 'meal_planner_screen.dart';
import 'recipe_library_screen.dart';
import 'kitchen_inventory_screen.dart';
import 'shopping_list_screen.dart';
import 'profile_screen.dart';
import 'offline_sync_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final FirestoreService firestoreService = FirestoreService();

  // ------------------------------------------
  // NAVIGATION FUNCTIONS
  // ------------------------------------------

  Future<void> openMealPlanner(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MealPlannerScreen(),
      ),
    );
  }

  Future<void> openRecipes(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RecipeLibraryScreen(),
      ),
    );
  }

  Future<void> openKitchenInventory(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const KitchenInventoryScreen(),
      ),
    );
  }

  Future<void> openShoppingList(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ShoppingListScreen(),
      ),
    );
  }

  Future<void> openProfile(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  Future<void> openOfflineSync(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const OfflineSyncScreen(),
      ),
    );
  }

  // ------------------------------------------
  // NOTIFICATION MESSAGE
  // ------------------------------------------

  void showComingSoon(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section feature will be available soon.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ------------------------------------------
  // MENU OPTIONS
  // ------------------------------------------

  void showMenuOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'NutriNest Menu',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),

                const SizedBox(height: 15),

                menuOption(
                  sheetContext,
                  icon: Icons.calendar_month_rounded,
                  title: 'Meal Planner',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    openMealPlanner(context);
                  },
                ),

                menuOption(
                  sheetContext,
                  icon: Icons.menu_book_rounded,
                  title: 'Recipe Library',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    openRecipes(context);
                  },
                ),

                menuOption(
                  sheetContext,
                  icon: Icons.kitchen_rounded,
                  title: 'Kitchen Inventory',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    openKitchenInventory(context);
                  },
                ),

                menuOption(
                  sheetContext,
                  icon: Icons.shopping_cart_rounded,
                  title: 'Shopping List',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    openShoppingList(context);
                  },
                ),

                menuOption(
                  sheetContext,
                  icon: Icons.person_outline_rounded,
                  title: 'Profile',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    openProfile(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget menuOption(
      BuildContext context, {
        required IconData icon,
        required String title,
        required VoidCallback onTap,
      }) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppTheme.botanicalGreen,
        size: 29,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppTheme.deepForest,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppTheme.botanicalGreen,
      ),
      onTap: onTap,
    );
  }

  // ------------------------------------------
  // DATE FUNCTIONS
  // ------------------------------------------

  // Get today's date in yyyy-MM-dd format.
  String getTodayDateKey() {
    final today = DateTime.now();

    final year = today.year.toString().padLeft(4, '0');
    final month = today.month.toString().padLeft(2, '0');
    final day = today.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Convert a saved date into its weekday name.
  String formatMealDay(String plannedDate) {
    final date = DateTime.tryParse(plannedDate);

    if (date == null) {
      return '';
    }

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return weekdays[date.weekday - 1];
  }

  // Set Breakfast before Lunch and Dinner.
  int getCategoryOrder(String category) {
    switch (category.trim().toLowerCase()) {
      case 'breakfast':
        return 1;

      case 'lunch':
        return 2;

      case 'dinner':
        return 3;

      default:
        return 4;
    }
  }

  // ------------------------------------------
  // RECIPE IMAGE FUNCTIONS
  // ------------------------------------------

  // Find the correct recipe image using the meal name.
  String? findRecipeImage(String mealName) {
    final name = mealName
        .trim()
        .toLowerCase()
        .replaceAll('&', 'and')
        .replaceAll(RegExp(r'[^a-z0-9]'), '');

    // Available recipe images.
    final recipeImages = <String, String>{
      'bananaoatmeal':
      'assets/images/recipes/banana_oatmeal.png',

      'bananaoats':
      'assets/images/recipes/banana_oatmeal.png',

      'vegetablefriedrice':
      'assets/images/recipes/vegetable_fried_rice.png',

      'vegfriedrice':
      'assets/images/recipes/vegetable_fried_rice.png',

      'friedrice':
      'assets/images/recipes/vegetable_fried_rice.png',

      'avocadotoast':
      'assets/images/recipes/egg_avocado_toast.png',

      'eggavocadotoast':
      'assets/images/recipes/egg_avocado_toast.png',

      'grilledchickensalad':
      'assets/images/recipes/grilled_chicken_salad.png',

      'chickencurrywithrice':
      'assets/images/recipes/chicken_curry_with_rice.png',

      'vegetablepasta':
      'assets/images/recipes/vegetable_pasta.png',

      'vegpasta':
      'assets/images/recipes/vegetable_pasta.png',
    };

    // Check for an exact match.
    final exactMatch = recipeImages[name];

    if (exactMatch != null) {
      return exactMatch;
    }

    // Check for common name variations.
    for (final entry in recipeImages.entries) {
      if (name.contains(entry.key) && name.length >= 5) {
        return entry.value;
      }
    }

    return null;
  }

  // Load the matching recipe image.
  Widget buildMatchedRecipeImage(String mealName) {
    final imagePath = findRecipeImage(mealName);

    if (imagePath == null) {
      return buildMealImagePlaceholder();
    }

    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return buildMealImagePlaceholder();
      },
    );
  }

  // Load the saved image or use the recipe image fallback.
  Widget buildFoodImage({
    required String imagePath,
    required String mealName,
  }) {
    final savedPath = imagePath.trim();

    // First, try the saved image.
    if (savedPath.isNotEmpty) {
      // Load Flutter asset images.
      if (savedPath.startsWith('assets/')) {
        return Image.asset(
          savedPath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return buildMatchedRecipeImage(mealName);
          },
        );
      }

      // Load images stored on the device.
      return Image.file(
        File(savedPath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildMatchedRecipeImage(mealName);
        },
      );
    }

    // If there is no saved image, match using the meal name.
    return buildMatchedRecipeImage(mealName);
  }

  // Placeholder when no matching image is available.
  Widget buildMealImagePlaceholder() {
    return Container(
      color: AppTheme.softSage,
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_rounded,
        size: 42,
        color: AppTheme.botanicalGreen,
      ),
    );
  }

  // ------------------------------------------
  // HOME PAGE
  // ------------------------------------------

  @override
  Widget build(BuildContext context) {
    final selectedIndex =
        context.watch<AppProvider>().selectedIndex;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppTheme.deepForest,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.warmCream,

        body: Column(
          children: [
            // Green header.
            Container(
              width: double.infinity,
              color: AppTheme.deepForest,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    15,
                    8,
                    15,
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              showMenuOptions(context);
                            },
                            icon: const Icon(
                              Icons.menu_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),

                          const SizedBox(width: 8),

                          const Expanded(
                            child: Text(
                              'NutriNest',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              showComingSoon(
                                context,
                                'Notifications',
                              );
                            },
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ],
                      ),

                      const Padding(
                        padding: EdgeInsets.only(
                          left: 16,
                          top: 5,
                        ),
                        child: Text(
                          'PLAN  •  COOK  •  SAVE  •  EAT HEALTHY',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Scrollable Home Page content.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  22,
                  20,
                  25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome section.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hello,\nWelcome!',
                                style: TextStyle(
                                  fontSize: 30,
                                  height: 1.12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.deepForest,
                                ),
                              ),

                              const SizedBox(height: 10),

                              const Text(
                                'Plan your meals and manage your kitchen.',
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.4,
                                  color: Colors.black54,
                                ),
                              ),

                              const SizedBox(height: 13),

                              Container(
                                width: 100,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppTheme.botanicalGreen,
                                  borderRadius:
                                  BorderRadius.circular(5),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Food basket illustration.
                        Expanded(
                          flex: 5,
                          child: Container(
                            height: 145,
                            decoration: BoxDecoration(
                              color: AppTheme.softSage,
                              borderRadius:
                              BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.all(7),
                            child: Image.asset(
                              'assets/images/food_basket_illustration.png',
                              fit: BoxFit.contain,
                              errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                  ) {
                                return const Icon(
                                  Icons.shopping_basket_rounded,
                                  size: 75,
                                  color: AppTheme.botanicalGreen,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 29),

                    // Kitchen overview heading.
                    const Row(
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor:
                          AppTheme.botanicalGreen,
                          child: Icon(
                            Icons.home_rounded,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),

                        SizedBox(width: 11),

                        Expanded(
                          child: Text(
                            'Your Kitchen Overview',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // First row of statistic cards.
                    Row(
                      children: [
                        Expanded(
                          child: buildCountCard(
                            collectionName: 'mealPlans',
                            title: 'Meal Plans',
                            icon: Icons.calendar_month_rounded,
                            cardColor: const Color(0xFFE5F0E2),
                            iconColor: AppTheme.botanicalGreen,
                            onTap: () =>
                                openMealPlanner(context),
                          ),
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: buildCountCard(
                            collectionName: 'recipes',
                            title: 'Recipes',
                            icon: Icons.menu_book_rounded,
                            cardColor: const Color(0xFFF5EDCF),
                            iconColor: const Color(0xFF8A7435),
                            onTap: () => openRecipes(context),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Second row of statistic cards.
                    Row(
                      children: [
                        Expanded(
                          child: buildCountCard(
                            collectionName: 'ingredients',
                            title: 'Ingredients',
                            icon: Icons.kitchen_rounded,
                            cardColor: const Color(0xFFF8EBD0),
                            iconColor: const Color(0xFF98733C),
                            onTap: () =>
                                openKitchenInventory(context),
                          ),
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: buildCountCard(
                            collectionName: 'shoppingItems',
                            title: 'Shopping List',
                            icon: Icons.shopping_cart_rounded,
                            cardColor: const Color(0xFFE1EEE5),
                            iconColor: AppTheme.botanicalGreen,
                            onTap: () =>
                                openShoppingList(context),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Planned meals heading.
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 19,
                          backgroundColor:
                          AppTheme.botanicalGreen,
                          child: Icon(
                            Icons.restaurant_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),

                        const SizedBox(width: 11),

                        const Expanded(
                          child: Text(
                            'Your Planned Meals',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                        ),

                        TextButton(
                          onPressed: () =>
                              openMealPlanner(context),
                          child: const Row(
                            children: [
                              Text(
                                'View All',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.deepForest,
                                ),
                              ),

                              SizedBox(width: 3),

                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 20,
                                color: AppTheme.deepForest,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ----------------------------------
                    // LIVE MEALS FROM FIRESTORE
                    // ----------------------------------

                    StreamBuilder<
                        QuerySnapshot<Map<String, dynamic>>>(
                      stream: firestoreService.getRecords(
                        'mealPlans',
                      ),
                      builder: (context, snapshot) {
                        // Show an error message.
                        if (snapshot.hasError) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              'Unable to load planned meals.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black54,
                              ),
                            ),
                          );
                        }

                        // Show loading indicator.
                        if (snapshot.connectionState ==
                            ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.botanicalGreen,
                            ),
                          );
                        }

                        // Get all saved meals.
                        final allMeals =
                            snapshot.data?.docs ?? [];

                        // Today's date.
                        final todayKey = getTodayDateKey();

                        // Keep only upcoming meals with valid dates.
                        final upcomingMeals = allMeals.where(
                              (document) {
                            final data = document.data();

                            final plannedDate =
                                data['plannedDate']?.toString() ?? '';

                            final isValidDate = RegExp(
                              r'^\d{4}-\d{2}-\d{2}$',
                            ).hasMatch(plannedDate);

                            return isValidDate &&
                                plannedDate.compareTo(todayKey) >= 0;
                          },
                        ).toList();

                        // Sort by date and meal category.
                        upcomingMeals.sort((a, b) {
                          final dataA = a.data();
                          final dataB = b.data();

                          final dateA =
                              dataA['plannedDate']?.toString() ?? '';

                          final dateB =
                              dataB['plannedDate']?.toString() ?? '';

                          // Compare dates first.
                          final dateComparison =
                          dateA.compareTo(dateB);

                          if (dateComparison != 0) {
                            return dateComparison;
                          }

                          // If dates are the same, compare categories.
                          final categoryA =
                              dataA['category']?.toString() ?? '';

                          final categoryB =
                              dataB['category']?.toString() ?? '';

                          return getCategoryOrder(categoryA)
                              .compareTo(
                            getCategoryOrder(categoryB),
                          );
                        });

                        // Display only the next three meals.
                        final displayedMeals =
                        upcomingMeals.take(3).toList();

                        // Show an empty message when there are no meals.
                        if (displayedMeals.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.restaurant_menu_rounded,
                                  size: 48,
                                  color: AppTheme.botanicalGreen,
                                ),

                                SizedBox(height: 12),

                                Text(
                                  'No planned meals yet',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.deepForest,
                                  ),
                                ),

                                SizedBox(height: 7),

                                Text(
                                  'Add your meals using the Meal Planner.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        // Build the three meal cards.
                        return Column(
                          children: displayedMeals.map((document) {
                            final data = document.data();

                            final name =
                                data['name']?.toString() ??
                                    'Unnamed Meal';

                            final category =
                                data['category']?.toString() ??
                                    'Meal';

                            final plannedDate =
                                data['plannedDate']?.toString() ?? '';

                            final imagePath =
                                data['imagePath']?.toString() ?? '';

                            // Get weekday from the saved date.
                            final day = formatMealDay(plannedDate);

                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: 13,
                              ),
                              child: buildMealCard(
                                category: category,
                                mealName: name,
                                day: day,
                                imagePath: imagePath,
                                onTap: () {
                                  openMealPlanner(context);
                                },
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // Offline & Sync section.
                    InkWell(
                      onTap: () => openOfflineSync(context),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 19,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.softSage,
                          borderRadius:
                          BorderRadius.circular(18),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.sync_rounded,
                              color: AppTheme.botanicalGreen,
                              size: 27,
                            ),

                            SizedBox(width: 14),

                            Expanded(
                              child: Text(
                                'Offline & Sync',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppTheme.deepForest,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 18,
                              color: AppTheme.botanicalGreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // ----------------------------------
        // BOTTOM NAVIGATION
        // ----------------------------------

        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.botanicalGreen,
          unselectedItemColor: Colors.grey,
          currentIndex: selectedIndex,
          selectedFontSize: 14,
          unselectedFontSize: 13,

          onTap: (index) async {
            final appProvider = context.read<AppProvider>();

            appProvider.changeSelectedIndex(index);

            if (index == 1) {
              await openMealPlanner(context);
            } else if (index == 2) {
              await openRecipes(context);
            } else if (index == 3) {
              await openKitchenInventory(context);
            } else if (index == 4) {
              await openProfile(context);
            }

            if (context.mounted) {
              appProvider.changeSelectedIndex(0);
            }
          },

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
              icon: Icon(Icons.menu_book_outlined),
              label: 'Recipes',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.kitchen_outlined),
              label: 'Kitchen',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------
  // STATISTIC CARDS
  // ------------------------------------------

  Widget buildCountCard({
    required String collectionName,
    required String title,
    required IconData icon,
    required Color cardColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: firestoreService.getRecords(collectionName),
      builder: (context, snapshot) {
        String count = '...';

        if (snapshot.hasData) {
          count = snapshot.data!.docs.length.toString();
        } else if (snapshot.hasError) {
          count = '--';
        }

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(23),
          child: Container(
            height: 145,
            padding: const EdgeInsets.fromLTRB(
              16,
              15,
              16,
              15,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(23),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.deepForest.withValues(
                    alpha: 0.07,
                  ),
                  blurRadius: 11,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    icon,
                    size: 27,
                    color: iconColor,
                  ),
                ),

                const Spacer(),

                Text(
                  count,
                  style: const TextStyle(
                    fontSize: 30,
                    height: 1.1,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.deepForest,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------
  // PLANNED MEAL CARD
  // ------------------------------------------

  Widget buildMealCard({
    required String category,
    required String mealName,
    required String day,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.deepForest.withValues(
                  alpha: 0.06,
                ),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Food image.
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 94,
                  height: 88,
                  child: buildFoodImage(
                    imagePath: imagePath,
                    mealName: mealName,
                  ),
                ),
              ),

              const SizedBox(width: 15),

              // Meal information.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      category.isEmpty ? 'Meal' : category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepForest,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      day.isEmpty
                          ? mealName
                          : '$mealName • $day',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.3,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.botanicalGreen,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
