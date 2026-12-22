import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../attachments/attachments_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../medical_records/medical_records_screen.dart';
import '../patients/patient_detail_screen.dart';
import '../patients/patients_screen.dart';
import '../settings/settings_screen.dart';
import '../tutors/tutors_screen.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class VetAppShell extends ConsumerStatefulWidget {
  const VetAppShell({super.key});

  @override
  ConsumerState<VetAppShell> createState() => _VetAppShellState();
}

class _VetAppShellState extends ConsumerState<VetAppShell> {
  int _selectedIndex = 0;

  // Sub-views ativas sobre o módulo atual
  String? _openPatientId;
  bool _recordEditorOpen = false;
  String? _editingRecordId;
  String? _recordPreselectedPatientId;

  static const _navItems = [
    _NavItem('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
    _NavItem('Tutores', Icons.people_outline, Icons.people),
    _NavItem('Pacientes', Icons.pets_outlined, Icons.pets),
    _NavItem('Prontuários', Icons.assignment_outlined, Icons.assignment),
    _NavItem('Anexos e Exames', Icons.photo_library_outlined, Icons.photo_library),
    _NavItem('Agenda', Icons.calendar_month_outlined, Icons.calendar_month),
    _NavItem('Vacinas & Parasitas', Icons.vaccines_outlined, Icons.vaccines),
    _NavItem('Documentos', Icons.description_outlined, Icons.description),
    _NavItem('Configurações', Icons.settings_outlined, Icons.settings),
  ];

  void _selectNav(int idx) {
    setState(() {
      _selectedIndex = idx;
      _openPatientId = null;
      _recordEditorOpen = false;
      _editingRecordId = null;
      _recordPreselectedPatientId = null;
    });
  }

  void _openPatient(String patientId) {
    setState(() {
      _selectedIndex = 2;
      _openPatientId = patientId;
      _recordEditorOpen = false;
    });
  }

  void _openNewRecord({String? patientId}) {
    setState(() {
      _selectedIndex = 3;
      _recordEditorOpen = true;
      _editingRecordId = null;
      _recordPreselectedPatientId = patientId;
    });
  }

  void _openEditRecord(String recordId) {
    setState(() {
      _selectedIndex = 3;
      _recordEditorOpen = true;
      _editingRecordId = recordId;
      _recordPreselectedPatientId = null;
    });
  }

  Widget _buildBody() {
    if (_recordEditorOpen) {
      return MedicalRecordEditorScreen(
        key: ValueKey('rec-editor-${_editingRecordId ?? _recordPreselectedPatientId ?? 'new'}'),
        recordId: _editingRecordId,
        preselectedPatientId: _recordPreselectedPatientId,
        onClose: () => setState(() {
          _recordEditorOpen = false;
          _editingRecordId = null;
        }),
      );
    }

    if (_selectedIndex == 2 && _openPatientId != null) {
      return PatientDetailScreen(
        key: ValueKey('pet-detail-$_openPatientId'),
        patientId: _openPatientId!,
        onBack: () => setState(() => _openPatientId = null),
        onNewRecord: (petId) => _openNewRecord(patientId: petId),
        onOpenRecord: _openEditRecord,
      );
    }

    return switch (_selectedIndex) {
      0 => DashboardScreen(
          onNewTutor: () => showTutorFormDialog(context, ref),
          onNewPatient: () => showPatientFormDialog(context, ref),
          onNewRecord: ({patientId}) => _openNewRecord(patientId: patientId),
          onOpenPatient: _openPatient,
          onOpenRecord: _openEditRecord,
          onNavigateTab: _selectNav,
        ),
      1 => TutorsScreen(
          onOpenPatient: _openPatient,
          onAddPatientForTutor: (tutorId) => showPatientFormDialog(
            context,
            ref,
            preselectedTutorId: tutorId,
          ),
        ),
      2 => PatientsScreen(
          onOpenPatient: _openPatient,
          onNewRecordForPatient: (petId) => _openNewRecord(patientId: petId),
        ),
      3 => MedicalRecordsScreen(
          onNewRecord: ({patientId}) => _openNewRecord(patientId: patientId),
          onOpenRecord: _openEditRecord,
        ),
      4 => const AttachmentsScreen(),
      5 => Stage2OverviewScreen(mode: 'agenda', onOpenPatient: _openPatient),
      6 => Stage2OverviewScreen(
          mode: 'preventives',
          onOpenPatient: _openPatient,
        ),
      7 => Stage2OverviewScreen(
          mode: 'documents',
          onOpenPatient: _openPatient,
        ),
      _ => const SettingsScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vetStoreProvider);
    final isDark = state.themeMode == ThemeMode.dark;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            _DesktopSidebar(
              selectedIndex: _selectedIndex,
              profile: state.profile,
              pendingSync: state.pendingSyncCount,
              isDark: isDark,
              onSelect: _selectNav,
              onToggleTheme: () =>
                  ref.read(vetStoreProvider.notifier).toggleTheme(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: _buildBody()),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: VetColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.pets, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                state.profile.clinicName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Tema claro' : 'Tema escuro',
            onPressed: () => ref.read(vetStoreProvider.notifier).toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: _DesktopSidebar(
          selectedIndex: _selectedIndex,
          profile: state.profile,
          pendingSync: state.pendingSyncCount,
          isDark: isDark,
          onSelect: (idx) {
            Navigator.of(context).pop();
            _selectNav(idx);
          },
          onToggleTheme: () =>
              ref.read(vetStoreProvider.notifier).toggleTheme(),
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex < 5 ? _selectedIndex : 0,
        onDestinationSelected: _selectNav,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Painel',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Tutores',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Pacientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Prontuário',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Anexos',
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.selectedIndex,
    required this.profile,
    required this.pendingSync,
    required this.isDark,
    required this.onSelect,
    required this.onToggleTheme,
  });

  final int selectedIndex;
  final VetProfile profile;
  final int pendingSync;
  final bool isDark;
  final void Function(int idx) onSelect;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: SizedBox(
        width: 264,
        child: SafeArea(
          child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [VetColors.primary, VetColors.primaryLight],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.pets, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.clinicName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          profile.crmvFormatted,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: VetColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: (pendingSync == 0
                          ? VetColors.success
                          : VetColors.warning)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      pendingSync == 0
                          ? Icons.offline_pin_outlined
                          : Icons.sync,
                      size: 16,
                      color: pendingSync == 0
                          ? VetColors.success
                          : VetColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pendingSync == 0
                            ? 'Offline-First • Sincronizado'
                            : 'Offline • $pendingSync pendente(s)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: pendingSync == 0
                              ? VetColors.success
                              : VetColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: _VetAppShellState._navItems.length,
                itemBuilder: (context, idx) {
                  final item = _VetAppShellState._navItems[idx];
                  final selected = selectedIndex == idx;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: ListTile(
                      dense: true,
                      selected: selected,
                      selectedTileColor:
                          VetColors.primary.withValues(alpha: 0.12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        selected ? item.selectedIcon : item.icon,
                        color: selected
                            ? VetColors.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? VetColors.primary : null,
                        ),
                      ),
                      onTap: () => onSelect(idx),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: VetColors.primary.withValues(alpha: 0.14),
                    foregroundColor: VetColors.primary,
                    child: Text(
                      VetFormatters.initials(profile.fullName),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Etapa 1 • MVP Clínico',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isDark ? 'Tema claro' : 'Tema escuro',
                    onPressed: onToggleTheme,
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
