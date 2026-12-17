
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

import 'recipe_details_screen.dart';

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

  // Search and filter controls for the recipe gallery.
  final TextEditingController searchController = TextEditingController();
  String selectedCategory = 'All';
  final Set<String> favouriteRecipeIds = {};

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Selects the correct illustration according to the recipe name.
  String getRecipeImage(String recipeName) {
    switch (recipeName.toLowerCase().trim()) {
      case 'chicken curry with rice':
        return 'assets/images/recipes/chicken_curry_with_rice.png';

      case 'vegetable pasta':
        return 'assets/images/recipes/vegetable_pasta.png';

      case 'grilled chicken salad':
        return 'assets/images/recipes/grilled_chicken_salad.png';

      case 'vegetable fried rice':
        return 'assets/images/recipes/vegetable_fried_rice.png';

      case 'banana oatmeal':
        return 'assets/images/recipes/banana_oatmeal.png';

      case 'egg avocado toast':
        return 'assets/images/recipes/egg_avocado_toast.png';

      default:
        return 'assets/images/meals/chicken_salad.png';
    }
  }

  // Counts the ingredients entered for a recipe.
  int getIngredientCount(String ingredients) {
    return ingredients
        .split(RegExp(r'[,\n]'))
        .where((item) => item.trim().isNotEmpty)
        .length;
  }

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

  // Opens the complete recipe details page.
  void viewRecipe(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsScreen(
          name: recipe.name,
          category: recipe.category,
          ingredients: recipe.ingredients,
          instructions: recipe.instructions,
        ),
      ),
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
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: AppTheme.deepForest,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        title: const Text(
          'Recipe Library',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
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
            return const Center(child: CircularProgressIndicator());
          }

          final documents = snapshot.data?.docs ?? [];
          final allRecipes = documents.map((document) {
            return Recipe.fromMap(document.id, document.data());
          }).toList();

          final searchText = searchController.text.toLowerCase().trim();
          final filteredRecipes = allRecipes.where((recipe) {
            final matchesCategory = selectedCategory == 'All' ||
                recipe.category.toLowerCase().trim() ==
                    selectedCategory.toLowerCase();
            final matchesSearch =
            recipe.name.toLowerCase().contains(searchText);
            return matchesCategory && matchesSearch;
          }).toList();

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Explore Your Recipes',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.deepForest,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Save and organise your favourite meals.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.eco,
                            size: 34,
                            color: AppTheme.botanicalGreen.withValues(
                              alpha: 0.75,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Search box and clear-filter button.
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              onChanged: (value) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Search recipes...',
                                hintStyle: const TextStyle(
                                  color: Colors.black45,
                                  fontSize: 13,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppTheme.deepForest,
                                  size: 21,
                                ),
                                filled: true,
                                fillColor: Colors.white.withValues(
                                  alpha: 0.85,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide(
                                    color: AppTheme.naturalBeige.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide(
                                    color: AppTheme.naturalBeige.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: const BorderSide(
                                    color: AppTheme.botanicalGreen,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: AppTheme.naturalBeige.withValues(
                                  alpha: 0.65,
                                ),
                              ),
                            ),
                            child: IconButton(
                              tooltip: 'Clear search and filters',
                              onPressed: () {
                                setState(() {
                                  searchController.clear();
                                  selectedCategory = 'All';
                                });
                              },
                              icon: const Icon(
                                Icons.filter_list,
                                color: AppTheme.deepForest,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Category filters.
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['All', 'Breakfast', 'Lunch', 'Dinner']
                              .map((category) {
                            final isSelected = selectedCategory == category;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    selectedCategory = category;
                                  });
                                },
                                selectedColor: AppTheme.botanicalGreen,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme.deepForest,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppTheme.botanicalGreen
                                      : AppTheme.naturalBeige,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                showCheckmark: false,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Recipe cards.
                      if (filteredRecipes.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 35,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.menu_book_outlined,
                                size: 52,
                                color: AppTheme.botanicalGreen,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                allRecipes.isEmpty
                                    ? 'No recipes yet'
                                    : 'No matching recipes',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.deepForest,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Add a recipe or try another search.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredRecipes.length,
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.82,
                          ),
                          itemBuilder: (context, index) {
                            final recipe = filteredRecipes[index];
                            final isFavourite =
                            favouriteRecipeIds.contains(recipe.id);
                            final ingredientCount =
                            getIngredientCount(recipe.ingredients);

                            return InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => viewRecipe(recipe),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBF2),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppTheme.naturalBeige.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.045,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: ClipRRect(
                                              borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(17),
                                              ),
                                              child: Image.asset(
                                                getRecipeImage(recipe.name),
                                                fit: BoxFit.cover,
                                                errorBuilder: (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                    ) {
                                                  return Container(
                                                    color: AppTheme.softSage,
                                                    child: const Center(
                                                      child: Icon(
                                                        Icons.restaurant,
                                                        size: 45,
                                                        color: AppTheme
                                                            .botanicalGreen,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 7,
                                            right: 7,
                                            child: Material(
                                              color: Colors.white,
                                              shape: const CircleBorder(),
                                              child: InkWell(
                                                customBorder:
                                                const CircleBorder(),
                                                onTap: () {
                                                  setState(() {
                                                    if (isFavourite) {
                                                      favouriteRecipeIds
                                                          .remove(recipe.id);
                                                    } else if (recipe.id !=
                                                        null) {
                                                      favouriteRecipeIds.add(
                                                        recipe.id!,
                                                      );
                                                    }
                                                  });
                                                },
                                                child: Padding(
                                                  padding:
                                                  const EdgeInsets.all(6),
                                                  child: Icon(
                                                    isFavourite
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    size: 19,
                                                    color: isFavourite
                                                        ? Colors.red
                                                        : AppTheme.deepForest,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        10,
                                        8,
                                        10,
                                        9,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            recipe.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.deepForest,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.restaurant_menu,
                                                size: 13,
                                                color: AppTheme.botanicalGreen,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  '${recipe.category} • $ingredientCount ingredients',
                                                  maxLines: 1,
                                                  overflow:
                                                  TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showRecipeDialog(),
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Recipe',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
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
