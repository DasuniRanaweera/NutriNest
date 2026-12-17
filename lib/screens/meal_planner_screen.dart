
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

// Meal plan data model.
class MealPlan {
  final String? id;
  final String name;
  final String category;
  final String day;

  MealPlan({
    this.id,
    required this.name,
    required this.category,
    required this.day,
  });
}

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() =>
      _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  final FirestoreService firestoreService = FirestoreService();

  // Collection name in Firestore.
  final String collectionName = 'mealPlans';

  // Opens the Add/Edit Meal dialog.
  Future<void> showMealDialog({MealPlan? meal}) async {
    final result = await showDialog<MealPlan>(
      context: context,
      builder: (dialogContext) {
        return MealPlanDialog(initialMeal: meal);
      },
    );

    if (!mounted || result == null) return;

    try {
      if (meal == null) {
        // Create a new meal.
        await firestoreService.addRecord(
          collectionName,
          {
            'name': result.name,
            'category': result.category,
            'day': result.day,
          },
        );
      } else {
        // Update an existing meal.
        await firestoreService.updateRecord(
          collectionName,
          meal.id!,
          {
            'name': result.name,
            'category': result.category,
            'day': result.day,
          },
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            meal == null
                ? 'Meal plan added successfully.'
                : 'Meal plan updated successfully.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save meal: $error')),
      );
    }
  }

  // Displays the details of a meal.
  void viewMeal(MealPlan meal) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            meal.name,
            style: const TextStyle(
              color: AppTheme.deepForest,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Meal Category',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.deepForest,
                ),
              ),
              const SizedBox(height: 5),
              Text(meal.category),
              const SizedBox(height: 15),
              const Text(
                'Planned Day',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.deepForest,
                ),
              ),
              const SizedBox(height: 5),
              Text(meal.day),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Close',
                style: TextStyle(
                  color: AppTheme.botanicalGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Deletes a meal after confirmation.
  Future<void> deleteMeal(MealPlan meal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text(
            'Delete Meal',
            style: TextStyle(
              color: AppTheme.deepForest,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this meal plan?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    try {
      await firestoreService.deleteRecord(
        collectionName,
        meal.id!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meal plan deleted successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete meal: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        title: const Text(
          'Meal Planner',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plan Your Meals',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Organise your weekly meals with NutriNest.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 22),

            // Planned meals summary.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.softSage,
                borderRadius: BorderRadius.circular(16),
              ),
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: firestoreService.getRecords(collectionName),
                builder: (context, snapshot) {
                  final mealCount =
                  snapshot.hasData ? snapshot.data!.docs.length : 0;

                  return Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: AppTheme.botanicalGreen,
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Planned Meals',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.deepForest,
                            ),
                          ),
                          Text(
                            '$mealCount meals added',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Your Meal Plans',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepForest,
              ),
            ),
            const SizedBox(height: 12),

            // Meal plans from Firestore.
            Expanded(
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: firestoreService.getRecords(collectionName),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Unable to load meal plans.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final documents = snapshot.data?.docs ?? [];

                  if (documents.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            size: 65,
                            color: AppTheme.botanicalGreen.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'No meal plans yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tap the button below to add your first meal.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: documents.length,
                    itemBuilder: (context, index) {
                      final document = documents[index];
                      final data = document.data();

                      final meal = MealPlan(
                        id: document.id,
                        name: data['name']?.toString() ?? '',
                        category:
                        data['category']?.toString() ?? '',
                        day: data['day']?.toString() ?? '',
                      );

                      return Card(
                        color: Colors.white,
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),

                          // Tap the card to view details.
                          onTap: () {
                            viewMeal(meal);
                          },

                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.softSage,
                            child: Icon(
                              Icons.restaurant,
                              color: AppTheme.botanicalGreen,
                            ),
                          ),

                          title: Text(
                            meal.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),

                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${meal.category} • ${meal.day}',
                              style: const TextStyle(
                                color: Colors.black54,
                              ),
                            ),
                          ),

                          // View, Edit and Delete menu.
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'view') {
                                viewMeal(meal);
                              } else if (value == 'edit') {
                                showMealDialog(meal: meal);
                              } else if (value == 'delete') {
                                deleteMeal(meal);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'view',
                                child: Text('View'),
                              ),
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // Add meal button.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showMealDialog(),
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Meal'),
      ),
    );
  }
}

// Separate dialog widget.
// It manages its own TextEditingControllers.
class MealPlanDialog extends StatefulWidget {
  final MealPlan? initialMeal;

  const MealPlanDialog({
    super.key,
    this.initialMeal,
  });

  @override
  State<MealPlanDialog> createState() => _MealPlanDialogState();
}

class _MealPlanDialogState extends State<MealPlanDialog> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController categoryController;
  late TextEditingController dayController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.initialMeal?.name ?? '',
    );

    categoryController = TextEditingController(
      text: widget.initialMeal?.category ?? '',
    );

    dayController = TextEditingController(
      text: widget.initialMeal?.day ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    dayController.dispose();

    super.dispose();
  }

  // Saves the meal details.
  void saveMeal() {
    if (formKey.currentState!.validate()) {
      final meal = MealPlan(
        name: nameController.text.trim(),
        category: categoryController.text.trim(),
        day: dayController.text.trim(),
      );

      Navigator.pop(context, meal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialMeal != null;

    return AlertDialog(
      backgroundColor: AppTheme.warmCream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        isEditing ? 'Edit Meal Plan' : 'Add Meal Plan',
        style: const TextStyle(
          color: AppTheme.deepForest,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Meal name.
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Meal Name',
                  hintText: 'Example: Vegetable Rice',
                  prefixIcon: Icon(Icons.restaurant),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a meal name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // Meal category.
              TextFormField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Meal Category',
                  hintText: 'Breakfast, Lunch or Dinner',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a category.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // Planned day.
              TextFormField(
                controller: dayController,
                decoration: const InputDecoration(
                  labelText: 'Planned Day',
                  hintText: 'Example: Monday',
                  prefixIcon: Icon(Icons.calendar_month),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a planned day.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: AppTheme.deepForest,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: saveMeal,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.deepForest,
            foregroundColor: Colors.white,
          ),
          child: Text(
            isEditing ? 'Save Changes' : 'Add Meal',
          ),
        ),
      ],
    );
  }
}
