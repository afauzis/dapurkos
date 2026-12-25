import 'dart:async';
import 'dart:convert';

import 'package:dapurkos/services/api_service.dart';
import 'package:dapurkos/state/recipe_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('RecipeProvider', () {
    test('search mengubah status menjadi loaded saat ada hasil', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'meals': [
              {
                'idMeal': '10',
                'strMeal': 'Mie Goreng',
                'strCategory': 'Noodles',
                'strArea': 'Indonesian',
                'strInstructions': 'Rebus lalu tumis.',
                'strMealThumb': 'https://example.com/mie.jpg',
              },
            ],
          }),
          200,
        );
      });

      final provider = RecipeProvider(ApiService(client: client));
      await provider.search('mie');

      expect(provider.status, RecipeStatus.loaded);
      expect(provider.recipes.length, 1);
      expect(provider.errorMessage, isNull);
    });

    test('search mengubah status menjadi empty saat meals null', () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'meals': null}), 200);
      });

      final provider = RecipeProvider(ApiService(client: client));
      await provider.search('tidakada');

      expect(provider.status, RecipeStatus.empty);
      expect(provider.recipes, isEmpty);
    });

    test('search mengubah status menjadi timeout saat ApiException timeout',
        () async {
      final client = MockClient((request) async {
        throw TimeoutException('timeout');
      });

      final provider = RecipeProvider(
        ApiService(client: client, timeout: const Duration(milliseconds: 50)),
      );
      await provider.search('egg');

      expect(provider.status, RecipeStatus.timeout);
      expect(provider.errorMessage, isNotNull);
    });
  });
}