# Lista de Tarefas
## Primeira Parte

- [x] Definir um novo tipo para representar a pilha da máquina. O tipo deve ser nomeado como Stack.
- [x] Definir um novo tipo para representar o estado da máquina. O tipo deve ser nomeado como State.
- [x] Implementar a função createEmptyStack, que retorna uma pilha vazia da máquina.
- [x] Implementar a função createEmptyState, que retorna um estado vazio da máquina.
- [x] Implementar a função stack2Str, que converte uma pilha dada como entrada em uma string.
- [x] Implementar a função state2Str, que converte um estado da máquina dado como entrada em uma string.
- [x] Implementar a função add, que soma os dois valores inteiros do topo da pilha e empurra o resultado para o topo da pilha.
- [x] Implementar a função mult, que multiplica os dois valores inteiros do topo da pilha e empurra o resultado para o topo da pilha.
- [x] Implementar a função sub, que subtrai o elemento mais alto da pilha pelo segundo elemento mais alto da pilha e empurra o resultado para o topo da pilha.
- [x] Implementar a função eq, que compara a igualdade dos dois valores do topo da pilha, tanto inteiros quanto booleanos, e empurra um booleano com o resultado da comparação para o topo da pilha.
- [x] Implementar a função le, que determina se o elemento mais alto da pilha é menor ou igual ao segundo elemento mais alto e empurra um booleano com o resultado da comparação para o topo da pilha.
- [x] Implementar a função and, que desempilha os 2 elementos mais altos da pilha e empurra o resultado da operação AND. Isso só funciona para booleanos.
- [x] Implementar a função neg, que desempilha o elemento mais alto da pilha e empurra a negação desse elemento. Isso só funciona para booleanos.
- [x] Implementar a função push-n, que empurra um valor constante n para a pilha; true e false empurram as constantes tt e ff, respectivamente, para a pilha.
- [x] Implementar a função fetch-x, que empurra o valor associado a x para a pilha, sendo x uma variável no Armazenamento, também conhecido como State.
- [x] Implementar a função store-x, que desempilha o elemento mais alto da pilha e atualiza o armazenamento de forma que o valor desempilhado seja associado a x.
- [x] Implementar a função branch(c1,c2), que direciona o fluxo do código dependendo do valor mais alto da pilha. Se o topo da pilha for o valor tt (isto é, alguma expressão booleana foi avaliada como verdadeira), então a pilha é desempilhada e c1 é executada em seguida. Caso contrário, se o elemento mais alto da pilha for ff, então ele será desempilhado e c2 será executada em seguida. Se o topo da pilha não for um valor verdadeiro, a máquina será interrompida, pois não há próxima configuração (já que o significado de branch(···,···) não é definido nesse caso).
- [x] Implementar a função loop(c1,c2), que pode ser interpretada como um loop while. A semântica desta instrução é definida pela reescrita para uma combinação de outras construções, incluindo a instrução branch e a própria. Por exemplo, loop(c1, c2) pode ser transformada em c1 ++ [branch([c2, loop(c1, c2)], [noop])].
- [x] Implementar a função noop, que retorna a Pilha e o Armazenamento.
- [x] Escrever um interpretador para programas na mesma máquina, que, dado uma lista de instruções (tipo definido como Code, isto é, type Code = [Inst]), uma pilha (tipo definido como Stack) inicialmente vazia, e um armazenamento (tipo definido como State), executa a lista de instruções retornando como saída uma lista de códigos vazia, uma pilha e os valores de saída no armazenamento.


## Segunda Parte

- [x] Definir três tipos de dados em Haskell para representar expressões e declarações desta linguagem imperativa:
  - [x] Aexp para expressões aritméticas.
  - [x] Bexp para expressões booleanas.
  - [x] Stm para declarações.
- [x] Definir um compilador de um programa nesta pequena linguagem imperativa em uma lista de instruções da máquina.
  - [x] Função principal do compilador: `compile`.
  - [x] Função que compila expressões aritméticas: `compA`.
  - [x] Função que compila expressões booleanas: `compB`.
- [x] Definir uma função auxiliar chamada `lexer` que divide a string em uma lista de palavras. Exemplo: `lexer "23 + 4 * 421"` = `["23", "+", "4", "*", "421"]`.
- [ ] Definir um analisador sintático chamada `parser` que transforma um programa imperativo representado como uma string em sua representação correspondente nos dados Stm (uma lista de declarações Stm). Restrições sintáticas do programa:
  - [ ] Todas as declarações terminam com ponto e vírgula (;).
  - [ ] A string deve conter espaços entre cada elemento, mas não inclui novas linhas nem tabs.
  - [ ] Variáveis começam com uma letra minúscula e não podem conter palavras reservadas como substrings.
  - [ ] Precedência de operadores em expressões aritméticas é a usual, com associação à esquerda.
  - [ ] Parênteses podem ser usados para dar prioridade a uma operação.
  - [ ] Em expressões booleanas, a ordem de precedência para as operações segue uma ordem específica.
