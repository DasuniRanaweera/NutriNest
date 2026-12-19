
import 'package:material_ui/material_ui.dart';

import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() =>
      _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _quantityController =
  TextEditingController();


  // Use an existing ingredient picture when a matching asset is available.
  String? getItemImage(String itemName) {
    final name = itemName.toLowerCase().trim();

    // Vegetables
    if (name.contains('tomato')) {
      return 'assets/images/ingredients/vegetables/Tomatoes .png';
    } else if (name.contains('carrot')) {
      return 'assets/images/ingredients/vegetables/Carrot.png';
    } else if (name.contains('bean')) {
      return 'assets/images/ingredients/vegetables/Beans.png';
    } else if (name.contains('leek')) {
      return 'assets/images/ingredients/vegetables/Leeks.png';
    } else if (name.contains('onion')) {
      return 'assets/images/ingredients/vegetables/Onions.png';
    } else if (name.contains('potato')) {
      return 'assets/images/ingredients/vegetables/Potatoes.png';
    } else if (name.contains('pumpkin')) {
      return 'assets/images/ingredients/vegetables/pumpkin.png';
    }

    // Fruits
    else if (name.contains('apple')) {
      return 'assets/images/ingredients/fruits/apple.png';
    } else if (name.contains('avocado')) {
      return 'assets/images/ingredients/fruits/avocado.png';
    } else if (name.contains('banana')) {
      return 'assets/images/ingredients/fruits/banana.png';
    } else if (name.contains('grape')) {
      return 'assets/images/ingredients/fruits/grapes.png';
    } else if (name.contains('mango')) {
      return 'assets/images/ingredients/fruits/mango.png';
    } else if (name.contains('orange')) {
      return 'assets/images/ingredients/fruits/orange.png';
    } else if (name.contains('papaya')) {
      return 'assets/images/ingredients/fruits/papaya.png';
    } else if (name.contains('pineapple')) {
      return 'assets/images/ingredients/fruits/pineapple.png';
    } else if (name.contains('strawberry')) {
      return 'assets/images/ingredients/fruits/strawberry.png';
    } else if (name.contains('watermelon')) {
      return 'assets/images/ingredients/fruits/watermelon.png';
    }

    // Pantry
    else if (name.contains('sugar')) {
      return 'assets/images/ingredients/pantry/Sugar.png';
    } else if (name.contains('rice')) {
      return 'assets/images/ingredients/pantry/Rice .png';
    } else if (name.contains('flour')) {
      return 'assets/images/ingredients/pantry/Flour .png';
    } else if (name.contains('dhal') ||
        name.contains('lentil')) {
      return 'assets/images/ingredients/pantry/Dhal Lentils.png';
    } else if (name.contains('curry')) {
      return 'assets/images/ingredients/pantry/Curry Powder .png';
    }

    return null;
  }

  // Show the add or edit item dialog.
  void showItemDialog({
    String? documentId,
    Map<String, dynamic>? item,
  }) {
    _nameController.text = item?['name']?.toString() ?? '';
    _quantityController.text =
        item?['quantity']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.warmCream,
          title: Text(
            documentId == null
                ? 'Add Shopping Item'
                : 'Edit Shopping Item',
            style: const TextStyle(
              color: AppTheme.deepForest,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name',
                  hintText: 'Enter item name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  hintText: 'Example: 2 kg',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                final quantity = _quantityController.text.trim();

                if (name.isEmpty || quantity.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter both fields.'),
                    ),
                  );
                  return;
                }

                final data = {
                  'name': name,
                  'quantity': quantity,
                  'isPurchased': item?['isPurchased'] ?? false,
                };

                try {
                  if (documentId == null) {
                    await _firestoreService.addRecord(
                      'shoppingItems',
                      data,
                    );
                  } else {
                    await _firestoreService.updateRecord(
                      'shoppingItems',
                      documentId,
                      data,
                    );
                  }

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        documentId == null
                            ? 'Item added successfully!'
                            : 'Item updated successfully!',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted || !dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepForest,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Change the purchased status.
  Future<void> togglePurchased(
      String documentId,
      bool currentStatus,
      ) async {
    try {
      await _firestoreService.updateRecord(
        'shoppingItems',
        documentId,
        {'isPurchased': !currentStatus},
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Delete an item.
  Future<void> deleteItem(String documentId) async {
    try {
      await _firestoreService.deleteRecord(
        'shoppingItems',
        documentId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Shopping item deleted.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,

      appBar: AppBar(
        title: const Text('Shopping List'),
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: StreamBuilder(
        stream: _firestoreService.getRecords('shoppingItems'),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load shopping items.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.botanicalGreen,
              ),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page heading and description.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manage Your Shopping',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepForest,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Keep track of the items you need to buy.',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              // Shopping summary panel.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.softSage,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.shopping_basket_outlined,
                          size: 34,
                          color: AppTheme.botanicalGreen,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Shopping Items',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppTheme.deepForest,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${documents.length}',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.deepForest,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Shopping items heading.
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Your Shopping Items',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Display shopping items or empty state.
              Expanded(
                child: documents.isEmpty
                    ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(25),
                          decoration: const BoxDecoration(
                            color: AppTheme.softSage,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            'assets/images/shopping/shopping_basket_realistic.png',
                            width: 75,
                            height: 75,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Your Shopping List is Empty',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepForest,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Add your shopping items and keep '
                              'everything organised in one place.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        TextButton.icon(
                          onPressed: () {
                            showItemDialog();
                          },
                          icon: const Icon(Icons.add, size: 23),
                          label: const Text('Add Your First Item'),
                          style: TextButton.styleFrom(
                            foregroundColor:
                            AppTheme.botanicalGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    20,
                  ),
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    final document = documents[index];
                    final item = document.data();

                    final String name =
                        item['name']?.toString() ?? '';

                    final String quantity =
                        item['quantity']?.toString() ?? '';

                    final bool isPurchased =
                        item['isPurchased'] == true;

                    final String? imagePath = getItemImage(name);

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 13),
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 82,
                              height: 82,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: AppTheme.softSage,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: imagePath == null
                                  ? const Icon(
                                Icons.shopping_bag_outlined,
                                size: 40,
                                color: AppTheme.botanicalGreen,
                              )
                                  : Image.asset(
                                imagePath,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 40,
                                    color: AppTheme.botanicalGreen,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.deepForest,
                                      decoration: isPurchased
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Quantity: $quantity',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Checkbox(
                              value: isPurchased,
                              activeColor: AppTheme.botanicalGreen,
                              onChanged: (_) {
                                togglePurchased(document.id, isPurchased);
                              },
                            ),
                            PopupMenuButton<String>(
                              iconSize: 25,
                              onSelected: (value) {
                                if (value == 'edit') {
                                  showItemDialog(
                                    documentId: document.id,
                                    item: item,
                                  );
                                } else if (value == 'delete') {
                                  deleteItem(document.id);
                                }
                              },
                              itemBuilder: (context) => const [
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

      // Add item button.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showItemDialog();
        },
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 23),
        label: const Text(
          'Add Item',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
