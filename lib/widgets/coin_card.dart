import 'package:flutter/material.dart';
import '../models/coin_model.dart';

class CoinCard extends StatelessWidget {
  final Coin coin;

  const CoinCard({super.key, required this.coin});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Image.network(coin.image, width: 40, height: 40),
        title: Text(coin.name),
        subtitle: Text('${coin.symbol.toUpperCase()} - \$${coin.currentPrice.toStringAsFixed(2)}'),
        trailing: Text(
          '${coin.priceChange24h.toStringAsFixed(2)}%',
          style: TextStyle(
            color: coin.priceChange24h >= 0 ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
