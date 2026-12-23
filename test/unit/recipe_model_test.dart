import 'package:flutter_test/flutter_test.dart';
import 'package:dapurkos/models/recipe_model.dart';

void main() {
  group('RecipeModel Unit Test', () {
    test('fromJson mem-parsing data resep dan bahan dengan benar', () {
      final json = {
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Masak ayam hingga matang.',
        'strMealThumb': 'https://example.com/chicken.jpg',
        'strIngredient1': 'Chicken',
        'strMeasure1': '500g',
        'strIngredient2': 'Soy Sauce',
        'strMeasure2': '2 tbsp',
        'strIngredient3': '',
        'strMeasure3': '',
      };

      final recipe = RecipeModel.fromJson(json);

      expect(recipe.id, '52772');
      expect(recipe.name, 'Teriyaki Chicken Casserole');
      expect(recipe.category, 'Chicken');
      expect(recipe.area, 'Japanese');
      expect(recipe.ingredients.length, 2);
      expect(recipe.ingredients.first, '500g Chicken');
    });
  });
}