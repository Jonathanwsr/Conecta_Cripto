import 'package:flutter/material.dart';
import '../models/exchange_model.dart';
import '../services/exchange_service/exchange_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/app_drawer.dart';
import '../widgets/bottom_drawer.dart'; 

class ExchangesPage extends StatefulWidget {
  const ExchangesPage({Key? key}) : super(key: key);

  @override
  State<ExchangesPage> createState() => _ExchangesPageState();
}

class _ExchangesPageState extends State<ExchangesPage> {
  late Future<List<Exchange>> _futureExchanges;
  final ExchangeService _exchangeService = ExchangeService();

  @override
  void initState() {
    super.initState();
    _futureExchanges = _exchangeService.getExchanges();
  }

 
  void _refreshExchanges() {
    setState(() {
      _futureExchanges = _exchangeService.getExchanges();
    });
  }

  @override
  Widget build(BuildContext context) {
  
    return Scaffold(
      backgroundColor: Colors.black,
      drawer: AppDrawer(
             accentColor: Colors.black,
        textColor: const Color.fromARGB(255, 8, 7, 7),
      ),
      bottomSheet: BottomDrawer(
        accentColor: Colors.black,
        textColor: Colors.white,
      ),
      appBar: AppBar(
        title: const Text(
          'Corretoras', 
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black, 
        foregroundColor: Colors.white, 
        centerTitle: true,
        elevation: 0, // Sem sombra
      ),
     

      body: SafeArea(
        child: FutureBuilder<List<Exchange>>(
          future: _futureExchanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.greenAccent), 
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.redAccent, size: 50),
                      const SizedBox(height: 10),
                      Text(
                        'Erro ao carregar corretoras.', 
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${snapshot.error}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text("Tentar Novamente"), 
                        onPressed: _refreshExchanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.greenAccent,
                          foregroundColor: Colors.black,
                        ),
                      )
                    ],
                  ),
                ),
              );
            }
          

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'Nenhuma exchange encontrada.',
                  style: TextStyle(fontSize: 16, color: Colors.white70), 
                ),
              );
            }

            final exchanges = snapshot.data!;

            return RefreshIndicator(
              onRefresh: () async => _refreshExchanges(),
              color: Colors.greenAccent, 
              backgroundColor: Colors.black,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, 
                  vertical: 10,
                ),
                itemCount: exchanges.length,
                itemBuilder: (context, index) {
                  final exchange = exchanges[index];
                  
                 
                  return Card(
                    color: const Color.fromARGB(255, 22, 22, 22), 
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      leading: exchange.image != null &&
                              exchange.image!.isNotEmpty
                          ? CircleAvatar(
                              radius: 26,
                              backgroundImage: NetworkImage(exchange.image!),
                              backgroundColor: Colors.transparent,
                            )
                          : CircleAvatar(
                              radius: 26,
                              backgroundColor: Colors.grey[800], 
                              child: const Icon(Icons.business, color: Colors.white70),
                            ),
                      title: Text(
                        exchange.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white, 
                        ),
                      ),
                      subtitle: Text(
                        'País: ${exchange.country ?? 'N/A'}\n'
                        'Volume 24h (BTC): ${exchange.tradeVolume24hBtc?.toStringAsFixed(2) ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.keyboard_arrow_right_rounded,
                        color: Colors.white70, 
                      ),
                      onTap: () => _showExchangeDetails(context, exchange),
                    ),
                  );
                  
                },
              ),
            );
          },
        ),
      ),
    );
  }


  void _showExchangeDetails(BuildContext context, Exchange exchange) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.grey[900], 
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (exchange.image != null && exchange.image!.isNotEmpty)
                  CircleAvatar(
                    radius: 45,
                    backgroundImage: NetworkImage(exchange.image!),
                    backgroundColor: Colors.transparent,
                  ),
                const SizedBox(height: 12),
                Text(
                  exchange.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.greenAccent, 
                  ),
                ),
                const SizedBox(height: 6),
                if (exchange.country != null)
                  Text(
                    'País: ${exchange.country}',
                    style: const TextStyle(color: Colors.white70), 
                  ),
                if (exchange.yearEstablished != null)
                  Text(
                    'Fundada em: ${exchange.yearEstablished}',
                    style: const TextStyle(color: Colors.white70), 
                  ),
                const SizedBox(height: 16),
                if (exchange.tradeVolume24hBtc != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[850], 
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Volume 24h: ${exchange.tradeVolume24hBtc!.toStringAsFixed(2)} BTC',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.greenAccent, 
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                if (exchange.url != null && exchange.url!.isNotEmpty)
                  InkWell(
                    onTap: () async {
                      final uri = Uri.parse(exchange.url!);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      }
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.link, color: Colors.greenAccent), 
                        SizedBox(width: 8),
                        Text(
                          'Visitar site oficial',
                          style: TextStyle(
                            color: Colors.greenAccent, 
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.greenAccent,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                if (exchange.description != null &&
                    exchange.description!.isNotEmpty)
                  Text(
                    exchange.description!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white, 
                      height: 1.4,
                    ),
                  ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        );
      },
    );
  }
}