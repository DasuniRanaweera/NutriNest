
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

      // App bar.
      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        title: const Text(
          'Kitchen Inventory',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Main content.
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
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
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final documents = snapshot.data?.docs ?? [];

            final ingredients = documents.map((document) {
              return Ingredient.fromMap(
                document.id,
                document.data(),
              );
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Manage Your Kitchen',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Keep track of your ingredients and expiry dates.',
                  style: TextStyle(
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 20),

                // Inventory summary.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.softSage,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.kitchen,
                        size: 35,
                        color: AppTheme.botanicalGreen,
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Ingredients'),
                          Text(
                            '${ingredients.length}',
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Your Ingredients',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),

                const SizedBox(height: 12),

                // Ingredient list.
                Expanded(
                  child: ingredients.isEmpty
                      ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.kitchen_outlined,
                          size: 60,
                          color: AppTheme.botanicalGreen,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No ingredients added yet.',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Tap + to add your first ingredient.',
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    itemCount: ingredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = ingredients[index];

                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding:
                          const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.softSage,
                            child: const Icon(
                              Icons.eco_outlined,
                              color: AppTheme.botanicalGreen,
                            ),
                          ),
                          title: Text(
                            ingredient.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                          subtitle: Text(
                            '${ingredient.quantity} • ${ingredient.category}',
                          ),
                          onTap: () {
                            viewIngredient(ingredient);
                          },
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
            );
          },
        ),
      ),

      // Add ingredient button.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showIngredientDialog(),
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Ingredient'),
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
