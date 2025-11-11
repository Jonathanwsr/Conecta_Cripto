# Conecta_Cripto



🚀 Explicando o Projeto do App de Criptomoedas
Imagine que você quer construir uma casa. O documento que você me enviou é a planta completa dessa casa. Ele não é a casa (o app pronto), mas diz a um construtor (programador) exatamente o que fazer, o que usar e como organizar tudo.

Vamos traduzir esse "tecniquês" parte por parte.

1. A Grande Ideia: O que o App Faz?
Em termos simples, este é um projeto para um aplicativo que monitora o preço de criptomoedas.

Pense nele como um app de previsão do tempo, mas para dinheiro digital (como Bitcoin, Ethereum, etc.). Ele mostra se o preço subiu ou desceu, exibe gráficos e permite até "converter" para saber quanto R$ 100 valeriam em Bitcoin.

2. De Onde Vêm as Informações? (A "API")
O app não inventa os preços. Ele precisa buscar essas informações em tempo real de algum lugar. É aí que entra a "API do CoinGecko".

Analogia Fácil: Pense na API como um cardápio gigante e gratuito de um restaurante (o CoinGecko).

O aplicativo (seu app) é o garçom.

O usuário (você) pede: "Quero ver o preço do Bitcoin!".

O "garçom" (app) vai até o "cardápio" (API) e faz um pedido exato: "Mesa 5 quer o item /coins/markets para a moeda 'bitcoin'".

O "cardápio" (API) devolve a informação: "Aqui está: R$ 350.000,00".

O "garçom" (app) então mostra isso para você de forma bonita na tela.

O documento lista todos os "pedidos" que o app sabe fazer (as "Rotas"), como /coins/markets (pedir a lista de moedas) ou /simple/price (pedir a conversão de um valor).

3. Como o App se Organiza por Dentro? (Models, Services, Screens)
O documento diz que o app tem uma "arquitetura" de 3 partes. Isso é só uma forma de organizar o código para não virar bagunça.

Vamos voltar à analogia do restaurante:

Screens (Telas): É o salão do restaurante. É tudo o que você, o cliente, vê. A tela de busca, a tela de gráfico, a tela do conversor. É a parte "bonita" e interativa.

Services (Serviços): São os garçons e cozinheiros. Eles fazem o trabalho pesado nos bastidores. Quando a "Tela" (salão) precisa de algo (ex: "o cliente quer ver o gráfico de 30 dias!"), ela chama um "Serviço" (garçom). Esse serviço vai até a "API" (cardápio/despensa), busca os dados, "cozinha" eles (organiza) e entrega de volta para a "Tela".

Models (Modelos): São as "fichas de receita". Um "Model" diz ao programa o formato exato dos dados. Por exemplo, o coin_model.dart é uma ficha que diz: "Toda 'moeda' tem que ter um nome (String), um símbolo (String), um preço (double) e uma imagem (String)". Isso garante que o "cozinheiro" (Service) sempre pegue os ingredientes certos da "API".

4. O que Você Pode Fazer no App? (As Telas)
O documento lista 10 telas principais, que são basicamente as funções do app:

SearchPage: Uma tela para procurar moedas.

ConverterPage: Uma calculadora para trocar uma moeda por outra (ex: Dólar por Bitcoin).

OhlcScreen: A tela que mostra aqueles gráficos complicados de "vela" (candlestick) que os traders usam para ver a alta e a baixa do dia.

TrendingPage: Mostra quais moedas estão "bombando" agora.

FavoritesPage: Permite salvar suas moedas favoritas para olhar rápido.

...e assim por diante (Exchanges, Categorias, etc.).

5. A "Caixa de Ferramentas" (Tecnologias Usadas)
Para construir a "casa" (o app), o projeto sugere usar ferramentas específicas:

Flutter / Dart: É a "linguagem" e a "máquina" de construção. A grande vantagem é que, com o mesmo código (a mesma "planta"), você constrói o app para Android e iPhone de uma vez só.

Firebase (Auth, Storage, Firestore): Pense no Firebase como um "faz-tudo" do Google. Em vez de o programador ter que criar um sistema de login e senha do zero (o que é muito difícil), o Firebase já entrega isso pronto. Ele cuida de:

Auth (Autenticação): Quem é você? (Login com Google, e-mail, etc.)

Storage (Armazenamento): Onde guardar sua foto de perfil.



O projeto está organizado em:

/models → Representações dos dados das moedas e APIs.

/services → Classes responsáveis por fazer requisições HTTP (camada de rede).

/screens → Telas da interface do usuário, com widgets e lógica visual.

🧩 MODELS
1. OhlcModel

Representa os dados de candlestick (OHLC = Open, High, Low, Close) de uma moeda.

class OhlcData {
  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;
}


Usado na tela OhlcScreen para renderizar o gráfico de preços históricos.

⚙️ SERVICES
1. OhlcService

Responsável por buscar os dados históricos de uma moeda usando a API pública do CoinGecko:

Endpoint: /coins/{id}/ohlc?vs_currency=usd&days={dias}

Retorna uma lista de candles (preços abertos, fechados, máximos e mínimos).

2. SupportedCurrenciesService

Busca todas as moedas suportadas pela API de conversão.
Exemplo: USD, BRL, EUR, BTC, ETH, etc.

Endpoint: /simple/supported_vs_currencies

Retorna uma lista de moedas que o usuário pode usar para converter ou exibir preços.

Usada em:

ConverterPage

SupportedCurrenciesScreen

3. CoinService (implícito nas telas de pesquisa e tendência)

Faz requisições para buscar informações gerais sobre criptomoedas:

/coins/markets

/search/trending

/exchanges

/coins/categories

Usado por várias telas para exibir rankings, categorias e informações gerais.

📱 SCREENS (TELAS)

A seguir, a explicação detalhada de cada tela do app:

1. SearchPage

Função: Permitir ao usuário buscar qualquer criptomoeda pelo nome ou símbolo.
Principais recursos:

Campo de texto com onChanged para busca instantânea.

Lista de resultados (nome, símbolo, preço e imagem).

A busca consome a rota /search do CoinGecko.

Objetivo: Encontrar moedas rapidamente e navegar para outras telas (detalhes, gráficos, etc.).

2. ConverterPage

Função: Converter valores entre duas moedas — por exemplo, converter 1 BTC → USD, BRL ou ETH.

Componentes principais:

Campo de entrada (TextField) para digitar o valor.

Dropdown com lista de moedas obtida pelo SupportedCurrenciesService.

Botão de conversão que chama o endpoint:

/simple/price?ids={moeda}&vs_currencies={moedaDestino}


Exibe o resultado da conversão.

Objetivo: Ferramenta prática de conversão entre moedas fiat e cripto.

3. TickerScreen

Função: Exibir os preços atuais das criptomoedas em tempo real (ticker).

Recursos:

Atualização automática (pull-to-refresh).

Listagem com nome, símbolo, preço atual e variação.

Usa a rota /coins/markets?vs_currency=usd&order=market_cap_desc.

Objetivo: Fornecer uma visão geral de mercado com os ativos mais populares.

4. OhlcScreen

Função: Exibir o gráfico de variação histórica (OHLC) de uma moeda.

Destaques técnicos:

Campo de busca para escolher a moeda (Bitcoin, Ethereum, etc.).

Dropdown de período (1, 7, 14, 30, 90, 365 dias).

Gráfico com fl_chart (LineChart).

Tratamento de erro e indicador de carregamento.

Objetivo: Mostrar como o preço de uma moeda evoluiu com o tempo.

5. SupportedCurrenciesScreen

Função: Mostrar todas as moedas suportadas pela API.

Interface:

Lista simples com as siglas das moedas (USD, BRL, EUR, BTC...).

Botão de atualização para recarregar a lista.

Objetivo: Ajudar o usuário a saber quais pares de moedas podem ser usados na conversão.

6. TrendingPage

Função: Exibir as criptomoedas mais populares no momento.

Recursos:

Lista vinda da rota /search/trending.

Mostra nome, símbolo e posição no ranking de popularidade.

Objetivo: Destacar as moedas com maior volume de busca e interesse.

7. ExchangesPage

Função: Listar as principais corretoras (exchanges) de criptomoedas.

Dados da API:

/exchanges

Campos: nome, país, volume de trade, número de moedas listadas.

Objetivo: Exibir onde é possível negociar as criptos listadas.

8. CategoriesPage

Função: Listar as categorias de criptomoedas (como DeFi, Metaverse, Gaming, etc.)

Endpoint usado:
/coins/categories

Exibe:

Nome da categoria.

Market Cap total.

Variação percentual nas últimas 24h.

Objetivo: Ajudar o usuário a entender o desempenho por setor do mercado cripto.

9. FavoritesPage

Função: Permitir que o usuário salve suas moedas favoritas.

Detalhes:

Armazena localmente (ex: SharedPreferences).

Exibe lista de moedas marcadas como favoritas.

Permite remover moedas da lista.

Objetivo: Criar uma área personalizada com os ativos preferidos do usuário.

🌍 ROTAS USADAS (versão gratuita da API CoinGecko)

Todas as telas utilizam endpoints gratuitos da CoinGecko (sem autenticação):

Tela	Endpoint	Descrição
SearchPage	/search	Busca moedas por nome/símbolo
ConverterPage	/simple/price	Converte valores entre moedas
SupportedCurrenciesScreen	/simple/supported_vs_currencies	Lista moedas suportadas
TickerScreen	/coins/markets	Exibe preços atuais
OhlcScreen	/coins/{id}/ohlc	Busca dados históricos OHLC
TrendingPage	/search/trending	Moedas mais buscadas
ExchangesPage	/exchanges	Lista de corretoras
CategoriesPage	/coins/categories	Categorias de moedas
FavoritesPage	— (local storage)	Salva favoritos no dispositivo

Firestore (Banco de Dados): Onde guardar suas moedas favoritas.

fl_chart: Um "kit" de peças prontas para desenhar os gráficos bonitos de linha e de vela, para que o programador não precise desenhá-los "na mão".


