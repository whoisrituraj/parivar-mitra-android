import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../state/session_controller.dart';
import '../widgets/pm_widgets.dart';
import 'ai_screen.dart';
import 'book_screen.dart';
import 'home_screen.dart';
import 'more_screen.dart';
import 'services_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  static const _pages = [
    HomeScreen(),
    AiScreen(),
    BookScreen(),
    ServicesScreen(),
    MoreScreen()
  ];

  @override
  Widget build(BuildContext context) {
    final language =
        context.select((SessionController session) => session.language);
    String t(String key) => AppStrings.t(language, key);
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: PmColors.border)),
          boxShadow: [
            BoxShadow(
                color: Color(0x19103F35), blurRadius: 16, offset: Offset(0, -2))
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) => setState(() => _index = index),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.home_outlined), label: t('home')),
              NavigationDestination(
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: t('ai')),
              NavigationDestination(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: t('book')),
              NavigationDestination(
                  icon: const Icon(Icons.grid_view_outlined),
                  label: t('services')),
              NavigationDestination(
                  icon: const Icon(Icons.more_horiz), label: t('more')),
            ],
          ),
        ),
      ),
    );
  }
}
