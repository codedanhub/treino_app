# Meus Treinos

Aplicativo Flutter para montar a rotina de treinos da academia, registrar os treinos feitos e acompanhar a própria constância. Trabalho da disciplina de Programação Mobile.

<p align="center">
  <img src="docs/imagens/01-tela-inicial.png" width="230" alt="Tela inicial">
  <img src="docs/imagens/05-progresso-calendario.png" width="230" alt="Tela de progresso">
  <img src="docs/imagens/06-progresso-barras-rosca.png" width="230" alt="Gráfico de grupos musculares">
</p>

## Sumário

- [Problema, público-alvo e objetivo](#problema-público-alvo-e-objetivo)
- [Integrantes](#integrantes)
- [Funcionalidades](#funcionalidades)
- [Tecnologias e pacotes](#tecnologias-e-pacotes)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Como executar](#como-executar)
- [Persistência dos dados (alternativa A)](#persistência-dos-dados-alternativa-a)
- [Credenciais](#credenciais)
- [Prints das telas](#prints-das-telas)
- [Fluxo de telas](#fluxo-de-telas)
- [Recurso adicional: tela de progresso com gráficos](#recurso-adicional-tela-de-progresso-com-gráficos)
- [Testes](#testes)
- [Limitações conhecidas](#limitações-conhecidas)
- [Vídeo de apresentação](#vídeo-de-apresentação)

## Problema, público-alvo e objetivo

**Problema.** Quem treina na academia costuma guardar a ficha de treino num papel, numa foto ou numa nota do celular. Fica difícil lembrar o que fazer em cada dia da semana, atualizar séries e cargas e, principalmente, saber se está treinando com regularidade.

**Público-alvo.** Pessoas que fazem musculação (iniciantes ou intermediárias) e querem organizar a própria rotina sem depender de internet, cadastro ou app pago.

**Objetivo.** Oferecer um app simples, que funciona offline, onde a pessoa:

- monta os treinos da semana (nome, dia, grupo muscular e exercícios);
- vê logo ao abrir qual é o treino de hoje;
- marca os treinos que fez;
- acompanha a constância com gráficos.

## Integrantes

Trabalho **individual**.

| Nome   | GitHub                                         |
| ------ | ---------------------------------------------- |
| Daniel | [@codedanhub](https://github.com/codedanhub)   |

## Funcionalidades

**Cadastro de treinos (CRUD completo)**

- **Criar** treino com nome, dia da semana, grupo muscular, observação e lista de exercícios. Cada exercício tem nome, séries, repetições, carga (kg) e descanso (s).
- **Listar** os treinos na tela inicial, ordenados por dia da semana e com o treino de hoje destacado.
- **Ver detalhes** de um treino, com os exercícios numerados.
- **Editar** um treino e seus exercícios.
- **Excluir** um treino, com diálogo de confirmação. O histórico daquele treino também é apagado.

**Validação do formulário**

- Nome do treino e do exercício obrigatórios, com pelo menos 3 caracteres.
- Dia da semana e grupo muscular obrigatórios.
- Pelo menos 1 exercício por treino.
- Séries de 1 a 10 e repetições de 1 a 100 (números inteiros).
- Carga (aceita vírgula, ex.: 22,5) e descanso (até 600 s) opcionais e sem valores negativos.
- Os erros só aparecem depois da primeira tentativa de salvar. A partir daí, cada campo é revalidado enquanto o usuário digita.

**Busca e filtro**

- Busca por nome ou grupo muscular, sem diferenciar maiúsculas de minúsculas e ignorando acentos ("triceps" encontra "Tríceps").
- Filtro por dia da semana com chips, combinável com a busca.
- Mensagem e botão "Limpar filtros" quando nada é encontrado.

**Tela inicial**

- Saudação conforme a hora e a data por extenso em português.
- Cartão "Treino de hoje" (ou "Dia de descanso" se não houver treino marcado).
- Resumo da semana: treinos feitos e semanas seguidas treinando.

**Registro de treinos**

- O botão "Registrar treino de hoje" (na tela de detalhes) guarda uma sessão com a data e a hora.
- As sessões alimentam a tela de progresso.

**Estados e mensagens**

- Indicador de carregamento enquanto os dados são lidos.
- Telas vazias com explicação (nenhum treino, nenhum resultado, nenhum registro).
- Mensagem de erro com botão "Tentar novamente".
- Avisos (SnackBar) de sucesso ao criar, salvar, registrar e excluir.
- Botões desabilitados enquanto salvam, para evitar cadastro duplicado.

**Visual**

- Tema escuro com destaque em verde-limão e laranja.
- Cada grupo muscular tem uma cor e um ícone, usados em todo o app.

## Tecnologias e pacotes

| Item | Versão |
| ---- | ------ |
| Flutter | 3.50.2 (canal stable) |
| Dart | 3.14 |
| Plataforma testada | Android (emulador) |

Pacotes (versões resolvidas no `pubspec.lock`):

| Pacote | Versão | Para que serve no app |
| ------ | ------ | --------------------- |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | 2.5.6 | Guardar treinos e sessões no aparelho |
| [fl_chart](https://pub.dev/packages/fl_chart) | 1.3.2 | Gráfico de barras e gráfico de rosca da tela de progresso |
| [intl](https://pub.dev/packages/intl) | 0.20.3 | Formatar as datas no eixo do gráfico de barras |
| [material_ui](https://pub.dev/packages/material_ui) | 1.12.0 | Biblioteca de widgets Material usada nas telas |

## Estrutura do projeto

```
lib/
├── main.dart                         # Ponto de entrada: MaterialApp com o tema
├── tema.dart                         # Cores e tema escuro do app
├── models/                           # Classes de dados (com toMap/fromMap)
│   ├── exercicio.dart
│   ├── sessao_treino.dart            # Um treino registrado (treinoId + data)
│   └── treino.dart
├── screens/                          # Telas
│   ├── lista_treinos_screen.dart     # Tela inicial: treino de hoje, busca e lista
│   ├── detalhes_treino_screen.dart   # Exercícios, editar, excluir, registrar
│   ├── formulario_treino_screen.dart # Criar/editar treino (com validação)
│   └── progresso_screen.dart         # Recurso adicional: gráficos
├── services/                         # Regras e dados, sem nada de tela
│   ├── treino_storage_service.dart   # Leitura e gravação com shared_preferences
│   ├── filtro_treinos.dart           # Busca, filtro e ordenação
│   ├── estatisticas.dart             # Cálculos dos gráficos (funções puras)
│   ├── grupos_musculares.dart        # Texto livre -> categoria (Peito, Costas...)
│   ├── datas.dart                    # Datas em português
│   └── textos.dart                   # Singular/plural ("1 treino", "3 treinos")
└── widgets/                          # Widgets personalizados reutilizáveis
    ├── treino_card.dart
    ├── cartao_treino_hoje.dart
    ├── cartao_estatistica.dart
    ├── exercicio_tile.dart
    ├── campo_numerico.dart
    ├── estado_vazio.dart
    ├── estilo_grupo.dart             # Cor e ícone de cada grupo muscular
    └── progresso/
        ├── calendario_constancia.dart
        ├── grafico_semanas.dart
        └── grafico_grupos.dart

test/                                 # Testes de unidade e de widget
docs/                                 # Prints e diagrama de fluxo usados neste README
```

## Como executar

**Pré-requisitos:**

- [Flutter](https://docs.flutter.dev/get-started/install) 3.50.2 ou mais novo.
- Android Studio com um emulador Android criado (ou um celular Android com depuração USB ativada).

**Passos:**

```bash
# 1. Baixar o projeto
git clone https://github.com/codedanhub/treino_app.git
cd treino_app

# 2. Instalar as dependências
flutter pub get

# 3. Abrir o emulador Android pelo Android Studio (Device Manager)
#    e conferir se ele aparece na lista:
flutter devices

# 4. Rodar o app
flutter run
```

Para rodar os testes automatizados:

```bash
flutter test
```

## Persistência dos dados (alternativa A)

O projeto usa a **alternativa A: persistência local**, com o pacote `shared_preferences`.

**Como funciona:**

1. O `shared_preferences` guarda pares **chave → valor** de forma permanente no aparelho. No Android, ele usa o arquivo de preferências do próprio app.
2. Ele só aceita tipos simples (texto, número, booleano), então as listas de objetos são convertidas em **texto JSON**:
   - cada classe de modelo tem `toMap()`, que transforma o objeto num `Map`;
   - `jsonEncode` transforma a lista de `Map` num texto;
   - na leitura, `jsonDecode` e `fromMap()` fazem o caminho de volta.
3. Os dados ficam em duas chaves:
   - `treinos`: a lista de treinos com seus exercícios;
   - `sessoes`: o histórico de treinos registrados.
4. Toda leitura e gravação passa pela classe `TreinoStorageService`, então as telas não sabem como os dados são guardados.

**Os dados continuam salvos depois de fechar o app.** Isso foi testado no emulador: um treino criado continuou na lista depois de fechar o app à força e abrir de novo, e um treino excluído continuou excluído.

**Dados estragados.** Se o texto salvo não for um JSON válido, o app mostra uma mensagem de erro com "Tentar novamente" e não apaga nada. Se só um item estiver estragado, ele é ignorado e os outros carregam normalmente.

## Credenciais

**Não há.** O app não tem login, cadastro de usuário nem servidor: tudo fica no próprio aparelho.

## Prints das telas

> **Sobre os dados dos prints:** o histórico de treinos que aparece no emulador (o calendário, as barras e a rosca) usa **sessões de exemplo criadas para a demonstração**, espalhadas pelas últimas semanas. Assim os gráficos aparecem preenchidos. Num app recém-instalado, a lista e o histórico começam vazios.

| Tela inicial | Formulário com erros de validação | Detalhes do treino |
| :---: | :---: | :---: |
| <img src="docs/imagens/01-tela-inicial.png" width="240" alt="Tela inicial"> | <img src="docs/imagens/02-formulario-erros.png" width="240" alt="Formulário com erros"> | <img src="docs/imagens/03-detalhes.png" width="240" alt="Detalhes do treino"> |
| Treino de hoje, resumo da semana e lista | Mensagens ao tentar salvar vazio | Cabeçalho com a cor do grupo e exercícios |

| Busca e filtro | Progresso: números e calendário | Progresso: barras e rosca |
| :---: | :---: | :---: |
| <img src="docs/imagens/04-busca-filtro.png" width="240" alt="Busca"> | <img src="docs/imagens/05-progresso-calendario.png" width="240" alt="Progresso: calendário"> | <img src="docs/imagens/06-progresso-barras-rosca.png" width="240" alt="Progresso: barras e rosca"> |
| Busca "costas" sem ligar para acentos | Total, sequência, melhor semana e calendário | Semana tocada e fatia "Peito" destacada |

## Fluxo de telas

As caixas são as telas, com os widgets personalizados usados em cada uma. As setas pretas abrem uma tela (`Navigator.push`). As laranja voltam devolvendo um resultado (`Navigator.pop`), e a tela anterior reage a ele: mostra um aviso e recarrega a lista.

![Fluxo de telas do app](docs/fluxo-telas.png)

Resumo dos caminhos:

- **Lista → Detalhes**: tocar num treino (o treino vai pelo construtor). Ao voltar, se o treino foi excluído, a lista mostra o aviso e recarrega.
- **Detalhes → Formulário (editar)**: o formulário abre preenchido e devolve o treino atualizado.
- **Lista → Formulário (novo)**: botão "Novo treino". Ao voltar com o treino criado, a lista mostra "Treino criado".
- **Lista → Progresso**: ícone "Meu progresso" na barra do topo ou os cartões do resumo da semana.

## Recurso adicional: tela de progresso com gráficos

**Finalidade.** Mostrar se a pessoa está treinando com regularidade, que é o que mais ajuda a manter o hábito. A tela transforma os treinos registrados em números e gráficos fáceis de ler.

**Como funciona.** Cada toque em "Registrar treino de hoje" salva uma sessão (id do treino + data). A tela de progresso lê todas as sessões e mostra, de cima para baixo:

1. **Três números**: total de treinos, sequência atual de semanas com pelo menos um treino e a melhor semana.
2. **Calendário de constância** (mapa de calor), feito só com widgets do Flutter:
   - mostra as últimas 12 semanas, um quadradinho por dia; quanto mais treinos no dia, mais forte o verde;
   - tocar num dia mostra a data e quantos treinos teve.
3. **Gráfico de barras** (`BarChart` do fl_chart), com os treinos de cada uma das últimas 8 semanas:
   - as barras crescem com animação ao abrir a tela;
   - tocar numa barra mostra um balão e lista, logo abaixo, os treinos daquela semana.
4. **Gráfico de rosca** (`PieChart` do fl_chart), com os grupos musculares mais treinados:
   - o texto livre do grupo ("Peito e tríceps") é encaixado numa categoria (Peito, Costas, Pernas...);
   - tocar numa fatia, ou na legenda, destaca a fatia e mostra o nome, a quantidade e a porcentagem.

Os cálculos ficam em `lib/services/estatisticas.dart`, como **funções puras**: recebem a lista de sessões e devolvem os números, usando `map`, `where`, `fold` e `sort`. Por isso dá para testá-las sem abrir nenhuma tela (`test/estatisticas_test.dart` e `test/estatisticas_progresso_test.dart`).

**Referências:**

- fl_chart no pub.dev: https://pub.dev/packages/fl_chart
- Documentação do fl_chart (repositório, com exemplos de cada gráfico): https://github.com/imaNNeo/fl_chart
- Guia do BarChart: https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/bar_chart.md
- Guia do PieChart: https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/pie_chart.md

## Testes

São 42 testes automatizados (`flutter test`), separados por assunto:

- **Armazenamento:** salvar, ler, editar e excluir com `shared_preferences` simulado.
- **Dados corrompidos:** JSON inválido ou item estragado no meio da lista.
- **Validação, busca e filtro:** as regras do formulário e a busca sem acento.
- **Estatísticas:** sequência de semanas, calendário, grupos musculares e datas.
- **Telas (widget tests):**
  - criar um treino pelo formulário;
  - erros ao salvar vazio;
  - busca e filtro;
  - exclusão com confirmação;
  - tela de progresso: tocar na barra e na legenda da rosca.

## Limitações conhecidas

- **Os dados ficam só no aparelho.** Não há conta, backup nem sincronização: se o app for desinstalado ou os dados do app forem limpos, tudo é perdido. Também não dá para usar o mesmo histórico em dois celulares.
- **O `shared_preferences` não é feito para muitos dados.** Toda a lista é lida e regravada a cada alteração. Para alguns anos de histórico ainda funciona bem, mas um banco de dados local (como SQLite) seria mais adequado se o volume crescesse muito.
- **Registro só no dia de hoje.** Não dá para registrar um treino de um dia passado nem apagar um registro feito por engano.
- **Grupos por palavra-chave.** A categoria do grupo muscular é descoberta pelo texto digitado. Grupos escritos de um jeito diferente do esperado caem em "Outros".
- **Carga fixa por exercício.** O app não guarda a evolução da carga ao longo do tempo, só o valor atual.
- **Testado apenas no Android** (emulador). O código é Flutter e deve rodar no iOS, mas isso não foi verificado.
- **Só em português**, com o tema escuro fixo.

## Vídeo de apresentação

**PENDENTE**: o link do vídeo será adicionado aqui.
