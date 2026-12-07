import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'tugas_model.dart';

class HalamanStatistik extends StatelessWidget {
  const HalamanStatistik({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TugasModel>(); // otomatis ikut berubah
    final teks = Theme.of(context).textTheme;
    final skema = Theme.of(context).colorScheme;
    final progres = m.total == 0 ? 0.0 : m.jumlahSelesai / m.total;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Statistik Tugas',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: skema.primaryContainer,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Progres Penyelesaian',
                    style: teks.titleMedium?.copyWith(
                      color: skema.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progres,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${m.persenSelesai.toStringAsFixed(0)}% tugas telah selesai',
                    style: teks.bodyMedium?.copyWith(
                      color: skema.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _KartuStatistik(
            ikon: Icons.assignment_outlined,
            label: 'Total tugas',
            nilai: '${m.total}',
          ),
          _KartuStatistik(
            ikon: Icons.pending_actions_outlined,
            label: 'Tugas aktif',
            nilai: '${m.jumlahAktif}',
          ),
          _KartuStatistik(
            ikon: Icons.check_circle_outline,
            label: 'Selesai',
            nilai: '${m.jumlahSelesai}',
          ),
          _KartuStatistik(
            ikon: Icons.pie_chart_outline,
            label: 'Persentase selesai',
            nilai: '${m.persenSelesai.toStringAsFixed(0)}%',
          ),
        ],
      ),
    );
  }
}

class _KartuStatistik extends StatelessWidget {
  const _KartuStatistik({
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  final IconData ikon;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final skema = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(ikon, color: skema.primary),
        title: Text(label),
        trailing: Text(
          nilai,
          style: teks.headlineSmall?.copyWith(
            color: skema.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

