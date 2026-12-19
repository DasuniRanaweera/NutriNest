
class Recipe {
  String? id;
  String name;
  String category;
  String ingredients;
  String instructions;
  String imagePath;
  String prepTime;
  String servings;
  String calories;

  Recipe({
    this.id,
    required this.name,
    required this.category,
    required this.ingredients,
    required this.instructions,
    this.imagePath = '',
    this.prepTime = '',
    this.servings = '',
    this.calories = '',
  });

  // Converts recipe details into Firestore data.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'ingredients': ingredients,
      'instructions': instructions,
      'imagePath': imagePath,
      'prepTime': prepTime,
      'servings': servings,
      'calories': calories,
    };
  }

  // Reads recipe data from Firestore.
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
      imagePath: data['imagePath'] ?? '',
      prepTime: data['prepTime'] ?? '',
      servings: data['servings'] ?? '',
      calories: data['calories'] ?? '',
    );
  }
}
