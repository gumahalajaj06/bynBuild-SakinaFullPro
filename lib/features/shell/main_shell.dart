import 'package:flutter/material.dart';

import '../adhkar/adhkar_page.dart';
import '../home/home_page.dart';
import '../more/more_page.dart';
import '../quran/quran_page.dart';
import '../tasbeeh/tasbeeh_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _i,
        children: [
          HomePage(onNavigate: (i) => setState(() => _i = i)),
          const QuranPage(),
          const AdhkarPage(),
          const TasbeehPage(),
          const MorePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (i) => setState(() => _i = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'القرآن'),
          NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label: 'الأذكار'),
          NavigationDestination(
              icon: Icon(Icons.blur_circular_outlined),
              selectedIcon: Icon(Icons.blur_circular),
              label: 'المسبحة'),
          NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'المزيد'),
        ],
      ),
    );
  }
}
