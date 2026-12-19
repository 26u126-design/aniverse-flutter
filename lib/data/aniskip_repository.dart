import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/result.dart';
import 'models.dart';

class AniSkipRepository {
  Future<SkipTimes> fetchSkipTimes(int malId, int episodeNumber) async {
    if (malId <= 0 || malId >= 900000) {
      return const SkipTimes(source: 'default', opStart: 0, opEnd: 45);
    }
    try {
      return await withRetry(() async {
        final uri = Uri.parse(
          'https://api.aniskip.com/v2/skip-times/$malId/$episodeNumber?types=op&types=ed&episodeLength=0',
        );
        final res = await http.get(uri).timeout(const Duration(seconds: 4));
        if (res.statusCode != 200) {
          throw Exception('AniSkip HTTP ${res.statusCode}');
        }
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (data['found'] == true && data['results'] is List) {
          double? opStart, opEnd, edStart, edEnd;
          for (final item in (data['results'] as List<dynamic>).whereType<Map<String, dynamic>>()) {
            final type = item['skipType']?.toString();
            final interval = item['interval'] as Map<String, dynamic>?;
            if (interval == null) continue;
            if (type == 'op' || type == 'mixed-op') {
              opStart = (interval['startTime'] as num?)?.toDouble();
              opEnd = (interval['endTime'] as num?)?.toDouble();
            } else if (type == 'ed' || type == 'mixed-ed') {
              edStart = (interval['startTime'] as num?)?.toDouble();
              edEnd = (interval['endTime'] as num?)?.toDouble();
            }
          }
          return SkipTimes(
            source: 'aniskip',
            opStart: opStart,
            opEnd: opEnd,
            edStart: edStart,
            edEnd: edEnd,
          );
        }
        return const SkipTimes(source: 'manual', opStart: 0, opEnd: 85);
      });
    } catch (_) {
      return const SkipTimes(source: 'manual', opStart: 0, opEnd: 85);
    }
  }
}
