import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/component_doc.dart';
import '../../catalog/doc_widgets.dart';

const _group = 'Motorista';

final driverDocs = <ComponentDoc>[
  ComponentDoc(
    id: 'level-progress-card',
    name: 'LevelProgressCard',
    group: _group,
    source: 'level_progress_card.dart',
    summary:
        'Cartão da gamificação do motorista: nível, pontos verdes, barra até o '
        'próximo nível e o benefício atual (desconto nos eletropostos). Recebe '
        'os números prontos: as regras de nível ficam no app.',
    demo: (_) => const _LevelPlayground(),
    code: r'''
final level = DriverLevel.forPoints(profile.points);
final next = level.next;

LevelProgressCard(
  levelName: level.label,            // 'Prata'
  points: profile.points,            // 820
  levelMinPoints: level.minPoints,   // 500
  nextLevelName: next?.label,        // 'Ouro' (null no nível máximo)
  nextLevelPoints: next?.minPoints,  // 1500
  benefit: '${level.discountPercent}% de desconto nos eletropostos',
)
''',
    props: const [
      PropDoc('levelName', 'String', 'Nome do nível atual.', isRequired: true),
      PropDoc('points', 'int', 'Pontos verdes do motorista.', isRequired: true),
      PropDoc(
        'levelMinPoints',
        'int',
        'Pontos onde o nível atual começa.',
        isRequired: true,
      ),
      PropDoc('nextLevelName', 'String?', 'Próximo nível; null no máximo.'),
      PropDoc('nextLevelPoints', 'int?', 'Pontos do próximo nível.'),
      PropDoc('benefit', 'String?', 'Benefício do nível, em uma frase.'),
      PropDoc(
        'icon',
        'IconData',
        'Ícone do selo.',
        defaultValue: 'Icons.military_tech_rounded',
      ),
    ],
    dos: const [
      'Topo da aba Conquistas do motorista.',
      'Benefício concreto em vez de genérico ("10% de desconto…").',
    ],
    donts: const ['Calcular nível dentro do componente: passe os números.'],
    accessibility:
        'A barra é anunciada como "Progresso para Ouro: 32%" (ou "Nível '
        'máximo").',
  ),
  ComponentDoc(
    id: 'charging-station-tile',
    name: 'ChargingStationTile',
    group: _group,
    source: 'charging_station_tile.dart',
    summary:
        'Linha de um eletroposto: nome, distância, endereço, conector, selo de '
        'parceiro, preço por kWh já com o desconto do motorista e o '
        'percentual de desconto.',
    demo: (_) => const _StationPlayground(),
    code: r'''
ChargingStationTile(
  name: station.name,
  address: station.address,
  distance: formatDistance(meters),
  pricePerKwhCents: station.pricePerKwhCents,   // preço cheio
  discountPercent: Gamification.discountPercent(level, station),
  connector: station.connector,
  isPartner: station.isPartner,
  isHere: profile.checkedInStationId == station.id,
  onTap: () => viewModel.openStation(context, station),
)
''',
    props: const [
      PropDoc('name', 'String', 'Nome do eletroposto.', isRequired: true),
      PropDoc('address', 'String', 'Endereço curto.', isRequired: true),
      PropDoc('distance', 'String', 'Distância formatada.', isRequired: true),
      PropDoc(
        'pricePerKwhCents',
        'int',
        'Preço cheio por kWh, em centavos.',
        isRequired: true,
      ),
      PropDoc(
        'discountPercent',
        'int',
        'Desconto do motorista (0 a 100).',
        isRequired: true,
      ),
      PropDoc('connector', 'String?', 'Tipo e potência do conector.'),
      PropDoc('isPartner', 'bool', 'Selo "Parceiro".', defaultValue: 'false'),
      PropDoc(
        'isHere',
        'bool',
        'Borda e selo "Você está aqui".',
        defaultValue: 'false',
      ),
      PropDoc('onTap', 'VoidCallback?', 'Abrir o eletroposto.'),
    ],
    dos: const ['Lista ordenada por distância, mais perto primeiro.'],
    donts: const ['Mostrar só o preço cheio: o desconto é o que motiva.'],
    accessibility:
        'Lido como um botão: "Eletroposto Girassóis, 1,2 km, R\$ 1,86 por kWh, '
        '15% de desconto, parceiro".',
  ),
];

class _LevelPlayground extends StatefulWidget {
  const _LevelPlayground();

  @override
  State<_LevelPlayground> createState() => _LevelPlaygroundState();
}

class _LevelPlaygroundState extends State<_LevelPlayground> {
  static const _levels = [
    ('Bronze', 0, 'Prata', 500, 5),
    ('Prata', 500, 'Ouro', 1500, 10),
    ('Ouro', 1500, 'Diamante', 3000, 15),
    ('Diamante', 3000, null, null, 20),
  ];
  double _points = 820;

  @override
  Widget build(BuildContext context) {
    final points = _points.round();
    final level = _levels.lastWhere((l) => points >= l.$2);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pontos: $points'),
        Slider(
          value: _points,
          max: 3500,
          divisions: 70,
          onChanged: (v) => setState(() => _points = v),
        ),
        LevelProgressCard(
          levelName: level.$1,
          points: points,
          levelMinPoints: level.$2,
          nextLevelName: level.$3,
          nextLevelPoints: level.$4,
          benefit: '${level.$5}% de desconto nos eletropostos',
        ),
      ],
    );
  }
}

class _StationPlayground extends StatefulWidget {
  const _StationPlayground();

  @override
  State<_StationPlayground> createState() => _StationPlaygroundState();
}

class _StationPlaygroundState extends State<_StationPlayground> {
  bool _partner = true;
  bool _here = false;
  int _discount = 15;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Controls(
          children: [
            ChoiceControl<int>(
              values: const [0, 10, 15, 30],
              selected: _discount,
              labelOf: (v) => '$v%',
              onChanged: (v) => setState(() => _discount = v),
            ),
            SwitchControl(
              label: 'parceiro',
              value: _partner,
              onChanged: (v) => setState(() => _partner = v),
            ),
            SwitchControl(
              label: 'você está aqui',
              value: _here,
              onChanged: (v) => setState(() => _here = v),
            ),
          ],
        ),
        ChargingStationTile(
          name: 'Eletroposto Girassóis',
          address: 'Av. Teotônio Segurado, Centro',
          distance: '1,2 km',
          pricePerKwhCents: 219,
          discountPercent: _discount,
          connector: 'CCS2 · 60 kW',
          isPartner: _partner,
          isHere: _here,
          onTap: () {},
        ),
      ],
    );
  }
}
