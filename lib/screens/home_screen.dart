import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'quick_add_screen.dart';
import 'items_screen.dart';
import 'books_screen.dart';
import 'games_screen.dart';
import 'locations_screen.dart';
import 'borrowed_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _pages = const [
    DashboardScreen(),
    QuickAddScreen(),
    ItemsScreen(),
    BooksScreen(),
    GamesScreen(),
    LocationsScreen(),
    BorrowedScreen(),
  ];

  final _labels = ['Home', 'Quick Add', 'Items', 'Books', 'Games', 'Locations', 'Borrowed'];
  final _icons = [Icons.home, Icons.add_circle, Icons.inventory_2, Icons.menu_book, Icons.sports_esports, Icons.place, Icons.swap_horiz];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _pages[_index],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.foreground, width: 2)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          backgroundColor: AppColors.background,
          selectedItemColor: AppColors.accent,
          unselectedItemColor: AppColors.mutedForeground,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: List.generate(_labels.length, (i) => BottomNavigationBarItem(
            icon: Icon(_icons[i]),
            label: _labels[i],
          )),
        ),
      ),
    );
  }
}
