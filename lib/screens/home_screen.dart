
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

import 'meal_planner_screen.dart';
import 'recipe_library_screen.dart';
import 'kitchen_inventory_screen.dart';
import 'shopping_list_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Opens the Meal Planner.
  Future<void> openMealPlanner(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MealPlannerScreen(),
      ),
    );
  }

  // Opens the Recipe Library.
  Future<void> openRecipes(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RecipeLibraryScreen(),
      ),
    );
  }

  // Opens Kitchen Inventory.
  Future<void> openKitchenInventory(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const KitchenInventoryScreen(),
      ),
    );
  }

  // Opens Shopping List.
  Future<void> openShoppingList(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ShoppingListScreen(),
      ),
    );
  }

  // Opens Profile.
  Future<void> openProfile(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  // Displays a message for sections not connected yet.
  void showComingSoon(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section section will be connected later.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex =
        context.watch<AppProvider>().selectedIndex;

    return Scaffold(
      backgroundColor: AppTheme.warmCream,

      // App bar.
      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'NutriNest',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              showComingSoon(context, 'Notifications');
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Dashboard content.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hello, Welcome!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Plan your meals and manage your kitchen.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Your Kitchen Overview',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),

            const SizedBox(height: 15),

            // First row of summary cards.
            Row(
              children: [
                Expanded(
                  child: summaryCard(
                    'Meal Plans',
                    '3',
                    Icons.calendar_month,
                    onTap: () => openMealPlanner(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard(
                    'Recipes',
                    '12',
                    Icons.menu_book,
                    onTap: () => openRecipes(context),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Second row of summary cards.
            Row(
              children: [
                Expanded(
                  child: summaryCard(
                    'Ingredients',
                    '8',
                    Icons.kitchen,
                    onTap: () => openKitchenInventory(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard(
                    'Shopping List',
                    '5',
                    Icons.shopping_cart_outlined,
                    onTap: () => openShoppingList(context),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              "Today's Meals",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),

            const SizedBox(height: 15),

            // Breakfast card.
            mealCard(
              'Breakfast',
              'Healthy vegetable sandwich',
              Icons.breakfast_dining,
              onTap: () => openMealPlanner(context),
            ),

            const SizedBox(height: 12),

            // Lunch card.
            mealCard(
              'Lunch',
              'Rice and vegetable curry',
              Icons.lunch_dining,
              onTap: () => openMealPlanner(context),
            ),

            const SizedBox(height: 12),

            // Dinner card.
            mealCard(
              'Dinner',
              'Fresh vegetable salad',
              Icons.dinner_dining,
              onTap: () => openMealPlanner(context),
            ),

            const SizedBox(height: 28),

            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),

            const SizedBox(height: 15),

            // Add Meal button.
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  openMealPlanner(context);
                },
                icon: const Icon(Icons.add),
                label: const Text('Add a Meal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.deepForest,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Manage Shopping List button.
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  openShoppingList(context);
                },
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Manage Shopping List'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.deepForest,
                  side: const BorderSide(
                    color: AppTheme.botanicalGreen,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),

      // Bottom navigation.
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.botanicalGreen,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        currentIndex: selectedIndex,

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
            icon: Icon(Icons.calendar_month),
            label: 'Meals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: 'Recipes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.kitchen),
            label: 'Kitchen',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // Reusable clickable summary card.
  Widget summaryCard(
      String title,
      String count,
      IconData icon, {
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.softSage,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 28,
              color: AppTheme.botanicalGreen,
            ),
            const SizedBox(height: 12),
            Text(
              count,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.deepForest,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable clickable meal card.
  Widget mealCard(
      String title,
      String description,
      IconData icon, {
        required VoidCallback onTap,
      }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.softSage,
                child: Icon(
                  icon,
                  color: AppTheme.botanicalGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.deepForest,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppTheme.botanicalGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
