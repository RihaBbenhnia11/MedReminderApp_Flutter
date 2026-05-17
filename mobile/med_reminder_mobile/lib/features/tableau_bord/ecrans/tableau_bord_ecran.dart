import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/service_stockage_local.dart';
import '../../../core/widgets/chargement_widget.dart';
import '../providers/tableau_bord_provider.dart';

class TableauBordEcran extends ConsumerStatefulWidget {
  const TableauBordEcran({super.key});

  @override
  ConsumerState<TableauBordEcran> createState() => _TableauBordEcranState();
}

class _TableauBordEcranState extends ConsumerState<TableauBordEcran> {
  @override
  void initState() {
    super.initState();
    charger();
  }

  Future<void> charger() async {
    final utilisateurId =
        await ref.read(serviceStockageLocalProvider).getUtilisateurId();

    if (utilisateurId != null) {
      await ref
          .read(tableauBordProvider.notifier)
          .chargerStatistiques(utilisateurId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(tableauBordProvider);

    if (etat.chargement) return const ChargementWidget();

    if (etat.erreur != null) {
      return Center(child: Text(etat.erreur!));
    }

    final stats = etat.statistique;

    if (stats == null) {
      return const Center(child: Text('Aucune statistique disponible'));
    }

    return RefreshIndicator(
      onRefresh: charger,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              carte('Médicaments', stats.totalMedicaments, Icons.medication),
              carte('Interactions', stats.totalInteractions, Icons.warning),
              carte('Pris', stats.pris, Icons.check_circle),
              carte('Oubliés', stats.oublie, Icons.cancel),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            'Statistiques des rappels',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                barGroups: [
                  barre(0, stats.pris),
                  barre(1, stats.oublie),
                  barre(2, stats.reporte),
                  barre(3, stats.enAttente),
                ],
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const titres = ['Pris', 'Oubliés', 'Reportés', 'Attente'];
                        return Text(titres[value.toInt()]);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget carte(String titre, int valeur, IconData icon) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, size: 35, color: Colors.teal),
              const SizedBox(height: 8),
              Text(
                valeur.toString(),
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(titre),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData barre(int x, int y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y.toDouble(),
          width: 22,
        )
      ],
    );
  }
}