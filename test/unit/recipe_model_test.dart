import 'package:dapurkos/models/recipe_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RecipeModel', () {
    test('fromJson membaca format TheMealDB dan ingredients 1..20', () {
      final json = {
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Campur bumbu lalu panggang.',
        'strMealThumb': 'https://example.com/meal.jpg',
        'strIngredient1': 'Chicken',
        'strMeasure1': '200g',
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
      expect(recipe.ingredients, ['Chicken (200g)', 'Soy Sauce (2 tbsp)']);
    });

    test('toJson dan fromJson mempertahankan data', () {
      final original = RecipeModel(
        id: '101',
        name: 'Telur Dadar Kos',
        category: 'Breakfast',
        area: 'Indonesian',
        instructions: 'Kocok telur, beri garam, goreng.',
        thumbnail: 'https://example.com/egg.jpg',
        ingredients: ['Telur (2 butir)', 'Garam (sejumput)'],
      );

      final restored = RecipeModel.fromJson(original.toJson());
      expect(restored, original);
    });
  });
}