# Flashcards Inteligentes

Um aplicativo móvel desenvolvido em **Flutter** focado em otimizar o processo de estudo e memorização através da criação, gerenciamento e revisão de flashcards. O projeto utiliza armazenamento local de alta performance e princípios de design moderno (Material Design 3).

---

## Sobre o Projeto

O "Flashcards Inteligentes" foi projetado para resolver o problema da ineficiência nos métodos tradicionais de revisão. O aplicativo permite que o estudante crie seus próprios baralhos, organize-os por categorias e acompanhe seu desempenho através de estatísticas visuais.

Nesta versão, o foco foi a implementação de uma arquitetura robusta utilizando **banco de dados local (NoSQL)** para garantir que o aplicativo funcione 100% offline, com autenticação e persistência de dados simuladas localmente.

## Funcionalidades Principais

### Autenticação e Perfil (Local)
- **Login e Cadastro:** Sistema de autenticação local seguro utilizando hash simples.
- **Persistência de Sessão:** O usuário permanece logado mesmo ao fechar o app.
- **Perfil de Usuário:** Exibição de dados e opção de logout.

### Gerenciamento de Estudos
- **Criação de Flashcards:** Interface intuitiva para criar perguntas e respostas.
- **Categorização:** Organização de cards por matérias ou tópicos (com ícones e cores personalizáveis).
- **Modo de Estudo:** Interface de "vira-vira" (flip card) para autoteste.

### Análise de Desempenho
- **Dashboard:** Visão geral da quantidade de cards e categorias.
- **Gráficos Detalhados:**
  - Desempenho Geral (Acertos vs. Erros).
  - Dificuldade Média por Categoria.
  - Distribuição de Cards (Gráfico de Pizza).


### UI/UX
- **Tema Dinâmico:** Suporte completo a **Modo Claro** e **Modo Escuro**.
- **Responsividade:** Layout adaptável para diferentes tamanhos de tela.

---

## Tecnologias Utilizadas

O projeto foi construído utilizando o ecossistema Flutter com as seguintes bibliotecas principais:

* **Framework:** [Flutter](https://flutter.dev/) (Dart)
* **Gerenciamento de Estado:** [Provider](https://pub.dev/packages/provider) - Para injeção de dependência e reatividade.
* **Banco de Dados Local:** [Hive](https://pub.dev/packages/hive) - Banco NoSQL leve e rápido para armazenar usuários, sessões, categorias e flashcards.
* **Manipulação de PDF:** [syncfusion_flutter_pdf](https://pub.dev/packages/syncfusion_flutter_pdf) - Para leitura e extração de texto.
* **Gráficos:** [fl_chart](https://pub.dev/packages/fl_chart) - Para visualização de dados estatísticos.
* **Seleção de Arquivos:** [file_picker](https://pub.dev/packages/file_picker).
* **Ícones:** [font_awesome_flutter](https://pub.dev/packages/font_awesome_flutter).

---

## Estrutura de Pastas
O código foi organizado seguindo boas práticas de separação de responsabilidades:

```
lib/
├── models/         # Modelos de dados (Flashcard, Category) e Adaptadores Hive
├── providers/      # Lógica de estado (DeckProvider, ThemeProvider, LocalAuthProvider)
├── screens/        # Telas do aplicativo (Login, Home, Study, Stats, etc.)
├── services/       # Serviços externos 
├── utils/          # Constantes e cores globais
├── widgets/        # Componentes de UI reutilizáveis (EmptyState, Cards customizados)
└── main.dart       # Ponto de entrada e configuração inicial
```


---

## Como executar

```bash
flutter pub get
dart run build_runner build   # gera os adaptadores do Hive
flutter run
```

## Autor

Guilherme Cristian · [LinkedIn](https://www.linkedin.com/in/guilherme-cristian01/) · [GitHub](https://github.com/GuilhermeCristia)
