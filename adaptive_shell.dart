import 'package:flutter/material.dart';
import '../../core/app_controller.dart';
import '../analytics/analytics_screen.dart';
import '../calendar/calendar_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../explore/explore_screen.dart';
import '../progression/progression_screen.dart';
import '../routines/routines_screen.dart';
import '../settings/settings_screen.dart';

class AdaptiveShell extends StatefulWidget {
  final InroutineController controller;

  const AdaptiveShell({super.key, required this.controller});

  @override
  State<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends State<AdaptiveShell> {
  int _index = 0;

  static const _items = [
    (label: 'Home', fullLabel: 'Dashboard', icon: Icons.dashboard_rounded),
    (label: 'Routines', fullLabel: 'My Routines', icon: Icons.checklist_rounded),
    (label: 'Calendar', fullLabel: 'Calendar', icon: Icons.calendar_month_rounded),
    (label: 'Progress', fullLabel: 'Progression', icon: Icons.military_tech_rounded),
    (label: 'Analytics', fullLabel: 'Analytics', icon: Icons.analytics_rounded),
    (label: 'Explore', fullLabel: 'Explore', icon: Icons.explore_rounded),
    (label: 'Settings', fullLabel: 'Settings', icon: Icons.settings_rounded),
  ];

  void _openTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final screens = [
      DashboardScreen(controller: c, onNavigate: _openTab),
      RoutinesScreen(controller: c),
      CalendarScreen(controller: c),
      ProgressionScreen(controller: c),
      AnalyticsScreen(controller: c),
      ExploreScreen(controller: c, onImported: () => _openTab(1)),
      SettingsScreen(controller: c),
    ];

    final page = screens[_index];

    if (isWide) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _openTab,
                labelType: NavigationRailLabelType.all,
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'IN',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                destinations: _items
                    .map(
                      (item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        label: Text(item.label),
                      ),
                    )
                    .toList(),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: page),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'INROUTINE',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'Explore Library',
            onPressed: () => _openTab(5),
            icon: Icon(
              Icons.explore_rounded,
              color: _index == 5 ? const Color(0xFF3B82F6) : null,
            ),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => c.setDarkMode(!c.isDarkMode),
            icon: Icon(c.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _openTab(6),
            icon: Icon(
              Icons.settings_rounded,
              color: _index == 6 ? const Color(0xFF3B82F6) : null,
            ),
          ),
        ],
      ),
      body: SafeArea(child: page),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index > 4 ? 4 : _index,
        onDestinationSelected: _openTab,
        destinations: _items
            .take(5)
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
