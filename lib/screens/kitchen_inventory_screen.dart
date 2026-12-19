
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

// Ingredient model.
class Ingredient {
  String? id;
  String name;
  String quantity;
  String category;
  String expiryDate;

  Ingredient({
    this.id,
    required this.name,
    required this.quantity,
    required this.category,
    required this.expiryDate,
  });

  // Converts ingredient data into a Firestore map.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'category': category,
      'expiryDate': expiryDate,
    };
  }

  // Converts Firestore data into an Ingredient object.
  factory Ingredient.fromMap(
      String id,
      Map<String, dynamic> data,
      ) {
    return Ingredient(
      id: id,
      name: data['name'] ?? '',
      quantity: data['quantity'] ?? '',
      category: data['category'] ?? 'Other',
      expiryDate: data['expiryDate'] ?? '',
    );
  }
}

// Kitchen Inventory Screen.
class KitchenInventoryScreen extends StatefulWidget {
  const KitchenInventoryScreen({super.key});

  @override
  State<KitchenInventoryScreen> createState() =>
      _KitchenInventoryScreenState();
}

class _KitchenInventoryScreenState
    extends State<KitchenInventoryScreen> {

  final FirestoreService firestoreService = FirestoreService();

  final String collectionName = 'ingredients';

  String selectedFilter = 'All';

  // Returns the matching local image for each ingredient.
  // The file names below match the files currently in your assets folders.
  String? getIngredientImage(String name) {
    final item = name.toLowerCase().trim();

    // Fruits: assets/images/ingredients/fruits/
    if (item.contains('apple')) {
      return 'assets/images/ingredients/fruits/apple.png';
    }
    if (item.contains('avocado')) {
      return 'assets/images/ingredients/fruits/avocado.png';
    }
    if (item.contains('banana')) {
      return 'assets/images/ingredients/fruits/banana.png';
    }
    if (item.contains('grape')) {
      return 'assets/images/ingredients/fruits/grapes.png';
    }
    if (item.contains('mango')) {
      return 'assets/images/ingredients/fruits/mango.png';
    }
    if (item.contains('orange')) {
      return 'assets/images/ingredients/fruits/orange.png';
    }
    if (item.contains('papaya')) {
      return 'assets/images/ingredients/fruits/papaya.png';
    }
    if (item.contains('pineapple')) {
      return 'assets/images/ingredients/fruits/pineapple.png';
    }
    if (item.contains('strawberr')) {
      return 'assets/images/ingredients/fruits/strawberry.png';
    }
    if (item.contains('watermelon')) {
      return 'assets/images/ingredients/fruits/watermelon.png';
    }

    // Vegetables: assets/images/ingredients/vegetables/
    if (item.contains('bean')) {
      return 'assets/images/ingredients/vegetables/Beans.png';
    }
    if (item.contains('carrot')) {
      return 'assets/images/ingredients/vegetables/Carrot.png';
    }
    if (item.contains('leek')) {
      return 'assets/images/ingredients/vegetables/Leeks.png';
    }
    if (item.contains('onion')) {
      return 'assets/images/ingredients/vegetables/Onions.png';
    }
    if (item.contains('potato')) {
      return 'assets/images/ingredients/vegetables/Potatoes.png';
    }
    if (item.contains('pumpkin')) {
      return 'assets/images/ingredients/vegetables/pumpkin.png';
    }
    if (item.contains('tomato')) {
      return 'assets/images/ingredients/vegetables/Tomatoes .png';
    }

    // Pantry: assets/images/ingredients/pantry/
    if (item.contains('curry powder')) {
      return 'assets/images/ingredients/pantry/Curry Powder .png';
    }
    if (item.contains('dhal') ||
        item.contains('dal') ||
        item.contains('parippu') ||
        item.contains('lentil')) {
      return 'assets/images/ingredients/pantry/Dhal Lentils.png';
    }
    if (item.contains('flour')) {
      return 'assets/images/ingredients/pantry/Flour .png';
    }
    if (item.contains('rice')) {
      return 'assets/images/ingredients/pantry/Rice .png';
    }
    if (item.contains('sugar')) {
      return 'assets/images/ingredients/pantry/Sugar.png';
    }

    return null;
  }

  // Keeps an emoji visible when an ingredient does not have an image yet.
  String getIngredientEmoji(String name) {
    final item = name.toLowerCase();
    if (item.contains('carrot')) return '🥕';
    if (item.contains('apple')) return '🍎';
    if (item.contains('potato')) return '🥔';
    if (item.contains('tomato')) return '🍅';
    if (item.contains('banana')) return '🍌';
    if (item.contains('milk')) return '🥛';
    if (item.contains('egg')) return '🥚';
    if (item.contains('chicken')) return '🍗';
    if (item.contains('lettuce') || item.contains('spinach')) return '🥬';
    if (item.contains('cheese')) return '🧀';
    if (item.contains('rice')) return '🍚';
    if (item.contains('bread')) return '🍞';
    return '🥗';
  }

  String getExpiryText(String expiryDate) {
    if (expiryDate.trim().isEmpty) return 'Expiry date not set';

    DateTime? parsedDate = DateTime.tryParse(expiryDate.trim());

    if (parsedDate == null) {
      final parts = expiryDate.trim().split('/');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);
        if (day != null && month != null && year != null) {
          parsedDate = DateTime.tryParse(
            '${year.toString().padLeft(4, '0')}-'
                '${month.toString().padLeft(2, '0')}-'
                '${day.toString().padLeft(2, '0')}',
          );
        }
      }
    }

    if (parsedDate == null) return 'Expiry: $expiryDate';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
    final daysLeft = expiry.difference(today).inDays;

    if (daysLeft < 0) return 'Expired';
    if (daysLeft == 0) return 'Expires today';
    if (daysLeft == 1) return 'Expires tomorrow';
    return 'Expires in $daysLeft days';
  }

  bool matchesFilter(Ingredient ingredient) {
    if (selectedFilter == 'All') return true;
    if (selectedFilter == 'Others') {
      return !['Vegetables', 'Fruits'].contains(ingredient.category);
    }
    return ingredient.category.toLowerCase() == selectedFilter.toLowerCase();
  }

  // Add or edit ingredient.
  Future<void> showIngredientDialog({Ingredient? ingredient}) async {
    final result = await showDialog<Ingredient>(
      context: context,
      builder: (dialogContext) {
        return IngredientDialog(
          ingredient: ingredient,
        );
      },
    );

    if (!mounted || result == null) return;

    try {
      if (ingredient == null) {
        // Adds a new ingredient.
        await firestoreService.addRecord(
          collectionName,
          result.toMap(),
        );
      } else {
        // Updates an existing ingredient.
        await firestoreService.updateRecord(
          collectionName,
          ingredient.id!,
          result.toMap(),
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ingredient == null
                ? 'Ingredient added successfully.'
                : 'Ingredient updated successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save ingredient: $e'),
        ),
      );
    }
  }

  // View ingredient details.
  void viewIngredient(Ingredient ingredient) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: Text(
            ingredient.name,
            style: const TextStyle(
              color: AppTheme.deepForest,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quantity: ${ingredient.quantity}'),
              const SizedBox(height: 10),
              Text('Category: ${ingredient.category}'),
              const SizedBox(height: 10),
              Text('Expiry Date: ${ingredient.expiryDate}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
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

  // Delete ingredient after confirmation.
  Future<void> deleteIngredient(Ingredient ingredient) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: const Text('Delete Ingredient'),
          content: const Text(
            'Are you sure you want to delete this ingredient?',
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
        ingredient.id!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingredient deleted successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete ingredient: $e'),
        ),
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
        elevation: 0,
        title: const Text(
          'Kitchen Inventory',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: firestoreService.getRecords(collectionName),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load ingredients.\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final documents = snapshot.data?.docs ?? [];
          final allIngredients = documents.map((document) {
            return Ingredient.fromMap(document.id, document.data());
          }).toList();

          final filteredIngredients =
          allIngredients.where(matchesFilter).toList();

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Manage Your Kitchen',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Keep track of your ingredients and expiry dates.',
                  style: TextStyle(fontSize: 17, color: Colors.black87, height: 1.25),
                ),
                const SizedBox(height: 20),

                // Total ingredient summary.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.softSage,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.kitchen,
                        size: 36,
                        color: AppTheme.botanicalGreen,
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Ingredients',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.deepForest,
                            ),
                          ),
                          Text(
                            '${allIngredients.length}',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Category filters.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Vegetables', 'Fruits', 'Others']
                        .map((filter) {
                      final isSelected = selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 9),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                          selectedColor: AppTheme.botanicalGreen,
                          backgroundColor: const Color(0xFFFFFBF3),
                          labelStyle: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.deepForest,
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

                // Ingredient cards.
                Expanded(
                  child: filteredIngredients.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.kitchen_outlined,
                          size: 55,
                          color: AppTheme.botanicalGreen,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          allIngredients.isEmpty
                              ? 'No ingredients added yet.'
                              : 'No ingredients in this category.',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Tap + to add an ingredient.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 75),
                    itemCount: filteredIngredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = filteredIngredients[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFEFA),
                          borderRadius: BorderRadius.circular(19),
                          border: Border.all(
                            color: AppTheme.naturalBeige.withValues(
                              alpha: 0.55,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.035),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          minVerticalPadding: 12,
                          minLeadingWidth: 98,
                          minTileHeight: 126,
                          leading: Container(
                            width: 88,
                            height: 88,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppTheme.softSage,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: Builder(
                              builder: (context) {
                                final imagePath =
                                getIngredientImage(ingredient.name);

                                if (imagePath == null) {
                                  return Text(
                                    getIngredientEmoji(ingredient.name),
                                    style: const TextStyle(fontSize: 40),
                                  );
                                }

                                return Image.asset(
                                  imagePath,
                                  width: 82,
                                  height: 82,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Text(
                                      getIngredientEmoji(ingredient.name),
                                      style: const TextStyle(fontSize: 40),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          title: Text(
                            ingredient.name,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${ingredient.quantity}  •  '
                                  '${getExpiryText(ingredient.expiryDate)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                                height: 1.25,
                              ),
                            ),
                          ),
                          onTap: () => viewIngredient(ingredient),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'view') {
                                viewIngredient(ingredient);
                              } else if (value == 'edit') {
                                showIngredientDialog(
                                  ingredient: ingredient,
                                );
                              } else if (value == 'delete') {
                                deleteIngredient(ingredient);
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
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showIngredientDialog(),
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Ingredient',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// Add/Edit ingredient dialog.
class IngredientDialog extends StatefulWidget {
  final Ingredient? ingredient;

  const IngredientDialog({
    super.key,
    this.ingredient,
  });

  @override
  State<IngredientDialog> createState() =>
      _IngredientDialogState();
}

class _IngredientDialogState extends State<IngredientDialog> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController quantityController;
  late TextEditingController expiryController;

  final List<String> categories = [
    'Vegetables',
    'Fruits',
    'Dairy',
    'Meat',
    'Grains',
    'Other',
  ];

  late String selectedCategory;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.ingredient?.name ?? '',
    );

    quantityController = TextEditingController(
      text: widget.ingredient?.quantity ?? '',
    );

    expiryController = TextEditingController(
      text: widget.ingredient?.expiryDate ?? '',
    );

    selectedCategory =
        widget.ingredient?.category ?? 'Vegetables';
  }

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    expiryController.dispose();

    super.dispose();
  }

  // Save ingredient.
  void saveIngredient() {
    if (formKey.currentState!.validate()) {
      final ingredient = Ingredient(
        name: nameController.text.trim(),
        quantity: quantityController.text.trim(),
        category: selectedCategory,
        expiryDate: expiryController.text.trim(),
      );

      Navigator.pop(context, ingredient);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.warmCream,
      title: Text(
        widget.ingredient == null
            ? 'Add Ingredient'
            : 'Edit Ingredient',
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
              // Ingredient name.
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Ingredient Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter ingredient name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Quantity.
              TextFormField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity (e.g. 2 kg)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter quantity';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Category.
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 15),

              // Expiry date.
              TextFormField(
                controller: expiryController,
                decoration: const InputDecoration(
                  labelText: 'Expiry Date',
                  hintText: 'DD/MM/YYYY',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter expiry date';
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: saveIngredient,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.deepForest,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
