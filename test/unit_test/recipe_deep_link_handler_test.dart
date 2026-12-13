import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/recipe_deep_link_handler.dart';

void main() {
  group('RecipeDeepLinkHandler.extractCode', () {
    test('reads the code from the query', () {
      expect(
        RecipeDeepLinkHandler.extractCode(
          Uri.parse('opennutritracker://import?code=H4sIabc_-'),
        ),
        'H4sIabc_-',
      );
    });

    test('keeps base64 padding in the query value', () {
      expect(
        RecipeDeepLinkHandler.extractCode(
          Uri.parse('opennutritracker://import?code=H4sIabc%3D%3D'),
        ),
        'H4sIabc==',
      );
    });

    test('reads the code from the path', () {
      expect(
        RecipeDeepLinkHandler.extractCode(
          Uri.parse('opennutritracker://import/H4sIabc'),
        ),
        'H4sIabc',
      );
    });

    test('ignores other schemes and hosts', () {
      expect(
        RecipeDeepLinkHandler.extractCode(
          Uri.parse('https://import?code=H4sIabc'),
        ),
        isNull,
      );
      expect(
        RecipeDeepLinkHandler.extractCode(
          Uri.parse('opennutritracker://settings?code=H4sIabc'),
        ),
        isNull,
      );
    });

    test('ignores a link without a code', () {
      expect(
        RecipeDeepLinkHandler.extractCode(
          Uri.parse('opennutritracker://import'),
        ),
        isNull,
      );
    });
  });
}
