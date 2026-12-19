
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AddMealScreen extends StatefulWidget {
  final DateTime defaultDate;
  final Map<String, String>? initialMeal;

  const AddMealScreen({
    super.key,
    required this.defaultDate,
    this.initialMeal,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController descriptionController;

  late String selectedCategory;
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.initialMeal?['name'] ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.initialMeal?['description'] ?? '',
    );

    selectedCategory =
        widget.initialMeal?['category'] ?? 'Breakfast';

    selectedDate = DateTime.tryParse(
      widget.initialMeal?['plannedDate'] ?? '',
    ) ??
        widget.defaultDate;
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  String get formattedDate {
    return '${selectedDate.day.toString().padLeft(2, '0')}/'
        '${selectedDate.month.toString().padLeft(2, '0')}/'
        '${selectedDate.year}';
  }

  String get dateKey {
    return '${selectedDate.year.toString().padLeft(4, '0')}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.deepForest,
              onPrimary: Colors.white,
              surface: AppTheme.warmCream,
              onSurface: AppTheme.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
        );
      });
    }
  }

  void saveMeal() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(context, <String, String>{
      'name': nameController.text.trim(),
      'category': selectedCategory,
      'plannedDate': dateKey,
      'description': descriptionController.text.trim(),
      'imagePath': widget.initialMeal?['imagePath'] ?? '',
      'prepTime': widget.initialMeal?['prepTime'] ?? '',
      'calories': widget.initialMeal?['calories'] ?? '',
    });
  }

  Widget buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.deepForest,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );
  }

  InputDecoration buildFieldDecoration({
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontSize: 16,
        color: Colors.black54,
      ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 19,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppTheme.botanicalGreen,
          width: 1.5,
        ),
      ),
      errorStyle: const TextStyle(
        fontSize: 14,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initialMeal != null;

    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          editing ? 'Edit Meal' : 'Add Meal',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'assets/images/nutrinest_offline_background.png',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                22,
                22,
                22,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Transparent Add Meal illustration
                  Center(
                    child: Image.asset(
                      'assets/images/add_meal_illustration_transparent.png',
                      width: 210,
                      height: 145,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 90,
                          decoration: BoxDecoration(
                            color: AppTheme.softSage,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.restaurant_menu,
                            color: AppTheme.deepForest,
                            size: 42,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Main heading
                  Center(
                    child: Text(
                      editing
                          ? 'Update Your Meal'
                          : 'Plan a Healthy Meal',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepForest,
                      ),
                    ),
                  ),

                  const SizedBox(height: 9),

                  // Subtitle
                  const Center(
                    child: Text(
                      'Add your meal details below',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.deepForest,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Meal Name
                  buildLabel('Meal Name'),

                  TextFormField(
                    controller: nameController,
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppTheme.deepForest,
                    ),
                    textCapitalization: TextCapitalization.words,
                    decoration: buildFieldDecoration(
                      hintText: 'Enter meal name',
                      prefixIcon: const Icon(
                        Icons.restaurant,
                        color: AppTheme.botanicalGreen,
                        size: 23,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a meal name.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 23),

                  // Meal Category
                  buildLabel('Meal Category'),

                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    isExpanded: true,
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppTheme.deepForest,
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 25,
                    ),
                    decoration: buildFieldDecoration(
                      prefixIcon: const Icon(
                        Icons.category_outlined,
                        color: AppTheme.botanicalGreen,
                        size: 23,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Breakfast',
                        child: Text(
                          'Breakfast',
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Lunch',
                        child: Text(
                          'Lunch',
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Dinner',
                        child: Text(
                          'Dinner',
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 23),

                  // Planned Date
                  buildLabel('Planned Date'),

                  InkWell(
                    onTap: chooseDate,
                    borderRadius: BorderRadius.circular(15),
                    child: InputDecorator(
                      decoration: buildFieldDecoration(
                        prefixIcon: const Icon(
                          Icons.calendar_month,
                          color: AppTheme.botanicalGreen,
                          size: 23,
                        ),
                        suffixIcon: const Icon(
                          Icons.edit_calendar,
                          color: AppTheme.botanicalGreen,
                          size: 23,
                        ),
                      ),
                      child: Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 17,
                          color: AppTheme.deepForest,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 23),

                  // Meal Description
                  buildLabel('Meal Description (Optional)'),

                  TextFormField(
                    controller: descriptionController,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.deepForest,
                    ),
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: buildFieldDecoration(
                      hintText: 'Write a short description...',
                      alignLabelWithHint: true,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Save Meal button
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: saveMeal,
                      icon: const Icon(
                        Icons.check_circle_outline,
                        size: 22,
                      ),
                      label: Text(
                        editing ? 'Save Changes' : 'Save Meal',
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
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
