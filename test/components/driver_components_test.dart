import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('LevelProgressCard', () {
    testWidgets('shows level, points, missing points and benefit', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 360,
            child: LevelProgressCard(
              levelName: 'Prata',
              points: 1000,
              levelMinPoints: 500,
              nextLevelName: 'Ouro',
              nextLevelPoints: 1500,
              benefit: '10% de desconto nos eletropostos',
            ),
          ),
        ),
      );
      expect(find.text('Nível Prata'), findsOneWidget);
      expect(find.text('1000 pontos verdes'), findsOneWidget);
      expect(find.text('Faltam 500 pontos para o nível Ouro'), findsOneWidget);
      expect(find.text('10% de desconto nos eletropostos'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const Key('level_progress')),
      );
      expect(bar.value, closeTo(0.5, 0.001));
    });

    testWidgets('top level shows a full bar', (tester) async {
      const card = LevelProgressCard(
        levelName: 'Diamante',
        points: 3200,
        levelMinPoints: 3000,
      );
      expect(card.isTopLevel, isTrue);
      expect(card.progress, 1);
      await tester.pumpWidget(wrap(const SizedBox(width: 360, child: card)));
      expect(find.text('Você está no nível máximo!'), findsOneWidget);
    });
  });

  group('ChargingStationTile', () {
    testWidgets('shows the discounted price, discount and partner tag', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 380,
            child: ChargingStationTile(
              name: 'Eletroposto Girassóis',
              address: 'Centro',
              distance: '1,2 km',
              pricePerKwhCents: 200,
              discountPercent: 20,
              connector: 'CCS2 · 60 kW',
              isPartner: true,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      expect(find.text('Eletroposto Girassóis'), findsOneWidget);
      expect(find.text(r'R$ 1,60/kWh'), findsOneWidget);
      expect(find.text('-20%'), findsOneWidget);
      expect(find.text('Parceiro'), findsOneWidget);
      await tester.tap(find.byType(ChargingStationTile));
      expect(taps, 1);
    });

    testWidgets('no discount badge at 0% and "here" tag when checked in', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 380,
            child: ChargingStationTile(
              name: 'Eletroposto UFT',
              address: 'Campus',
              distance: '300 m',
              pricePerKwhCents: 209,
              discountPercent: 0,
              isHere: true,
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('station_discount')), findsNothing);
      expect(find.text('Você está aqui'), findsOneWidget);
    });
  });
}
