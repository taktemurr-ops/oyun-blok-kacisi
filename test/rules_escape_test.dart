import 'package:flutter_test/flutter_test.dart';
import 'package:oyun_blok_kacisi/oyun_blok_kacisi.dart';
import 'package:studio_core/core/level_plan.dart';
import 'package:studio_core/core/rng.dart';

/// QA kural testi: rastgele (yanlış dokunuşlar dahil) oynanışta tahta hiçbir
/// zaman çözülemez duruma düşmemeli (referans oyunlarda kapalı blok çarpıp
/// yerine döner; geri al olmadan kilitlenme olmamalı).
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

  test('kapalı blok yerinde kalır, çarpma sayılır', () {
    final l = rules.build(planner.spec(300)).puzzle;
    final g = EscapeGame(l);
    final i = [for (var k = 0; k < g.blocks.length; k++) if (!g.pathClear(g.blocks[k])) k].first;
    final before = g.serialize();
    final b = g.blocks[i];
    final (x, y) = (b.x, b.y);
    expect(g.tap(i), isNot(2));
    expect((g.blocks[i].x, g.blocks[i].y), (x, y));
    expect(g.bumps, 1);
    expect(g.moves, 1);
    g.undo();
    expect(g.serialize(), before);
  });
}
