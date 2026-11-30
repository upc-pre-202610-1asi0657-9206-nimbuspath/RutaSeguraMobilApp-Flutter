import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../iam/application/driver_profile_provider.dart';
import '../iam/presentation/pages/profile_page.dart';
import '../trip_execution/presentation/pages/home_page.dart';

/// Contenedor principal con la barra inferior "Inicio / Perfil".
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  static const _profileTab = 1;

  late int _index = widget.initialIndex;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // La empresa pudo cambiar rutas o vehículo con la app en segundo plano.
    _lifecycle = AppLifecycleListener(onResume: _refreshProfile);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refreshProfile() => ref.invalidate(driverProfileProvider);

  /// [IndexedStack] mantiene Perfil montado, así que sus datos no se vuelven
  /// a pedir solos: se recargan cada vez que se entra a la pestaña.
  void _select(int index) {
    if (index == _profileTab && _index != _profileTab) _refreshProfile();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.small(
          heroTag: 'driver-notifications',
          tooltip: 'Notificaciones',
          onPressed: () => context.push('/notifications'),
          child: const Icon(Icons.notifications_outlined),
        ),
        body: IndexedStack(
          index: _index,
          children: [
            HomePage(onAvatarTap: () => _select(_profileTab)),
            const ProfilePage(),
          ],
        ),
        bottomNavigationBar: _BottomBar(
          index: _index,
          onChanged: _select,
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              _Item(
                icon: Icons.home_outlined,
                label: 'Inicio',
                selected: index == 0,
                onTap: () => onChanged(0),
              ),
              _Item(
                icon: Icons.person_outline_rounded,
                label: 'Perfil',
                selected: index == 1,
                onTap: () => onChanged(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.navy : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppText.body,
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
