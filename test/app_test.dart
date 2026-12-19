import 'package:flutter_test/flutter_test.dart';
import 'package:aniverse_desktop/core/i18n.dart';
import 'package:aniverse_desktop/core/result.dart';
import 'package:aniverse_desktop/data/models.dart';

void main() {
  test('AnimeItem serializes and deserializes cleanly', () {
    const item = AnimeItem(
      malId: 16498,
      title: 'Attack on Titan',
      episodes: 25,
      score: 8.55,
      genres: ['Action', 'Drama'],
      listCategory: 'completed',
    );
    final decoded = AnimeItem.fromJson(item.toJson());
    expect(decoded.malId, 16498);
    expect(decoded.title, 'Attack on Titan');
    expect(decoded.episodes, 25);
    expect(decoded.listCategory, 'completed');
    expect(decoded.genres, ['Action', 'Drama']);
  });

  test('SourcePlugin resolves {title} placeholder with URL encoding', () {
    const plugin = SourcePlugin(
      id: 'test',
      name: 'Test Source',
      type: 'Official Free',
      description: 'Test',
      urlTemplate: 'https://example.com/search?q={title}',
      languages: ['en'],
    );
    expect(plugin.resolveUrl('One Piece Ep 1'), 'https://example.com/search?q=One%20Piece%20Ep%201');
  });

  test('AppStrings translates known keys and falls back to English', () {
    expect(AppStrings.t('ja', 'home'), 'ホーム');
    expect(AppStrings.t('hi', 'watch'), 'वॉच रूम');
    expect(AppStrings.t('unknown', 'home'), 'Home');
  });

  test('withRetry succeeds after transient failure', () async {
    var attempts = 0;
    final val = await withRetry(() async {
      attempts++;
      if (attempts < 2) throw Exception('transient');
      return 42;
    }, initialDelay: const Duration(milliseconds: 10));
    expect(val, 42);
    expect(attempts, 2);
  });
}
