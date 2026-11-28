import 'package:flutter_test/flutter_test.dart';
import 'package:oyun_blok_kacisi/oyun_blok_kacisi.dart';
import 'package:studio_core/core/level_plan.dart';
import 'package:studio_core/core/rng.dart';

/// QA kural testi: rastgele (yanlış dokunuşlar dahil) oynanışta tahta hiçbir
/// zaman çözülemez duruma düşmemeli. Kapalı blok engele kadar kayar; bu,
/// yalnız kendi şeridinde ilerlediği için kilitlenme yaratmaz (test ölçer).
void main() {
  final rules = EscapeRules();
  final planner = LevelPlanner(gameId: rules.gameId, optionalMechanics: rules.optionalMechanics);
  test('rastgele dokunuşlarla kilitlenme yok', () {
    var deadlocks = 0;
    for (var lv = 1; lv <= 400; lv += 3) {
      final l = rules.build(planner.spec(lv)).puzzle;
      final r = SeededRandom(lv * 31 + 7);
      for (var game = 0; game < 4; game++) {
        final g = EscapeGame(l);
        for (var t = 0; t < 200 && !g.won; t++) {
          g.tap(r.nextInt(g.blocks.length));
          if (g.solveCount() < 0) {
            deadlocks++;
            break;
          }
        }
      }
    }
    expect(deadlocks, 0, reason: 'çözülemez duruma düşülen oyun sayısı');
  });
}
