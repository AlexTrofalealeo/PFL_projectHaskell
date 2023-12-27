main = putStrLn "Hello, World"
-- PFL 2023/24 - Haskell practical assignment quickstart

-- Part 1

-- Do not modify our definition of Inst and Code
data Inst =
  Push Integer | Add | Mult | Sub | Tru | Fals | Equ | Le | And | Neg | Fetch String | Store String | Noop |
  Branch Code Code | Loop Code Code
  deriving Show
type Code = [Inst]

data StackType = Int Integer | TT | FF deriving (Show)
type Stack = [StackType]

type State = [(String,StackType)]

stackValue :: StackType -> String
stackValue TT = "True"
stackValue FF = "False"
stackValue (Int x) = show x

createEmptyStack :: Stack
createEmptyStack = [] -- TODO, Uncomment the function signature after defining Stack

stack2Str :: Stack -> String
stack2Str [] = ""
stack2Str [x] = stackValue x
stack2Str (x:xs) =  stackValue x ++ "," ++ stack2Str xs -- TODO, Uncomment all the other function type declarations as you implement them

createEmptyState :: State
createEmptyState = [] -- TODO, Uncomment the function signature after defining State

state2Str :: State -> String
state2Str [] = ""
state2Str [(x1,x2)] = x1 ++ "=" ++ stackValue x2
state2Str ((x1,x2):xs) = x1 ++ "=" ++ stackValue x2 ++ "," ++ state2Str xs

push :: StackType -> Stack -> Stack
push x xs = x:xs

add :: Stack -> Stack
add ((Int x1):(Int x2):xs) = Int (x1 + x2):xs
add (_:xs) = error "Run-time error"

sub :: Stack -> Stack
sub ((Int x1):(Int x2):xs) = Int (x1 - x2):xs
sub (_:xs) = error "Run-time error"

mult :: Stack -> Stack
mult ((Int x1):(Int x2):xs) = Int (x1 * x2):xs
mult (_:xs) = error "Run-time error"

eq :: Stack -> Stack
eq (TT:TT:xs) = TT:xs
eq (TT:FF:xs) = FF:xs
eq (FF:TT:xs) = FF:xs
eq (FF:FF:xs) = TT:xs
eq ((Int x1):(Int x2):xs)
  |x1 == x2 = TT:xs
  |otherwise = FF:xs
eq (_:xs) = error "Run-time error"

le :: Stack -> Stack
le ((Int x1):(Int x2):xs)
  |x1 <= x2 = TT:xs
  |otherwise = FF:xs
le (_:xs) = error "Run-time error"

store :: String -> Stack -> State -> State
store x [] state = error "Run-time error"
store x (x_stack:xs_stack) [] = [(x,x_stack)]
store x (x_stack:xs_stack) ((x1,x2):state)
  | x<x1 = (x,x_stack):((x1,x2):state)
  | x==x1 = (x,x_stack):state
  | otherwise = (x1,x2):store x (x_stack:xs_stack) state

fetch :: String -> Stack -> State -> Stack
fetch x stack [] = error "Run-time error"
fetch x stack ((x1,x2):xs)
  | x==x1 = x2:stack
  | otherwise = fetch x stack xs

myand :: Stack -> Stack
myand (TT:TT:xs) = TT:xs
myand (TT:FF:xs) = FF:xs
myand (FF:TT:xs) = FF:xs
myand (FF:FF:xs) = TT:xs
myand (_:xs) = error "Run-time error"

neg :: Stack -> Stack
neg (TT:xs) = FF:xs
neg (FF:xs) = TT:xs
neg (_:xs) = error "Run-time error"

run :: (Code, Stack, State) -> (Code, Stack, State)
run ([], stack, state) = ([], stack, state)
run ((Push x):xs, stack, state) = run (xs, push (Int x) stack, state)
run (Tru:xs, stack, state) = run (xs, push TT stack, state)
run (Fals:xs, stack, state) = run (xs, push FF stack, state)
run (Add:xs, stack, state) = run (xs, add stack, state)
run (Sub:xs, stack, state) = run (xs, sub stack, state)
run (Mult:xs, stack, state) = run (xs, mult stack, state)
run (Equ:xs, stack, state) = run (xs, eq stack, state)
run (Le:xs, stack, state) = run (xs, le stack, state)
run ((Fetch x):xs, stack, state) = run (xs, fetch x stack state, state)
run ((Store x):xs, x_stack:xs_stack, state) = run (xs, xs_stack, store x (x_stack:xs_stack) state)
run (And:xs, stack, state) = run (xs, myand stack, state)
run (Neg:xs, stack, state) = run (xs, neg stack, state)
run (Noop:xs, stack, state) = (xs, stack, state)
run ((Branch c1 c2):xs, TT:xs_stack, state) = run (c1++xs, xs_stack, state)
run ((Branch c1 c2):xs, FF:xs_stack, state) = run (c2++xs, xs_stack, state)
run ((Branch c1 c2):_, _:xs_stack, state) = error "Run-time error"
run ((Loop c1 c2):xs, stack, state) = run (c1 ++ [Branch (c2 ++[Loop c1 c2]) [Noop]] ++ xs, stack, state)


-- To help you test your assembler
testAssembler :: Code -> (String, String)
testAssembler code = (stack2Str stack, state2Str state)
  where (_,stack,state) = run (code, createEmptyStack, createEmptyState)

-- Examples:
-- testAssembler [Push 10,Push 4,Push 3] == ("3,4,10","")
-- testAssembler [Push 10,Push 4,Push 3,Sub,Mult] == ("-10","")
-- testAssembler [Fals,Push 3,Tru,Store "var",Store "a", Store "someVar"] == ("","a=3,someVar=False,var=True")
-- testAssembler [Fals,Store "var",Fetch "var"] == ("False","var=False")
-- testAssembler [Push (-20),Tru,Fals] == ("False,True,-20","")
-- testAssembler [Push (-20),Tru,Tru,Neg] == ("False,True,-20","")
-- testAssembler [Push (-20),Tru,Tru,Neg,Equ] == ("False,-20","")
-- testAssembler [Push (-20),Push (-21), Le] == ("True","")
-- testAssembler [Push 5,Store "x",Push 1,Fetch "x",Sub,Store "x"] == ("","x=4")
-- testAssembler [Push 10,Store "i",Push 1,Store "fact",Loop [Push 1,Fetch "i",Equ,Neg] [Fetch "i",Fetch "fact",Mult,Store "fact",Push 1,Fetch "i",Sub,Store "i"]] == ("","fact=3628800,i=1")

-- Part 2

-- Definição das estruturas de dados para a linguagem imperativa
data Aexp = Const Integer | Var String | AddAExpression Aexp Aexp | SubAexp Aexp Aexp | MultAExpression Aexp Aexp
    deriving (Show)

data Bexp = TrueVal | FalseVal | Eq Aexp Aexp | LeBExpression Aexp Aexp | AndBexp Bexp Bexp | Not Bexp
    deriving (Show)

data Stm = Assign String Aexp | Seq Stm Stm | If Bexp Stm Stm | While Bexp Stm
    deriving (Show)

-- Funções para compilar expressões aritméticas e booleanas
compA :: Aexp -> Code
compA (Const n) = [Push n]
compA (Var x) = [Fetch x]
compA (AddAExpression a1 a2) = compA a1 ++ compA a2 ++ [Add]
compA (SubAexp a1 a2) = compA a1 ++ compA a2 ++ [Sub]
compA (MultAExpression a1 a2) = compA a1 ++ compA a2 ++ [Mult]

compB :: Bexp -> Code
compB TrueVal = [Tru]
compB FalseVal = [Fals]
compB (Eq a1 a2) = compA a1 ++ compA a2 ++ [Equ]
compB (LeBExpression a1 a2) = compA a1 ++ compA a2 ++ [Le]
compB (AndBexp b1 b2) = compB b1 ++ compB b2 ++ [And]
compB (Not b) = compB b ++ [Neg]

-- Função para compilar instruções
compile :: Stm -> Code
compile (Assign x a) = compA a ++ [Store x]
compile (Seq s1 s2) = compile s1 ++ compile s2
compile (If b s1 s2) = compB b ++ [Branch (compile s1) (compile s2)]
compile (While b s) = [Loop (compB b ++ [Branch (compile s) [Noop]]) [Noop]]


-- Função para dividir a string do programa em tokens
lexer :: String -> [String]
lexer = words . replaceSpecialChars
    where replaceSpecialChars = map (\c -> if elem c ";{}()" then ' ' else c)


-- Função para analisar a string e criar uma lista de instruções
parse :: String -> [Stm]
parse str = buildData (lexer str)

-- Função auxiliar para construir os dados a partir dos tokens
buildData :: [String] -> [Stm]
buildData [] = []
buildData tokens = 
    let (stm, remainingTokens) = parseStm tokens
    in stm : buildData remainingTokens


-- Função para analisar uma instrução
parseStm :: [String] -> (Stm, [String])
parseStm ("if" : rest) =
    let (cond, rest1) = parseBexp rest
        (thenStm, rest2) = parseStm (dropWhile (/= "then") rest1)
        (elseStm, rest3) = parseStm (dropWhile (/= "else") rest2)
    in (If cond thenStm elseStm, dropWhile (/= ";") rest3)
parseStm ("while" : rest) =
    let (cond, rest1) = parseBexp rest
        (doStm, rest2) = parseStm (dropWhile (/= "do") rest1)
    in (While cond doStm, dropWhile (/= ";") rest2)
-- parseStm tokens = -- Outras instruções 

parseBexp :: [String] -> (Bexp, [String])
parseBexp tokens =
    case tokens of
        ("True" : rest) -> (TrueVal, rest)
        ("False" : rest) -> (FalseVal, rest)
        ("not" : rest) ->
            let (exp, rest1) = parseBexp rest
            in (Not exp, rest1)
        _ -> error "Syntax error"

-- Função para analisar uma expressão
parseExpr :: [String] -> (Aexp, [String])
parseExpr tokens =
    case tokens of
        [num] -> (Const (read num), [])
        (num : "+" : var : rest) -> (AddAExpression (Const (read num)) (Var var), rest)
        (var : "*" : num : rest) -> (Mult, rest)
        -- adicionar mais casos conforme necessário
        _ -> error "Syntax error"

-- Exemplo de uso:
-- parse "x := 3; y := x + 1; z := y * 2;"

-- To help you test your parser
testParser :: String -> (String, String)
testParser programCode = (stack2Str stack, state2Str state)
  where (_,stack,state) = run (compile (head (parse programCode)), createEmptyStack, createEmptyState)

-- Examples:
-- testParser "x := 5; x := x - 1;" == ("","x=4")
-- testParser "if (not True and 2 <= 5 = 3 == 4) then x :=1 else y := 2" == ("","y=2")
-- testParser "x := 42; if x <= 43 then x := 1; else (x := 33; x := x+1;)" == ("","x=1")
-- testParser "x := 42; if x <= 43 then x := 1; else x := 33; x := x+1;" == ("","x=2")
-- testParser "x := 42; if x <= 43 then x := 1; else x := 33; x := x+1; z := x+x;" == ("","x=2,z=4")
-- testParser "x := 2; y := (x - 3)*(4 + 2*3); z := x +x*(2);" == ("","x=2,y=-10,z=6")
-- testParser "i := 10; fact := 1; while (not(i == 1)) do (fact := fact * i; i := i - 1;);" == ("","fact=3628800,i=1")