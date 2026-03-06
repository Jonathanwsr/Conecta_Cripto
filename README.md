Crypto Tracker App (Flutter + CoinGecko)Este é um aplicativo mobile desenvolvido com Flutter para rastreamento de criptomoedas em tempo real. O projeto consome a API pública do CoinGecko e oferece uma experiência completa de mercado, com foco em usabilidade, gráficos avançados e integração com Firebase.

🚀 Visão GeralA arquitetura do projeto foi desenhada seguindo o padrão de separação de responsabilidades (Models, Services e Screens), facilitando a manutenção e escalabilidade. O app conta com autenticação de usuário e persistência de dados em nuvem.

🛠 Tecnologias e RecursosFramework: Flutter 3 / DartAPI de Dados: REST API pública do CoinGeckoBackend & Auth: Firebase (Authentication, Firestore, Storage)Gráficos: Pacote fl_chart para visualização de dados e OHLCGerenciamento de Estado: Simple State Management (setState)UI/UX: Interface responsiva, moderna e com suporte a pesquisa local

📌 Funcionalidades PrincipaisMarket Explorer: Pesquisa em tempo real na lista completa de moedas.Conversor: Conversão dinâmica entre criptoativos e moedas fiduciárias (Fiat).Tickers: Visualização de pares de negociação (ex: BTC/USDT) em diversas exchanges.Gráficos Avançados: Gráficos de linha (histórico de preço) e Candlestick (OHLC).Trending & Categorias: Explore moedas em alta, categorias específicas e exchanges.Favoritos: Sistema de salvamento local para acesso rápido.Perfil do Usuário: Autenticação completa e upload de foto via Firebase.

🌍 Detalhes da API (CoinGecko)O aplicativo consome a Base URL: https://api.coingecko.com/api/v3RotaDescriçãoTela Relacionada/coins/marketsPreços e variações de mercadoSearchPage / ConverterPage/coins/{id}/market_chartDados históricos para gráficos de linhaMarketChartScreen/coins/{id}/tickersPares de negociação por moedaTickerScreen/coins/{id}/ohlcDados de CandlestickOhlcScreen/simple/priceConversão direta de valoresConverterPage/search/trendingLista de moedas em altaTrendingPage/exchangesLista de corretoras disponíveisExchangesPage

🏛 Arquitetura do Projeto

🧩 Modelscoin_model.dart: Estrutura básica da moeda (preço, market cap, variação).ticker_model.dart: Dados de negociação e volumes por mercado.ohlc_model.dart: Estrutura para abertura, alta, baixa e fechamento.⚙️ Servicescoin_service.dart: Gerencia chamadas de mercado e listagem principal.ohlc_service.dart: Trata os dados temporais para geração de gráficos.converter_service.dart: Lógica de conversão monetária.Firebase Service: Integração com Auth, Firestore e Storage.

📱 Screens (UI)SearchPage: Listagem e filtro de ativos.MarketChart/OhlcScreen: Visualização técnica de preços.Trending/Exchanges: Descoberta de novas oportunidades e mercados.Profile/Login: Área restrita do usuário autenticado.🔧 Como rodar o projetoClone o repositório: git clone https://github.com/Jonathanwsr/crypto-backend.gitInstale as dependências: flutter pub getConfigure seu arquivo google-services.json do Firebase na pasta android/app.Execute o app: flutter run
