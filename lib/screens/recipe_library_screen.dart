
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

// Recipe data model.
class Recipe {
  String? id;
  String name;
  String category;
  String ingredients;
  String instructions;

  Recipe({
    this.id,
    required this.name,
    required this.category,
    required this.ingredients,
    required this.instructions,
  });

  // Converts a recipe into a format Firestore can store.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'ingredients': ingredients,
      'instructions': instructions,
    };
  }

  // Converts Firestore data into a Recipe object.
  factory Recipe.fromMap(
      String id,
      Map<String, dynamic> data,
      ) {
    return Recipe(
      id: id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      ingredients: data['ingredients'] ?? '',
      instructions: data['instructions'] ?? '',
    );
  }
}

class RecipeLibraryScreen extends StatefulWidget {
  const RecipeLibraryScreen({super.key});

  @override
  State<RecipeLibraryScreen> createState() =>
      _RecipeLibraryScreenState();
}

class _RecipeLibraryScreenState extends State<RecipeLibraryScreen> {
  final FirestoreService firestoreService = FirestoreService();

  final String collectionName = 'recipes';

  // Opens the Add/Edit Recipe dialog.
  Future<void> showRecipeDialog({Recipe? recipe}) async {
    final result = await showDialog<Recipe>(
      context: context,
      builder: (dialogContext) {
        return RecipeDialog(
          initialRecipe: recipe,
        );
      },
    );

    if (!mounted || result == null) return;

    try {
      if (recipe == null) {
        // Adds a new recipe to Firestore.
        await firestoreService.addRecord(
          collectionName,
          result.toMap(),
        );
      } else {
        // Updates the existing recipe.
        await firestoreService.updateRecord(
          collectionName,
          recipe.id!,
          result.toMap(),
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            recipe == null
                ? 'Recipe added successfully.'
                : 'Recipe updated successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save recipe: $e'),
        ),
      );
    }
  }

  // Deletes a recipe after confirmation.
  Future<void> deleteRecipe(Recipe recipe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text('Delete Recipe'),
          content: const Text(
            'Are you sure you want to delete this recipe?',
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
        recipe.id!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recipe deleted successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete recipe: $e'),
        ),
      );
    }
  }

  // Opens the complete recipe details.
  void viewRecipe(Recipe recipe) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: Text(
            recipe.name,
            style: const TextStyle(
              color: AppTheme.deepForest,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Category: ${recipe.category}',
                  style: const TextStyle(
                    color: AppTheme.botanicalGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Ingredients',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),
                const SizedBox(height: 5),
                Text(recipe.ingredients),
                const SizedBox(height: 15),
                const Text(
                  'Instructions',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),
                const SizedBox(height: 5),
                Text(recipe.instructions),
              ],
            ),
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
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,

      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        title: const Text(
          'Recipe Library',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: firestoreService.getRecords(collectionName),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Unable to load recipes.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final documents = snapshot.data?.docs ?? [];

            final recipes = documents.map((document) {
              return Recipe.fromMap(
                document.id,
                document.data(),
              );
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Explore Your Recipes',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Save and organise your favourite meals.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 22),

                // Recipe summary.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.softSage,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.menu_book,
                        color: AppTheme.botanicalGreen,
                        size: 30,
                      ),

                      const SizedBox(width: 14),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Saved Recipes',
                            style: TextStyle(
                              color: AppTheme.deepForest,
                              fontSize: 14,
                            ),
                          ),

                          Text(
                            '${recipes.length} recipes added',
                            style: const TextStyle(
                              color: AppTheme.deepForest,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Your Recipes',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),

                const SizedBox(height: 12),

                // Recipe list or empty message.
                Expanded(
                  child: recipes.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 65,
                          color: AppTheme.botanicalGreen.withValues(
                            alpha: 0.5,
                          ),
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'No recipes yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepForest,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          'Tap the button below to add your first recipe.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];

                      return Card(
                        color: Colors.white,
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),

                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.softSage,
                            child: Icon(
                              Icons.restaurant_menu,
                              color: AppTheme.botanicalGreen,
                            ),
                          ),

                          title: Text(
                            recipe.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),

                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(recipe.category),
                          ),

                          onTap: () {
                            viewRecipe(recipe);
                          },

                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'view') {
                                viewRecipe(recipe);
                              } else if (value == 'edit') {
                                showRecipeDialog(recipe: recipe);
                              } else if (value == 'delete') {
                                deleteRecipe(recipe);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'view',
                                child: Text('View Details'),
                              ),
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),

      // Add recipe button.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showRecipeDialog(),
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Recipe'),
      ),
    );
  }
}

// Separate Add/Edit Recipe dialog.
class RecipeDialog extends StatefulWidget {
  final Recipe? initialRecipe;

  const RecipeDialog({
    super.key,
    this.initialRecipe,
  });

  @override
  State<RecipeDialog> createState() => _RecipeDialogState();
}

class _RecipeDialogState extends State<RecipeDialog> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController categoryController;
  late TextEditingController ingredientsController;
  late TextEditingController instructionsController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.initialRecipe?.name ?? '',
    );

    categoryController = TextEditingController(
      text: widget.initialRecipe?.category ?? '',
    );

    ingredientsController = TextEditingController(
      text: widget.initialRecipe?.ingredients ?? '',
    );

    instructionsController = TextEditingController(
      text: widget.initialRecipe?.instructions ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    ingredientsController.dispose();
    instructionsController.dispose();

    super.dispose();
  }

  // Validates and saves the recipe.
  void saveRecipe() {
    if (formKey.currentState!.validate()) {
      final recipe = Recipe(
        name: nameController.text.trim(),
        category: categoryController.text.trim(),
        ingredients: ingredientsController.text.trim(),
        instructions: instructionsController.text.trim(),
      );

      Navigator.pop(context, recipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialRecipe != null;

    return AlertDialog(
      backgroundColor: AppTheme.warmCream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),

      title: Text(
        isEditing ? 'Edit Recipe' : 'Add New Recipe',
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
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Recipe Name',
                  hintText: 'Example: Vegetable Rice',
                  prefixIcon: Icon(Icons.restaurant),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a recipe name.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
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

              TextFormField(
                controller: ingredientsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ingredients',
                  hintText: 'Enter ingredients',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.shopping_basket_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the ingredients.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: instructionsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Instructions',
                  hintText: 'Enter cooking instructions',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.menu_book),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the instructions.';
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
          onPressed: saveRecipe,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.deepForest,
            foregroundColor: Colors.white,
          ),
          child: Text(
            isEditing ? 'Save Changes' : 'Add Recipe',
          ),
        ),
      ],
    );
  }
}
