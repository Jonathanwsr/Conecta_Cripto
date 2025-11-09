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

Firestore (Banco de Dados): Onde guardar suas moedas favoritas.

fl_chart: Um "kit" de peças prontas para desenhar os gráficos bonitos de linha e de vela, para que o programador não precise desenhá-los "na mão".


