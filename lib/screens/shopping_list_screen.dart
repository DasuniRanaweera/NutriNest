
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

  // Show the add or edit item dialog.
  void showItemDialog({
    String? documentId,
    Map<String, dynamic>? item,
  }) {
    _nameController.text = item?['name'] ?? '';
    _quantityController.text = item?['quantity'] ?? '';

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
              child: CircularProgressIndicator(),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return const Center(
              child: Text(
                'Your shopping list is empty.\nAdd your first item!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.deepForest,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              final item = document.data();

              final String name = item['name'] ?? '';
              final String quantity = item['quantity'] ?? '';
              final bool isPurchased = item['isPurchased'] ?? false;

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  leading: Checkbox(
                    value: isPurchased,
                    activeColor: AppTheme.botanicalGreen,
                    onChanged: (_) {
                      togglePurchased(
                        document.id,
                        isPurchased,
                      );
                    },
                  ),
                  title: Text(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepForest,
                      decoration: isPurchased
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Text('Quantity: $quantity'),
                  trailing: PopupMenuButton<String>(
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
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showItemDialog();
        },
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
