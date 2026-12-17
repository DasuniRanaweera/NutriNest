
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'meal_planner_screen.dart';
import 'recipe_library_screen.dart';
import 'kitchen_inventory_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Opens the Meal Planner.
  void openMealPlanner(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MealPlannerScreen(),
      ),
    );
  }

  // Opens the Recipe Library.
  void openRecipes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RecipeLibraryScreen(),
      ),
    );
  }

  // Opens Kitchen Inventory.
  void openKitchenInventory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const KitchenInventoryScreen(),
      ),
    );
  }

  // Displays a message for screens not connected yet.
  void showComingSoon(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section section will be connected later.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard(
                    'Recipes',
                    '12',
                    Icons.menu_book,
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
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard(
                    'Shopping List',
                    '5',
                    Icons.shopping_cart_outlined,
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
            ),

            const SizedBox(height: 12),

            // Lunch card.
            mealCard(
              'Lunch',
              'Rice and vegetable curry',
              Icons.lunch_dining,
            ),

            const SizedBox(height: 12),

            // Dinner card.
            mealCard(
              'Dinner',
              'Fresh vegetable salad',
              Icons.dinner_dining,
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

            // Shopping List button.
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  showComingSoon(context, 'Shopping List');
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
        currentIndex: 0,

        onTap: (index) {
          if (index == 0) {
            // Already on Home.
          } else if (index == 1) {
            // Open Meal Planner.
            openMealPlanner(context);
          } else if (index == 2) {
            // Open Recipe Library.
            openRecipes(context);
          } else if (index == 3) {
            // Open Kitchen Inventory.
            openKitchenInventory(context);
          } else if (index == 4) {
            // Profile is not connected yet.
            showComingSoon(context, 'Profile');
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

  // Dashboard summary card.
  Widget summaryCard(
      String title,
      String count,
      IconData icon,
      ) {
    return Container(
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
    );
  }

  // Today's meal card.
  Widget mealCard(
      String title,
      String description,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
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
    );
  }
}
