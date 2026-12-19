
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_theme.dart';
import '../services/firestore_service.dart';
import '../models/recipe.dart';

import 'recipe_details_screen.dart';
import 'add_edit_recipe_screen.dart';

class RecipeLibraryScreen extends StatefulWidget {
  const RecipeLibraryScreen({super.key});

  @override
  State<RecipeLibraryScreen> createState() =>
      _RecipeLibraryScreenState();
}

class _RecipeLibraryScreenState extends State<RecipeLibraryScreen> {
  final FirestoreService firestoreService = FirestoreService();

  final String collectionName = 'recipes';

  final TextEditingController searchController =
  TextEditingController();

  String selectedCategory = 'All';

  final Set<String> favouriteRecipeIds = {};

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Returns the default image for each recipe.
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

  // Counts the ingredients in a recipe.
  int getIngredientCount(String ingredients) {
    return ingredients
        .split(RegExp(r'[,;\n]'))
        .where((item) => item.trim().isNotEmpty)
        .length;
  }

  // Opens the Add Recipe or Edit Recipe page.
  Future<void> showRecipeDialog({Recipe? recipe}) async {
    final result = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return AddEditRecipeScreen(recipe: recipe);
        },
      ),
    );

    if (!mounted || result == null) return;

    try {
      if (recipe == null) {
        await firestoreService.addRecord(
          collectionName,
          result.toMap(),
        );
      } else {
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
          title: const Text(
            'Delete Recipe',
            style: TextStyle(
              color: AppTheme.deepForest,
              fontWeight: FontWeight.bold,
            ),
          ),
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

    if (recipe.id == null) return;

    try {
      await firestoreService.deleteRecord(
        collectionName,
        recipe.id!,
      );

      if (!mounted) return;

      setState(() {
        favouriteRecipeIds.remove(recipe.id);
      });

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

  // Opens the Recipe Details page.
  void viewRecipe(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return RecipeDetailsScreen(recipe: recipe);
        },
      ),
    );
  }

  // Displays the recipe image.
  Widget buildRecipeImage(Recipe recipe) {
    final imagePath = recipe.imagePath;

    if (imagePath.isEmpty) {
      return Image.asset(
        getRecipeImage(recipe.name),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildImageFallback();
        },
      );
    }

    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildImageFallback();
        },
      );
    }

    return Image.file(
      File(imagePath),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return buildImageFallback();
      },
    );
  }

  // Displays a fallback image when an image is unavailable.
  Widget buildImageFallback() {
    return Container(
      color: AppTheme.softSage,
      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 45,
          color: AppTheme.botanicalGreen,
        ),
      ),
    );
  }

  // Builds one recipe card.
  Widget buildRecipeCard(Recipe recipe) {
    final isFavourite = favouriteRecipeIds.contains(recipe.id);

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
            color: AppTheme.naturalBeige.withValues(alpha: 0.55),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.045),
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
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(17),
                      ),
                      child: buildRecipeImage(recipe),
                    ),
                  ),

                  // Favourite button.
                  Positioned(
                    top: 7,
                    right: 7,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() {
                            if (isFavourite) {
                              favouriteRecipeIds.remove(recipe.id);
                            } else if (recipe.id != null) {
                              favouriteRecipeIds.add(recipe.id!);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(6),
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

                  // Edit and delete menu.
                  Positioned(
                    top: 7,
                    left: 7,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppTheme.deepForest,
                          size: 20,
                        ),
                        onSelected: (value) {
                          if (value == 'edit') {
                            showRecipeDialog(recipe: recipe);
                          } else if (value == 'delete') {
                            deleteRecipe(recipe);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 19),
                                SizedBox(width: 8),
                                Text('Edit Recipe'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Delete Recipe',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          overflow: TextOverflow.ellipsis,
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
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          final allRecipes = documents.map((document) {
            return Recipe.fromMap(
              document.id,
              document.data(),
            );
          }).toList();

          final searchText =
          searchController.text.toLowerCase().trim();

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
                      // Page heading.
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

                      // Search field and clear button.
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              onChanged: (value) {
                                setState(() {});
                              },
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
                                contentPadding:
                                const EdgeInsets.symmetric(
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
                          children: [
                            'All',
                            'Breakfast',
                            'Lunch',
                            'Dinner',
                          ].map((category) {
                            final isSelected =
                                selectedCategory == category;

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
                                style: TextStyle(
                                  color: Colors.black54,
                                ),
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

                            return buildRecipeCard(recipe);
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

      // Add Recipe button.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showRecipeDialog();
        },
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Recipe',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
