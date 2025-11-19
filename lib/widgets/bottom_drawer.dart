import 'package:flutter/material.dart';
import '../screens/converter_page.dart';
import '../screens/favorites_page.dart';
import '../screens/search_page.dart';
import '../screens/trending_page.dart';

class BottomDrawer extends StatelessWidget {
  final Color accentColor;
  final Color textColor;

  const BottomDrawer({
    Key? key,
    required this.accentColor,
    required this.textColor,
  }) : super(key: key);

  void _navigate(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: accentColor,
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(Icons.trending_up, color: textColor, size: 28),
              tooltip: 'Tendências',
              onPressed: () => _navigate(context, const TrendingPage()),
            ),
            IconButton(
              icon: Icon(Icons.currency_exchange, color: textColor, size: 28),
              tooltip: 'Conversor',
              onPressed: () => _navigate(context, const ConverterPage()),
            ),
            IconButton(
              icon: Icon(Icons.star_rounded, color: textColor, size: 28),
              tooltip: 'Favoritos',
              onPressed: () => _navigate(context, const FavoritesPage()),
            ),
            IconButton(
              icon: Icon(Icons.search, color: textColor, size: 28),
              tooltip: 'Buscar',
              onPressed: () => _navigate(context, const SearchPage()),
            ),
          ],
        ),
      ),
    );
  }
}
