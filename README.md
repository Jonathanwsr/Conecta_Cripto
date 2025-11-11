App de Criptomoedas (Flutter + CoinGecko)
Este é um aplicativo Flutter para rastreamento de criptomoedas que consome a API pública e gratuita do CoinGecko. Ele exibe dados completos sobre o mercado, com foco em usabilidade, pesquisa, gráficos e informações de mercado.

📄 Visão Geral
O projeto foi construído com uma arquitetura baseada em Models, Services e Screens, garantindo uma separação clara entre lógica de negócio, dados e interface do usuário. Ele também se integra ao Firebase para autenticação e gerenciamento de perfil de usuário.

💡 Tecnologias e Recursos Utilizados
Flutter 3 / Dart

API REST pública do CoinGecko

Firebase (Auth, Firestore, Storage)

Pacote fl_chart para gráficos dinâmicos

Gerenciamento de estado simples (setState)

Pesquisa local com TextField

Interface responsiva e moderna

📌 FuncionalIDADES PRINCIPAIS
Pesquisar criptomoedas na lista completa.

Converter valores entre cripto e moedas fiduciárias.

Ver pares de negociação (ex: BTC/USDT) para cada moeda.

Visualizar gráficos de preço (Linha) e OHLC (Candlestick).

Explorar moedas em alta (Trending), categorias e exchanges.

Favoritar moedas (com armazenamento local).

Login de usuário e foto de perfil (via Firebase).

🌍 API Utilizada (CoinGecko Gratuita)
Base da API: https://api.coingecko.com/api/v3

O app usa as seguintes rotas:

Rota	Descrição	Tela Relacionada
/coins/markets	Lista de criptos, preços e variações	SearchPage / ConverterPage
/coins/{id}/market_chart	Dados históricos para gráficos de linha	MarketChartScreen
/coins/{id}/tickers	Lista de pares de negociação	TickerScreen
/coins/{id}/ohlc	Dados OHLC (candlestick)	OhlcScreen
/simple/supported_vs_currencies	Moedas fiduciárias suportadas	SupportedCurrenciesScreen
/simple/price	Conversão direta de valores	ConverterPage
/search/trending	Lista de moedas em alta	TrendingPage
/exchanges	Lista de corretoras (exchanges)	ExchangesPage
/coins/categories/list	Lista de categorias de moedas	CategoriesPage

Exportar para as Planilhas

🏛️ Arquitetura do Projeto
A aplicação segue uma divisão clara de responsabilidades:

🧩 Models (Modelos de Dados)
Definem a estrutura dos dados recebidos da API.

coin_model.dart: Modela a criptomoeda básica (id, nome, símbolo, preço, variação 24h, imagem).

ticker_model.dart: Modela os pares de negociação (base, target, preço, volume, nome do mercado).

ohlc_model.dart: Modela os dados de candlestick (data, abertura, alta, baixa, fechamento).

⚙️ Services (Lógica de Negócio e API)
Classes responsáveis por fazer as chamadas de rede para a API do CoinGecko e tratar os dados.

coin_service.dart: Busca a lista principal de moedas (/coins/markets).

ticker_service.dart: Busca os pares de negociação para uma moeda específica (/coins/{id}/tickers).

ohlc_service.dart: Busca dados OHLC para os gráficos (1, 7, 14, 30 dias, etc.).

supported_currencies_service.dart: Busca a lista de moedas fiduciárias suportadas.

converter_service.dart: Realiza a conversão entre duas moedas (/simple/price).

📱 Telas (Screens / UI)
Componentes visuais que o usuário interage. Cada tela utiliza um ou mais Services para buscar e exibir dados.

SearchPage: Lista pesquisável de moedas.

ConverterPage: Permite conversão entre cripto e moedas fiduciárias.

SupportedCurrenciesScreen: Lista todas as moedas fiduciárias suportadas.

TickerScreen: Exibe pares de negociação (ex: BTC/USDT) de uma moeda.

OhlcScreen: Exibe gráficos OHLC (candlestick) e permite mudar o intervalo de dias.

MarketChartScreen: Gráfico de preços contínuo e histórico.

TrendingPage: Lista as moedas em alta no momento.

ExchangesPage: Lista as corretoras (exchanges) disponíveis.

CategoriesPage: Lista as categorias de criptomoedas.

FavoritesPage: Mostra moedas salvas localmente.

🧭 App Drawer (Menu Lateral) e Firebase
O menu lateral principal permite a navegação entre todas as telas listadas acima. Além disso, ele exibe a foto de perfil do usuário, que é integrada com o Firebase:

Firebase Auth: Para login e gerenciamento de sessão.

Firebase Storage: Para upload e armazenamento da foto de perfil.

Firebase Firestore: Para salvar dados do usuário vinculados ao seu login.

Versão 2: README Completo (Sem Emojis)
App de Criptomoedas (Flutter + CoinGecko)
Este é um aplicativo Flutter para rastreamento de criptomoedas que consome a API pública e gratuita do CoinGecko. Ele exibe dados completos sobre o mercado, com foco em usabilidade, pesquisa, gráficos e informações de mercado.

Visão Geral
O projeto foi construído com uma arquitetura baseada em Models, Services e Screens, garantindo uma separação clara entre lógica de negócio, dados e interface do usuário. Ele também se integra ao Firebase para autenticação e gerenciamento de perfil de usuário.

Tecnologias e Recursos Utilizados
Flutter 3 / Dart

API REST pública do CoinGecko

Firebase (Auth, Firestore, Storage)

Pacote fl_chart para gráficos dinâmicos

Gerenciamento de estado simples (setState)

Pesquisa local com TextField

Interface responsiva e moderna

FuncionalIDADES PRINCIPAIS
Pesquisar criptomoedas na lista completa.

Converter valores entre cripto e moedas fiduciárias.

Ver pares de negociação (ex: BTC/USDT) para cada moeda.

Visualizar gráficos de preço (Linha) e OHLC (Candlestick).

Explorar moedas em alta (Trending), categorias e exchanges.

Favoritar moedas (com armazenamento local).

Login de usuário e foto de perfil (via Firebase).

API Utilizada (CoinGecko Gratuita)
Base da API: https://api.coingecko.com/api/v3

O app usa as seguintes rotas:

Rota	Descrição	Tela Relacionada
/coins/markets	Lista de criptos, preços e variações	SearchPage / ConverterPage
/coins/{id}/market_chart	Dados históricos para gráficos de linha	MarketChartScreen
/coins/{id}/tickers	Lista de pares de negociação	TickerScreen
/coins/{id}/ohlc	Dados OHLC (candlestick)	OhlcScreen
/simple/supported_vs_currencies	Moedas fiduciárias suportadas	SupportedCurrenciesScreen
/simple/price	Conversão direta de valores	ConverterPage
/search/trending	Lista de moedas em alta	TrendingPage
/exchanges	Lista de corretoras (exchanges)	ExchangesPage
/coins/categories/list	Lista de categorias de moedas	CategoriesPage

Exportar para as Planilhas

Arquitetura do Projeto
A aplicação segue uma divisão clara de responsabilidades:

Models (Modelos de Dados)
Definem a estrutura dos dados recebidos da API.

coin_model.dart: Modela a criptomoeda básica (id, nome, símbolo, preço, variação 24h, imagem).

ticker_model.dart: Modela os pares de negociação (base, target, preço, volume, nome do mercado).

ohlc_model.dart: Modela os dados de candlestick (data, abertura, alta, baixa, fechamento).

Services (Lógica de Negócio e API)
Classes responsáveis por fazer as chamadas de rede para a API do CoinGecko e tratar os dados.

coin_service.dart: Busca a lista principal de moedas (/coins/markets).

ticker_service.dart: Busca os pares de negociação para uma moeda específica (/coins/{id}/tickers).

ohlc_service.dart: Busca dados OHLC para os gráficos (1, 7, 14, 30 dias, etc.).

supported_currencies_service.dart: Busca a lista de moedas fiduciárias suportadas.

converter_service.dart: Realiza a conversão entre duas moedas (/simple/price).

Telas (Screens / UI)
Componentes visuais que o usuário interage. Cada tela utiliza um ou mais Services para buscar e exibir dados.

SearchPage: Lista pesquisável de moedas.

ConverterPage: Permite conversão entre cripto e moedas fiduciárias.

SupportedCurrenciesScreen: Lista todas as moedas fiduciárias suportadas.

TickerScreen: Exibe pares de negociação (ex: BTC/USDT) de uma moeda.

OhlcScreen: Exibe gráficos OHLC (candlestick) e permite mudar o intervalo de dias.

MarketChartScreen: Gráfico de preços contínuo e histórico.

TrendingPage: Lista as moedas em alta no momento.

ExchangesPage: Lista as corretoras (exchanges) disponíveis.

CategoriesPage: Lista as categorias de criptomoedas.

FavoritesPage: Mostra moedas salvas localmente.

App Drawer (Menu Lateral) e Firebase
O menu lateral principal permite a navegação entre todas as telas listadas acima. Além disso, ele exibe a foto de perfil do usuário, que é integrada com o Firebase:

Firebase Auth: Para login e gerenciamento de sessão.

Firebase Storage: Para upload e armazenamento da foto de perfil.

Firebase Firestore: Para salvar dados do usuário vinculados ao seu login.
