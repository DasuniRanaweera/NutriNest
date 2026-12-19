import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../models/recipe.dart';
import '../services/firestore_service.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailsScreen({
    super.key,
    required this.recipe,
  });

  @override
  State<RecipeDetailsScreen> createState() =>
      _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState
    extends State<RecipeDetailsScreen> {
  final FirestoreService firestoreService = FirestoreService();

  int selectedTab = 0;
  final Set<int> checkedIngredients = {};

  List<String> get ingredientList {
    return widget.recipe.ingredients
        .split(RegExp(r'[,;\n]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  Widget buildRecipeImage() {
    final path = widget.recipe.imagePath;

    if (path.isEmpty) {
      return Image.asset(
        'assets/images/meals/chicken_salad.png',
        width: double.infinity,
        height: 260,
        fit: BoxFit.cover,
      );
    }

    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: double.infinity,
        height: 260,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.restaurant, size: 70);
        },
      );
    }

    return Image.file(
      File(path),
      width: double.infinity,
      height: 260,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 260,
          color: AppTheme.softSage,
          child: const Icon(
            Icons.restaurant,
            size: 70,
            color: AppTheme.botanicalGreen,
          ),
        );
      },
    );
  }

  String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _weekdayName(int weekday) {
    const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return names[weekday - 1];
  }

  Future<void> addToMealPlan() async {
    String? selectedCategory;
    final recipeCategory = widget.recipe.category.trim().toLowerCase();
    if (recipeCategory == 'breakfast') {
      selectedCategory = 'Breakfast';
    } else if (recipeCategory == 'lunch') {
      selectedCategory = 'Lunch';
    } else if (recipeCategory == 'dinner') {
      selectedCategory = 'Dinner';
    }
    DateTime selectedDate = DateTime.now();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              backgroundColor: AppTheme.warmCream,
              title: const Text(
                'Add to Meal Plan',
                style: TextStyle(
                  color: AppTheme.deepForest,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Meal Category',
                    ),
                    hint: const Text('Choose a meal category'),
                    items: [
                      'Breakfast',
                      'Lunch',
                      'Dinner',
                    ].map((value) {
                      return DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        updateDialog(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppTheme.deepForest,
                              onPrimary: Colors.white,
                              surface: AppTheme.warmCream,
                              onSurface: AppTheme.deepForest,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        updateDialog(() {
                          selectedDate = DateTime(picked.year, picked.month, picked.day);
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Planned Date',
                        prefixIcon: Icon(Icons.calendar_month),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        '${selectedDate.day.toString().padLeft(2, '0')}/'
                            '${selectedDate.month.toString().padLeft(2, '0')}/'
                            '${selectedDate.year}',
                      ),
                    ),
                  ),
                ],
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
                    if (selectedCategory == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please choose Breakfast, Lunch or Dinner.'),
                        ),
                      );
                      return;
                    }
                    Navigator.pop(dialogContext, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.deepForest,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Add Meal'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true || !mounted) return;

    try {
      await firestoreService.addRecord(
        'mealPlans',
        {
          'name': widget.recipe.name,
          'category': selectedCategory!,
          'day': _weekdayName(selectedDate.weekday),
          'plannedDate': _dateKey(selectedDate),
          'imagePath': widget.recipe.imagePath,
          'prepTime': widget.recipe.prepTime,
          'calories': widget.recipe.calories,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recipe added to Meal Planner.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to add meal: $error'),
        ),
      );
    }
  }

  Widget buildInfoCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: AppTheme.softSage,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppTheme.botanicalGreen,
              size: 25,
            ),
            const SizedBox(height: 7),
            Text(
              value.isEmpty ? '--' : value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildIngredients() {
    final items = ingredientList;

    if (items.isEmpty) {
      return const Text('No ingredients added yet.');
    }

    return Column(
      children: List.generate(items.length, (index) {
        final isChecked = checkedIngredients.contains(index);

        return CheckboxListTile(
          value: isChecked,
          activeColor: AppTheme.botanicalGreen,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
          ),
          title: Text(
            items[index],
            style: TextStyle(
              fontSize: 17,
              color: AppTheme.deepForest,
              decoration: isChecked
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
          onChanged: (value) {
            setState(() {
              if (value == true) {
                checkedIngredients.add(index);
              } else {
                checkedIngredients.remove(index);
              }
            });
          },
        );
      }),
    );
  }

  Widget buildInstructions() {
    final steps = widget.recipe.instructions
        .split(RegExp(r'\n+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    if (steps.isEmpty) {
      return const Text('No instructions added yet.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.botanicalGreen,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  steps[index],
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: AppTheme.deepForest,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppTheme.deepForest,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: buildRecipeImage(),
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.favorite_border),
                tooltip: 'Favourite',
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepForest,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.botanicalGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      recipe.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      buildInfoCard(
                        recipe.prepTime,
                        'Prep Time',
                        Icons.access_time,
                      ),
                      buildInfoCard(
                        recipe.calories.isEmpty
                            ? ''
                            : '${recipe.calories} kcal',
                        'Calories',
                        Icons.local_fire_department,
                      ),
                      buildInfoCard(
                        recipe.servings,
                        'Servings',
                        Icons.people_outline,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: buildTabButton(
                          'Ingredients',
                          0,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: buildTabButton(
                          'Instructions',
                          1,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: selectedTab == 0
                        ? buildIngredients()
                        : buildInstructions(),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: addToMealPlan,
                      icon: const Icon(Icons.calendar_month),
                      label: const Text(
                        'Add to Meal Plan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.deepForest,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTabButton(String title, int index) {
    final isSelected = selectedTab == index;

    return ElevatedButton(
      onPressed: () {
        setState(() {
          selectedTab = index;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? AppTheme.deepForest
            : AppTheme.softSage,
        foregroundColor: isSelected
            ? Colors.white
            : AppTheme.deepForest,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
      child: Text(title),
    );
  }
}

