# Crypto Wallet Manager Mobile

Aplicativo mobile desenvolvido em Flutter para acompanhamento de criptomoedas e gerenciamento de portfólios.

Este projeto está sendo desenvolvido como trabalho da disciplina **Desenvolvimento de Aplicativos Móveis**, no curso do IFMG.

O app mobile consome a API do projeto web **Crypto Portfolio Manager**, reaproveitando o backend Flask, as regras de negócio e o banco de dados em nuvem Turso.

## Objetivo

O objetivo do aplicativo é permitir que usuários acompanhem o mercado de criptomoedas e gerenciem seus portfólios diretamente pelo celular.

A proposta é manter o aplicativo mobile como interface de uso, enquanto o backend centraliza autenticação, cálculos, validações e persistência dos dados.

## Estado atual

O projeto ainda está em desenvolvimento, mas já possui uma base funcional com:

- autenticação integrada à API;
- cadastro de novos usuários;
- persistência de sessão;
- listagem de criptomoedas;
- busca de criptomoedas por nome ou sigla;
- listagem de portfólios do usuário;
- criação de portfólios;
- tela detalhada de portfólio;
- visualização de ativos do portfólio;
- visualização de transações;
- criação de transações de compra e venda;
- tema escuro inspirado na aplicação web.

## Funcionalidades implementadas

### Autenticação

- Login de usuário.
- Cadastro de usuário.
- Logout.
- Verificação automática de sessão ao abrir o app.
- Armazenamento local do cookie de sessão.

### Mercado

- Listagem de criptomoedas obtidas da API.
- Exibição de imagem, nome, sigla, preço atual e variação nas últimas 24h.
- Campo de pesquisa por nome ou sigla.
- Atualização da lista com gesto de puxar para atualizar.

### Portfólios

- Listagem dos portfólios do usuário autenticado.
- Criação de novos portfólios.
- Exibição de valor atual, lucro/prejuízo e quantidade de transações.
- Abertura de tela detalhada ao selecionar um portfólio.

### Detalhes do portfólio

- Aba de visão geral.
- Aba de transações.
- Exibição do valor total do portfólio.
- Exibição de lucro/prejuízo total e percentual.
- Exibição de custo base.
- Listagem dos ativos do portfólio em formato semelhante a tabela:
  - ativo;
  - preço atual;
  - holdings.
- Listagem de transações com indicador de compra ou venda.

### Transações

- Seleção de ativo com busca.
- Listagem de moedas com imagem, nome e sigla.
- Criação de transações de compra.
- Criação de transações de venda.
- Preenchimento de quantidade, preço unitário e data.
- Validações básicas no app antes do envio.
- Validações de negócio no backend.

## Funcionalidades planejadas

As próximas evoluções previstas são:

- edição de portfólios;
- exclusão de portfólios;
- edição de transações;
- exclusão de transações;
- atualização automática da tela de detalhes após criar transação sem voltar para a lista;
- tela de detalhes de cada ativo;
- gráficos de evolução do portfólio;
- filtros por tipo de transação;
- filtros por período;
- ordenação de criptomoedas por preço, nome ou variação;
- melhoria na experiência de carregamento e estados vazios;
- tratamento mais completo de erros de conexão;
- migração futura da autenticação por cookie para token próprio;
- testes automatizados para services e telas principais.

## Arquitetura geral

O aplicativo segue uma organização simples em camadas:

```text
lib/
  models/
  screens/
  services/
  main.dart
```

### Models

Representam os dados usados pelo aplicativo e fazem a conversão do JSON recebido da API para objetos Dart.

Principais models:

- `User`
- `Cryptocurrency`
- `Portfolio`
- `PortfolioSummary`
- `PortfolioAsset`
- `Transaction`

### Services

Centralizam a comunicação com a API.

Principais services:

- `ApiService`: camada base de requisições HTTP, headers, cookies e tratamento de erros.
- `AuthService`: login, cadastro, logout e usuário atual.
- `CryptocurrencyService`: listagem de criptomoedas.
- `PortfolioService`: listagem/criação de portfólios e criação de transações.

### Screens

Contêm as telas do aplicativo.

Principais telas:

- `AuthCheckScreen`
- `LoginScreen`
- `RegisterScreen`
- `HomeScreen`
- `MarketScreen`
- `PortfolioScreen`
- `PortfolioDetailScreen`
- `AddTransactionScreen`

## Integração com API

O app consome a API publicada em:

```text
https://athos-crypto-wallet-manager.vercel.app
```

Fluxo geral:

```text
Flutter Mobile -> API Flask -> Turso/libSQL
```

O aplicativo não acessa o banco de dados diretamente. Toda comunicação passa pela API Flask, que é responsável por:

- autenticar usuários;
- validar permissões;
- aplicar regras de negócio;
- consultar e gravar dados no Turso;
- retornar respostas em JSON.

## Banco de dados

O banco de dados utilizado pelo backend é o **Turso/libSQL**.

No contexto do aplicativo mobile, o Turso é acessado apenas pela API. Isso evita expor credenciais no app e mantém as regras de segurança centralizadas no backend.

Principais entidades persistidas:

- usuários;
- criptomoedas;
- portfólios;
- transações.

## Tecnologias utilizadas

- Flutter
- Dart
- Material 3
- HTTP
- Shared Preferences
- Flask API
- Turso/libSQL
- CoinGecko API

## Como executar

Instale as dependências:

```bash
flutter pub get
```

Verifique os dispositivos disponíveis:

```bash
flutter devices
```

Execute o aplicativo:

```bash
flutter run
```

Para executar em um dispositivo específico:

```bash
flutter run -d ID_DO_DISPOSITIVO
```

## Observações

O projeto utiliza uma API online. Portanto, para testar as funcionalidades principais, o dispositivo precisa ter acesso à internet.

Durante o desenvolvimento, o app foi testado em dispositivo Android físico conectado via depuração wireless.

## Verificação do código

Para analisar o projeto:

```bash
flutter analyze
```

## Autores

Desenvolvido por Gabriel, Lucas, Mateus e Robert como trabalho da disciplina **Desenvolvimento de Aplicativos Móveis**.
