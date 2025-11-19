import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../screens/ohlc_screen.dart';
import '../screens/ticker_screen.dart';
import '../screens/supported_currencies_screen.dart';
import '../screens/market_chart_screen.dart';
import '../Global/global_state.dart';
import '../screens/converter_page.dart';
import '../screens/trending_page.dart';
import '../screens/exchanges_page.dart';
import '../screens/favorites_page.dart';
import '../screens/search_page.dart';
import '../screens/news_page.dart';
import '../screens/categories_page.dart';
import '../login.dart';

class AppDrawer extends StatefulWidget {
  final String? email;
  final Color accentColor;
  final Color textColor;

  const AppDrawer({
    Key? key,
    this.email,
    required this.accentColor,
    required this.textColor,
  }) : super(key: key);

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  File? _imageFile;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserPhoto();
  }

  Future<void> _loadUserPhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists && doc.data()?['photoUrl'] != null) {
        setState(() {
          _imageUrl = doc['photoUrl'];
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      await _uploadImage();
    }
  }

  Future<void> _uploadImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _imageFile == null) return;

    try {
      final ref =
          FirebaseStorage.instance.ref().child('user_photos/${user.uid}.jpg');
      await ref.putFile(_imageFile!);
      final downloadUrl = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'photoUrl': downloadUrl,
        'email': user.email,
      }, SetOptions(merge: true));

      setState(() {
        _imageUrl = downloadUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto de perfil atualizada!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar imagem: $e')),
      );
    }
  }

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      splashColor: widget.accentColor.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Row(
          children: [
            Icon(icon, color: widget.accentColor, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  color: widget.textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Drawer(
      elevation: 8,
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      child: SafeArea(
        child: Column(
          children: [
          
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.accentColor.withOpacity(0.8),
                    widget.accentColor.withOpacity(0.5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    const BorderRadius.only(bottomLeft: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white,
                      backgroundImage: _imageUrl != null
                          ? NetworkImage(_imageUrl!)
                          : (_imageFile != null ? FileImage(_imageFile!) : null)
                              as ImageProvider?,
                      child: (_imageUrl == null && _imageFile == null)
                          ? Icon(Icons.person, size: 45, color: widget.accentColor)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.email ?? 'Usuário',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Toque na foto para alterar',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildMenuItem(
                      icon: Icons.search,
                      title: 'Buscar Criptomoedas',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => SearchPage()))),
                  _buildMenuItem(
                      icon: Icons.star_rounded,
                      title: 'Favoritos',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => FavoritesPage()))),
                  _buildMenuItem(
                      icon: Icons.article_outlined,
                      title: 'Notícias',
                      onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const NewsPage(
                                      coinId: 'all',
                                      coinName: 'Criptomoedas',
                                    )),
                          )),
                  _buildMenuItem(
                      icon: Icons.monetization_on,
                      title: 'Moedas Suportadas',
                      onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const SupportedCurrenciesScreen()),
                          )),
                  _buildMenuItem(
                      icon: Icons.candlestick_chart,
                      title: 'Gráfico OHLC',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const OhlcScreen()))),
                  _buildMenuItem(
                      icon: Icons.category_outlined,
                      title: 'Categorias',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CategoriesPage()))),
                  _buildMenuItem(
                      icon: Icons.show_chart,
                      title: 'Gráfico de Preços',
                      onTap: () {
                        final coinId = GlobalState.selectedCoinId ?? 'bitcoin';
                        final coinName =
                            GlobalState.selectedCoinName ?? 'Bitcoin';
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MarketChartScreen(
                              coinId: coinId,
                              coinName: coinName,
                            ),
                          ),
                        );
                      }),
                  _buildMenuItem(
                      icon: Icons.swap_horiz,
                      title: 'Pares de Negociação',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const TickerScreen()))),
                  _buildMenuItem(
                      icon: Icons.currency_exchange,
                      title: 'Converter',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ConverterPage()))),
                  _buildMenuItem(
                      icon: Icons.trending_up,
                      title: 'Tendências',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const TrendingPage()))),
                  _buildMenuItem(
                      icon: Icons.swap_horiz_rounded,
                      title: 'Corretoras',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ExchangesPage()))),
                ],
              ),
            ),

            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: ElevatedButton.icon(
                onPressed: () => _logout(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Sair da Conta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
