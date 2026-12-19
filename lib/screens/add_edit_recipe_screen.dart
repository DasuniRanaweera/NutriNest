
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../theme/app_theme.dart';
import '../models/recipe.dart';

class AddEditRecipeScreen extends StatefulWidget {
  final Recipe? recipe;

  const AddEditRecipeScreen({
    super.key,
    this.recipe,
  });

  @override
  State<AddEditRecipeScreen> createState() =>
      _AddEditRecipeScreenState();
}

class _AddEditRecipeScreenState
    extends State<AddEditRecipeScreen> {
  final formKey = GlobalKey<FormState>();
  final ImagePicker imagePicker = ImagePicker();

  late TextEditingController nameController;
  late TextEditingController categoryController;
  late TextEditingController ingredientsController;
  late TextEditingController instructionsController;
  late TextEditingController prepTimeController;
  late TextEditingController servingsController;
  late TextEditingController caloriesController;

  String selectedImage = '';

  final List<String> recipeImages = [
    'assets/images/recipes/banana_oatmeal.png',
    'assets/images/recipes/chicken_curry_with_rice.png',
    'assets/images/recipes/egg_avocado_toast.png',
    'assets/images/recipes/grilled_chicken_salad.png',
    'assets/images/recipes/vegetable_fried_rice.png',
    'assets/images/recipes/vegetable_pasta.png',
  ];

  @override
  void initState() {
    super.initState();

    final recipe = widget.recipe;

    nameController =
        TextEditingController(text: recipe?.name ?? '');
    categoryController =
        TextEditingController(text: recipe?.category ?? '');
    ingredientsController =
        TextEditingController(text: recipe?.ingredients ?? '');
    instructionsController =
        TextEditingController(text: recipe?.instructions ?? '');
    prepTimeController =
        TextEditingController(text: recipe?.prepTime ?? '');
    servingsController =
        TextEditingController(text: recipe?.servings ?? '');
    caloriesController =
        TextEditingController(text: recipe?.calories ?? '');

    selectedImage = recipe?.imagePath ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    ingredientsController.dispose();
    instructionsController.dispose();
    prepTimeController.dispose();
    servingsController.dispose();
    caloriesController.dispose();
    super.dispose();
  }

  // Select an image from the phone gallery.
  // Save a copy inside the app's private folder.
  Future<void> chooseGalleryImage() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      final directory =
      await getApplicationDocumentsDirectory();

      final fileName =
          'recipe_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final savedImage = await File(image.path).copy(
        '${directory.path}/$fileName',
      );

      if (!mounted) return;

      setState(() {
        selectedImage = savedImage.path;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to select image: $error'),
        ),
      );
    }
  }

  // Display the selected recipe image.
  Widget buildImagePreview() {
    if (selectedImage.isEmpty) {
      return Container(
        height: 190,
        width: double.infinity,
        color: AppTheme.softSage,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu,
              size: 55,
              color: AppTheme.botanicalGreen,
            ),
            SizedBox(height: 8),
            Text(
              'Add your recipe photo',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.deepForest,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (selectedImage.startsWith('assets/')) {
      return Image.asset(
        selectedImage,
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    return Image.file(
      File(selectedImage),
      height: 190,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 190,
          color: AppTheme.softSage,
          child: const Icon(
            Icons.broken_image,
            size: 50,
            color: AppTheme.botanicalGreen,
          ),
        );
      },
    );
  }

  // Show the available recipe images.
  Future<void> chooseRecipeImage() async {
    final image = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.warmCream,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: GridView.builder(
              itemCount: recipeImages.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final path = recipeImages[index];

                return InkWell(
                  onTap: () {
                    Navigator.pop(context, path);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      path,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );

    if (image != null) {
      setState(() {
        selectedImage = image;
      });
    }
  }

  // Validate and return the completed recipe.
  void saveRecipe() {
    if (!formKey.currentState!.validate()) return;

    final result = Recipe(
      id: widget.recipe?.id,
      name: nameController.text.trim(),
      category: categoryController.text.trim(),
      ingredients: ingredientsController.text.trim(),
      instructions: instructionsController.text.trim(),
      imagePath: selectedImage,
      prepTime: prepTimeController.text.trim(),
      servings: servingsController.text.trim(),
      calories: caloriesController.text.trim(),
    );

    Navigator.pop(context, result);
  }

  // Reusable recipe input field.
  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
          fontSize: 17,
          color: AppTheme.deepForest,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            fontSize: 16,
            color: AppTheme.deepForest,
          ),
          prefixIcon: icon == null
              ? null
              : Icon(
            icon,
            color: AppTheme.botanicalGreen,
            size: 24,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 19,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppTheme.softSage,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppTheme.botanicalGreen,
              width: 1.5,
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label.';
          }
          return null;
        },
      ),
    );
  }

  // Reusable section heading.
  Widget buildSectionTitle(
      String title,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppTheme.botanicalGreen,
            size: 24,
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppTheme.deepForest,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.recipe != null;

    return Scaffold(
      backgroundColor: AppTheme.warmCream,

      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isEditing ? 'Edit Recipe' : 'Add New Recipe',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Recipe illustration.
              Center(
                child: Image.asset(
                  'assets/images/add_recipe_illustration.png',
                  height: 155,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 8),

              Center(
                child: Text(
                  isEditing
                      ? 'Update Your Recipe'
                      : 'Create a Healthy Recipe',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),
              ),

              const SizedBox(height: 7),

              const Center(
                child: Text(
                  'Save your favourite meals and cooking ideas',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.botanicalGreen,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Recipe image section.
              buildSectionTitle(
                'Recipe Image',
                Icons.image_outlined,
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.softSage,
                    width: 1.2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: buildImagePreview(),
                ),
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: chooseRecipeImage,
                      icon: const Icon(
                        Icons.photo_library_outlined,
                        size: 19,
                      ),
                      label: const Text(
                        'Recipe Images',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.deepForest,
                        side: const BorderSide(
                          color: AppTheme.deepForest,
                        ),
                        minimumSize: const Size(0, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: chooseGalleryImage,
                      icon: const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 19,
                      ),
                      label: const Text(
                        'Phone Gallery',
                        style: TextStyle(fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.deepForest,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 50),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Recipe information.
              buildSectionTitle(
                'Recipe Information',
                Icons.menu_book_outlined,
              ),

              buildTextField(
                label: 'Recipe Name',
                controller: nameController,
                icon: Icons.restaurant_menu,
              ),

              buildTextField(
                label: 'Category',
                controller: categoryController,
                icon: Icons.category_outlined,
              ),

              buildTextField(
                label: 'Preparation Time',
                controller: prepTimeController,
                icon: Icons.schedule,
              ),

              buildTextField(
                label: 'Servings',
                controller: servingsController,
                icon: Icons.people_outline,
              ),

              buildTextField(
                label: 'Calories',
                controller: caloriesController,
                icon: Icons.local_fire_department_outlined,
              ),

              const SizedBox(height: 5),

              // Ingredients section.
              buildSectionTitle(
                'Ingredients',
                Icons.shopping_basket_outlined,
              ),

              buildTextField(
                label: 'Ingredients',
                controller: ingredientsController,
                maxLines: 5,
              ),

              const SizedBox(height: 5),

              // Cooking instructions section.
              buildSectionTitle(
                'Cooking Instructions',
                Icons.soup_kitchen_outlined,
              ),

              buildTextField(
                label: 'Cooking Instructions',
                controller: instructionsController,
                maxLines: 6,
              ),

              const SizedBox(height: 12),

              // Save recipe button.
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: saveRecipe,
                  icon: const Icon(
                    Icons.check_circle_outline,
                    size: 22,
                  ),
                  label: Text(
                    isEditing ? 'Save Changes' : 'Add Recipe',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.deepForest,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
