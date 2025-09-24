Flashcards Inteligentes 🧠
Um aplicativo de flashcards feito com Flutter para otimizar seus estudos através de um sistema de revisão inteligente. O app prioriza os cartões que o usuário tem mais dificuldade, garantindo um aprendizado mais eficiente e focado nos pontos fracos.

(Sugestão: Adicione aqui um screenshot ou GIF do aplicativo em funcionamento!)

Sobre o Projeto
Este aplicativo foi desenvolvido para ser uma ferramenta de estudo simples e poderosa. Diferente de um baralho de cartões físico, o "Flashcards Inteligentes" aprende com o seu desempenho. Ao marcar se você acertou ou errou uma pergunta, o app ajusta a dificuldade do cartão, fazendo com que os mais difíceis apareçam com mais frequência.

Todo o progresso é salvo localmente no dispositivo, permitindo que você estude a qualquer hora, em qualquer lugar, mesmo sem conexão com a internet.

Funcionalidades Implementadas ✨
Gerenciamento Completo (CRUD): Crie, edite e apague flashcards e categorias de forma intuitiva.

Dois Tipos de Pergunta: Suporte completo para cartões no estilo clássico (pergunta/resposta) e de múltipla escolha.

Suporte a Imagens: Adicione imagens às suas perguntas para um aprendizado mais visual, ideal para matérias como biologia, artes e geografia.

Revisão Inteligente: Um algoritmo simples prioriza os cartões que você mais erra, garantindo que você foque onde realmente precisa.

Estudo Focado: Inicie sessões de estudo com todos os seus cartões ou filtre por uma categoria específica para se preparar para provas.

Feedback Instantâneo: Veja imediatamente se você acertou ou errou cada pergunta com uma animação clara e direta.

Armazenamento Local: Todos os seus dados são salvos diretamente no dispositivo usando o banco de dados Hive, garantindo rapidez e funcionamento offline.

Tecnologias Utilizadas 🛠️
Framework: Flutter

Linguagem: Dart

Gerenciamento de Estado: Provider

Banco de Dados Local: Hive

Demais pacotes notáveis:

image_picker para seleção de imagens.

fl_chart para a tela de estatísticas.

path_provider e path para gerenciamento de arquivos de imagem.

Como Executar o Projeto
Clone o repositório:
git clone [URL_DO_SEU_REPOSITORIO]

Instale as dependências:
flutter pub get

Execute o gerador de código do Hive (necessário para o banco de dados):
flutter pub run build_runner build --delete-conflicting-outputs
