# Crypto Wallet Manager Mobile

Aplicativo mobile desenvolvido em **Flutter** para acompanhar o mercado de criptomoedas e gerenciar portfólios pessoais.

Este projeto foi desenvolvido como trabalho da disciplina **Desenvolvimento de Aplicativos Móveis**, no curso do IFMG.

O app consome a API do projeto web **Crypto Portfolio Manager**, reutilizando o backend em Flask, as regras de negócio e o banco de dados em nuvem Turso.

## Objetivo

O objetivo do aplicativo é permitir que o usuário acompanhe preços de criptomoedas, organize seus portfólios e registre operações de compra e venda diretamente pelo celular.

A aplicação mobile funciona como interface de uso, enquanto a API centraliza autenticação, validações, cálculos e persistência dos dados.

## Funcionalidades

### Autenticação

- Login de usuário.
- Cadastro de usuário.
- Logout.
- Verificação automática de sessão ao abrir o app.
- Persistência local do cookie de sessão.
- Campos de senha com opção de mostrar/ocultar.

### Mercado

- Listagem de criptomoedas obtidas da API.
- Exibição de imagem, nome, sigla, preço atual e variação nas últimas 24h.
- Busca por nome ou sigla.
- Atualização com gesto de puxar para atualizar.
- Modal de detalhes da criptomoeda com preço, variação, market cap e última atualização.

### Portfólios

- Listagem dos portfólios do usuário autenticado.
- Criação de portfólios com seleção de ícone.
- Renomeação de portfólios.
- Exclusão de portfólios.
- Exibição de valor atual, lucro/prejuízo e quantidade de transações.
- Estado vazio com chamada para criar o primeiro portfólio.
- Feedback visual com mensagens flutuantes.

### Detalhes do portfólio

- Aba de visão geral.
- Aba de transações.
- Atualização com gesto de puxar para atualizar.
- Exibição do valor total do portfólio.
- Exibição de lucro/prejuízo total e percentual.
- Exibição de custo base.
- Exibição dos ativos em formato semelhante a tabela:
  - ativo;
  - preço atual;
  - holdings.
- Exibição das transações com imagem, sigla e indicador de compra ou venda.

### Transações

- Seleção de ativo antes de preencher os dados da transação.
- Busca de criptomoedas por nome ou sigla.
- Criação de transações de compra e venda.
- Edição de transações.
- Exclusão de transações.
- Preenchimento automático do preço por moeda com o preço atual de mercado.
- Cálculo do total estimado da operação em tempo real.
- Seleção de data.
- Feedback visual após adicionar, editar ou remover transações.

## Arquitetura

O projeto usa uma organização simples em camadas:

```text
lib/
  models/       # Objetos de domínio e conversão de JSON
  screens/      # Telas e fluxos visuais do app
  services/     # Comunicação com a API
  utils/        # Helpers visuais e utilitários
  main.dart
```

### Models

Principais modelos:

- `User`
- `Cryptocurrency`
- `Portfolio`
- `PortfolioSummary`
- `PortfolioAsset`
- `Transaction`

### Services

Principais services:

- `ApiService`: requisições HTTP, headers, cookie de sessão e tratamento de erros.
- `AuthService`: login, cadastro, logout e usuário atual.
- `CryptocurrencyService`: listagem de criptomoedas.
- `PortfolioService`: CRUD de portfólios e transações.

### Screens

Principais telas:

- `AuthCheckScreen`
- `LoginScreen`
- `RegisterScreen`
- `HomeScreen`
- `MarketScreen`
- `PortfolioScreen`
- `PortfolioDetailScreen`
- `AddTransactionScreen`

## Integração com a API

O app consome a API publicada em:

```text
https://athos-crypto-wallet-manager.vercel.app
```

Fluxo geral:

```text
Flutter Mobile -> API Flask -> Turso/libSQL
```

O aplicativo não acessa o banco de dados diretamente. Toda comunicação passa pela API Flask, responsável por:

- autenticar usuários;
- validar permissões;
- aplicar regras de negócio;
- consultar e gravar dados no Turso;
- retornar respostas em JSON.

## Banco de dados

O banco de dados utilizado pelo backend é o **Turso/libSQL**.

No app mobile, o Turso é acessado apenas indiretamente pela API. Isso evita expor credenciais no aplicativo e mantém as regras de segurança centralizadas no backend.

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

## Gerar APK

Para gerar um APK release:

```bash
flutter build apk --release
```

O arquivo será gerado em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Para instalar em um dispositivo Android conectado:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## Verificação do código

Para analisar o projeto:

```bash
flutter analyze
```

## Observações

O app usa uma API online. Portanto, o dispositivo precisa ter acesso à internet para login, cadastro, listagem de criptomoedas e operações de portfólio.

No Android, a permissão de internet está configurada no manifest principal:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## Autores

Desenvolvido por Gabriel, Lucas, Mateus e Robert como trabalho da disciplina **Desenvolvimento de Aplicativos Móveis**.

## Licença

Este projeto está licenciado sob a **GNU General Public License v3.0**.

Consulte o arquivo [LICENSE](LICENSE) para mais informações.
