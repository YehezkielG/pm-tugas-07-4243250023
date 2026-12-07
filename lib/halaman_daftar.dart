import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'tugas_kuliah.dart';
import 'tugas_model.dart';

enum FilterTugas {
  semua('Semua'),
  aktif('Aktif'),
  selesai('Selesai');

  const FilterTugas(this.label);
  final String label;
}

String formatTanggal(DateTime t) => '${t.day}/${t.month}/${t.year}';

// StatefulWidget hanya untuk filter (ephemeral state)
class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});

  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  FilterTugas _filter = FilterTugas.semua;

  List<TugasKuliah> _saring(List<TugasKuliah> semua) => switch (_filter) {
        FilterTugas.semua => semua,
        FilterTugas.aktif => semua.where((t) => !t.selesai).toList(),
        FilterTugas.selesai => semua.where((t) => t.selesai).toList(),
      };

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TugasModel>(); // state bersama
    final tampil = _saring(model.daftar);
    final skema = Theme.of(context).colorScheme;
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Planner Tugas Kuliah',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in FilterTugas.values)
                  FilterChip(
                    label: Text(f.label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
          ),
          Expanded(
            child: tampil.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.assignment_turned_in_outlined,
                            size: 56,
                            color: skema.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada tugas',
                            style: teks.titleMedium?.copyWith(
                              color: skema.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: tampil.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final t = tampil[i];
                      return Card(
                        elevation: 0,
                        color: t.selesai
                            ? skema.surfaceContainerLow
                            : skema.surfaceContainerHighest.withValues(
                                alpha: 0.45,
                              ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: t.selesai,
                            // read di dalam callback: tidak perlu mendengarkan
                            onChanged: (_) =>
                                context.read<TugasModel>().alihSelesai(t.id),
                          ),
                          title: Text(
                            t.judul,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: teks.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration:
                                  t.selesai ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.menu_book_outlined,
                                  size: 14,
                                  color: skema.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${t.matkul} · ${formatTanggal(t.tenggat)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: teks.bodySmall?.copyWith(
                                      color: skema.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Hapus tugas',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                context.read<TugasModel>().hapus(t.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tambah'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }
}

