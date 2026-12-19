import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_theme.dart';
import '../services/firestore_service.dart';
import 'add_meal_screen.dart';

class MealPlan {
  final String? id;
  final String name;
  final String category;
  final String day;
  final String imagePath;
  final String prepTime;
  final String calories;
  final String plannedDate;
  final String description;

  MealPlan({
    this.id,
    required this.name,
    required this.category,
    required this.day,
    this.imagePath = '',
    this.prepTime = '',
    this.calories = '',
    this.plannedDate = '',
    this.description = '',
  });
}

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  final FirestoreService firestoreService = FirestoreService();
  final String collectionName = 'mealPlans';

  int selectedDayIndex = DateTime.now().weekday - 1;
  int weekOffset = 0;

  final List<String> days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  DateTime get mondayOfSelectedWeek {
    final today = DateTime.now();
    final monday = today.subtract(
      Duration(days: today.weekday - 1),
    );

    return DateTime(
      monday.year,
      monday.month,
      monday.day,
    ).add(Duration(days: weekOffset * 7));
  }

  DateTime get selectedDate {
    return mondayOfSelectedWeek.add(
      Duration(days: selectedDayIndex),
    );
  }

  String get selectedDay => days[selectedDayIndex];

  String dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String formatDate(DateTime date) {
    return date.day.toString().padLeft(2, '0');
  }

  String get monthYear {
    final first = mondayOfSelectedWeek;
    final last = first.add(const Duration(days: 6));

    if (first.month == last.month) {
      return '${monthName(first.month)} ${first.year}';
    }

    if (first.year == last.year) {
      return '${monthName(first.month)} - ${monthName(last.month)} ${last.year}';
    }

    return '${monthName(first.month)} ${first.year} - ${monthName(last.month)} ${last.year}';
  }

  String monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];

    return months[month - 1];
  }

  // Match each meal name to the correct image in assets/images/recipes/.
  String? findRecipeImage(String mealName) {
    final normalizedName = mealName
        .trim()
        .toLowerCase()
        .replaceAll('&', 'and')
        .replaceAll(RegExp(r'[^a-z0-9]'), '');

    const recipeImages = {
      'bananaoatmeal': 'assets/images/recipes/banana_oatmeal.png',
      'bananaoats': 'assets/images/recipes/banana_oatmeal.png',
      'oatmeal': 'assets/images/recipes/banana_oatmeal.png',
      'vegetablefriedrice': 'assets/images/recipes/vegetable_fried_rice.png',
      'vegitablefriedrice': 'assets/images/recipes/vegetable_fried_rice.png',
      'veggie fried rice': 'assets/images/recipes/vegetable_fried_rice.png',
      'veggiefriedrice': 'assets/images/recipes/vegetable_fried_rice.png',
      'vegfriedrice': 'assets/images/recipes/vegetable_fried_rice.png',
      'friedrice': 'assets/images/recipes/vegetable_fried_rice.png',
      'eggavocadotoast': 'assets/images/recipes/egg_avocado_toast.png',
      'avocadotoast': 'assets/images/recipes/egg_avocado_toast.png',
      'grilledchickensalad': 'assets/images/recipes/grilled_chicken_salad.png',
      'chickencurrywithrice': 'assets/images/recipes/chicken_curry_with_rice.png',
      'vegetablepasta': 'assets/images/recipes/vegetable_pasta.png',
      'vegpasta': 'assets/images/recipes/vegetable_pasta.png',
    };

    return recipeImages[normalizedName];
  }

  // Use the image that matches the meal name first. For meals without a
  // matching recipe, use their saved custom image if one exists.
  Widget buildMealImage(MealPlan meal) {
    final matchingRecipeImage = findRecipeImage(meal.name);
    final savedImagePath = meal.imagePath.trim();

    // Old category images are not reliable because they may show another meal.
    final isOldCategoryImage = savedImagePath.startsWith('assets/images/meals/');
    final imagePath = matchingRecipeImage ??
        (isOldCategoryImage ? '' : savedImagePath);

    if (imagePath.isEmpty) {
      return buildImageFallback();
    }

    return Image.asset(
      imagePath,
      width: 82,
      height: 76,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // If the matched recipe asset cannot load, try a valid saved image.
        if (matchingRecipeImage != null &&
            savedImagePath.isNotEmpty &&
            savedImagePath != matchingRecipeImage &&
            !isOldCategoryImage) {
          return Image.asset(
            savedImagePath,
            width: 82,
            height: 76,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => buildImageFallback(),
          );
        }
        return buildImageFallback();
      },
    );
  }

  Widget buildImageFallback() {
    return Container(
      width: 82,
      height: 76,
      color: AppTheme.softSage,
      child: const Icon(
        Icons.restaurant,
        color: AppTheme.botanicalGreen,
        size: 30,
      ),
    );
  }

  IconData categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'breakfast':
        return Icons.wb_sunny_outlined;
      case 'lunch':
        return Icons.wb_sunny;
      case 'dinner':
        return Icons.nightlight_round;
      default:
        return Icons.restaurant;
    }
  }

  Color categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'breakfast':
        return const Color(0xFFFFE8C7);
      case 'lunch':
        return AppTheme.softSage;
      case 'dinner':
        return const Color(0xFFE8E5F5);
      default:
        return AppTheme.softSage;
    }
  }

  Future<void> showMealDialog({MealPlan? meal}) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddMealScreen(
          defaultDate: meal?.plannedDate.isNotEmpty == true
              ? DateTime.tryParse(meal!.plannedDate) ?? selectedDate
              : selectedDate,
          initialMeal: meal == null
              ? null
              : {
            'name': meal.name,
            'category': meal.category,
            'plannedDate': meal.plannedDate,
            'description': meal.description,
            'imagePath': meal.imagePath,
            'prepTime': meal.prepTime,
            'calories': meal.calories,
          },
        ),
      ),
    );

    if (!mounted || result == null) return;

    try {
      final plannedDate = result['plannedDate'] ?? dateKey(selectedDate);
      final mealName = result['name']?.trim() ?? '';
      final matchingImage = findRecipeImage(mealName);

      final parsedDate = DateTime.parse(plannedDate);
      final dayName = days[parsedDate.weekday - 1];

      final data = {
        'name': mealName,
        'category': result['category'] ?? 'Breakfast',
        'day': dayName,
        'plannedDate': plannedDate,
        'description': result['description'] ?? '',
        'imagePath': matchingImage ?? (result['imagePath'] ?? ''),
        'prepTime': result['prepTime'] ?? meal?.prepTime ?? '',
        'calories': result['calories'] ?? meal?.calories ?? '',
      };

      if (meal == null) {
        await firestoreService.addRecord(collectionName, data);
      } else {
        await firestoreService.updateRecord(collectionName, meal.id!, data);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(meal == null
              ? 'Meal added successfully.'
              : 'Meal updated successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save meal: $error')),
      );
    }
  }

  Future<void> deleteMeal(MealPlan meal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.warmCream,
        title: const Text('Delete Meal'),
        content: Text('Delete ${meal.name} from your meal plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    try {
      await firestoreService.deleteRecord(
        collectionName,
        meal.id!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal deleted successfully.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete meal: $error')),
      );
    }
  }

  void showMealOptions(MealPlan meal) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('View Meal'),
              onTap: () {
                Navigator.pop(context);
                showMealDetails(meal);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit Meal'),
              onTap: () {
                Navigator.pop(context);
                showMealDialog(meal: meal);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              title: const Text(
                'Delete Meal',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                deleteMeal(meal);
              },
            ),
          ],
        ),
      ),
    );
  }

  void showMealDetails(MealPlan meal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.warmCream,
        title: Text(
          meal.name,
          style: const TextStyle(
            color: AppTheme.deepForest,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: buildMealImage(meal),
            ),
            const SizedBox(height: 15),
            Text('Category: ${meal.category}'),
            Text('Day: ${meal.day}'),
            if (meal.description.isNotEmpty)
              Text('Description: ${meal.description}'),
            if (meal.prepTime.isNotEmpty)
              Text('Preparation: ${meal.prepTime}'),
            if (meal.calories.isNotEmpty)
              Text('Calories: ${meal.calories} kcal'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget buildDaySelector() {
    return Row(
      children: List.generate(7, (index) {
        final date = mondayOfSelectedWeek.add(
          Duration(days: index),
        );
        final isSelected = selectedDayIndex == index;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedDayIndex = index;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.deepForest
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.deepForest
                      : const Color(0xFFE4DDCE),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    days[index].substring(0, 3),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : AppTheme.deepForest,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    formatDate(date),
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? Colors.white
                          : AppTheme.deepForest,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget buildMealCard(MealPlan meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFEAE4D9),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => showMealDetails(meal),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: buildMealImage(meal),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.deepForest,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        if (meal.prepTime.isNotEmpty) ...[
                          const Icon(
                            Icons.access_time,
                            size: 14,
                            color: AppTheme.botanicalGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            meal.prepTime,
                            style: const TextStyle(fontSize: 14, color: AppTheme.deepForest),
                          ),
                        ],
                        if (meal.prepTime.isNotEmpty &&
                            meal.calories.isNotEmpty)
                          const SizedBox(width: 10),
                        if (meal.calories.isNotEmpty) ...[
                          const Icon(
                            Icons.local_fire_department,
                            size: 14,
                            color: AppTheme.botanicalGreen,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${meal.calories} kcal',
                            style: const TextStyle(fontSize: 14, color: AppTheme.deepForest),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => showMealOptions(meal),
                icon: const Icon(
                  Icons.more_vert,
                  color: AppTheme.deepForest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCategorySection(
      String category,
      List<MealPlan> meals,
      ) {
    final categoryMeals = meals
        .where(
          (meal) =>
      meal.category.toLowerCase() == category.toLowerCase(),
    )
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                categoryIcon(category),
                color: AppTheme.botanicalGreen,
                size: 19,
              ),
              const SizedBox(width: 8),
              Text(
                category,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.deepForest,
                ),
              ),
              const Spacer(),
              Text(
                '${categoryMeals.length}',
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (categoryMeals.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No $category meals planned.',
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),
            )
          else
            ...categoryMeals.map(buildMealCard),
        ],
      ),
    );
  }

  Future<void> showUndatedMealsDialog(List<MealPlan> meals) async {
    final undatedMeals = meals
        .where((meal) => meal.plannedDate.isEmpty)
        .toList();

    if (undatedMeals.isEmpty) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.warmCream,
        title: const Text(
          'Assign dates to older meals',
          style: TextStyle(
            color: AppTheme.deepForest,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: undatedMeals.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final meal = undatedMeals[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  meal.name,
                  style: const TextStyle(
                    color: AppTheme.deepForest,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(meal.category),
                trailing: TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    showMealDialog(meal: meal);
                  },
                  child: const Text('Assign date'),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget buildUndatedMealsNotice(List<MealPlan> meals) {
    final undatedCount = meals.where((meal) => meal.plannedDate.isEmpty).length;
    if (undatedCount == 0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.softSage,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFC9DCCB)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.event_note_outlined,
            color: AppTheme.botanicalGreen,
            size: 23,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$undatedCount older ${undatedCount == 1 ? 'meal needs' : 'meals need'} a date',
              style: const TextStyle(
                color: AppTheme.deepForest,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => showUndatedMealsDialog(meals),
            child: const Text('Review'),
          ),
        ],
      ),
    );
  }

  Widget buildMealContent(List<MealPlan> meals) {
    if (meals.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.restaurant_menu,
              size: 40,
              color: AppTheme.botanicalGreen,
            ),
            SizedBox(height: 10),
            Text(
              'No meals planned for this day.',
              style: TextStyle(
                color: AppTheme.deepForest,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Tap Add Meal to plan your meals.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        buildCategorySection('Breakfast', meals),
        buildCategorySection('Lunch', meals),
        buildCategorySection('Dinner', meals),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Meal Planner',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: firestoreService.getRecords(collectionName),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load meal plans.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final meals = (snapshot.data?.docs ?? []).map((document) {
            final data = document.data();

            return MealPlan(
              id: document.id,
              name: data['name']?.toString() ?? '',
              category: data['category']?.toString() ?? '',
              day: data['day']?.toString() ?? '',
              imagePath: data['imagePath']?.toString() ?? '',
              prepTime: data['prepTime']?.toString() ?? '',
              calories: data['calories']?.toString() ?? '',
              plannedDate: data['plannedDate']?.toString() ?? '',
              description: data['description']?.toString() ?? '',
            );
          }).toList();

          // Only show meals saved for this exact calendar date.
          // Older records without plannedDate are intentionally not
          // displayed on every matching weekday. Edit them to assign a date.
          final visibleMeals = meals.where((meal) {
            return meal.plannedDate == dateKey(selectedDate);
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: AppTheme.botanicalGreen,
                      size: 28,
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Plan Your Meals',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.deepForest,
                        ),
                      ),
                    ),
                    Text(
                      '${visibleMeals.length} meals',
                      style: const TextStyle(
                        color: AppTheme.botanicalGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'Plan your meals for the week',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),


                // Calendar container: month navigation and date selector.
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                  decoration: BoxDecoration(
                    color: AppTheme.softSage,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFD2E2D2),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.deepForest.withValues(alpha: 0.07),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Previous week',
                            onPressed: () {
                              setState(() {
                                weekOffset--;
                              });
                            },
                            icon: const Icon(
                              Icons.chevron_left,
                              size: 28,
                              color: AppTheme.deepForest,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              monthYear,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.deepForest,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Next week',
                            onPressed: () {
                              setState(() {
                                weekOffset++;
                              });
                            },
                            icon: const Icon(
                              Icons.chevron_right,
                              size: 28,
                              color: AppTheme.deepForest,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      buildDaySelector(),
                    ],
                  ),
                ),
                const SizedBox(height: 23),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your Meals',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepForest,
                        ),
                      ),
                    ),
                    Text(
                      '${selectedDate.day} ${monthName(selectedDate.month)}',
                      style: const TextStyle(
                        color: AppTheme.botanicalGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),

                buildMealContent(visibleMeals),
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showMealDialog(),
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Meal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

