import 'package:flutter_test/flutter_test.dart';
import 'package:lab4_foodie/main.dart';
void main() {
  test('Recipe parses JSON', () {
    final recipe = Recipe.fromJson({'name':'Toast','category':'Breakfast','emoji':'🥑','minutes':10,'description':'Simple','ingredients':['Bread'],'steps':['Toast bread']});
    expect(recipe.name, 'Toast');
    expect(recipe.minutes, 10);
    expect(recipe.ingredients.single, 'Bread');
  });
}
