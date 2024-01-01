-- PFL 2023/24 - Haskell practical assignment quickstart

import Data.Char (isDigit)

main :: IO ()
main = do
    putStrLn "Running Assembler Tests:"
    runAllAssemblerTests
    putStrLn "Running Parser Tests:"
    runAllParserTests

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
myand (FF:FF:xs) = FF:xs
myand (_:xs) = error "Run-time error"

neg :: Stack -> Stack
neg (TT:xs) = FF:xs
neg (FF:xs) = TT:xs
neg (_:xs) = error "Run-time error"

run :: (Code, Stack, State) -> (Code, Stack, State)
run ([], stack, state) = ([], stack, state)

run (Noop:xs, stack, state) = (xs, stack, state)
run ((Store x):xs, x_stack:xs_stack, state) = run (xs, xs_stack, store x (x_stack:xs_stack) state)
run ((Branch c1 c2):xs, FF:xs_stack, state) = run (c2 ++ xs, xs_stack, state)
run ((Branch c1 c2):xs, TT:xs_stack, state) = run (c1 ++ xs, xs_stack, state)
run ((Fetch x):xs, stack, state) = run (xs, fetch x stack state, state)
run (Le:xs, stack, state) = run (xs, le stack, state)
run (Equ:xs, stack, state) = run (xs, eq stack, state)
run (Mult:xs, stack, state) = run (xs, mult stack, state)
run (Sub:xs, stack, state) = run (xs, sub stack, state)
run (Add:xs, stack, state) = run (xs, add stack, state)
run (Fals:xs, stack, state) = run (xs, push FF stack, state)
run (Tru:xs, stack, state) = run (xs, push TT stack, state)
run ((Push x):xs, stack, state) = run (xs, push (Int x) stack, state)
run ((Loop c1 c2):xs, stack, state) = run (c1 ++ [Branch (c2 ++ [Loop c1 c2]) [Noop]] ++ xs, stack, state)
run ((Branch _ _):_, _:_, _) = error "Run time error"
run (And:xs, stack, state) = run (xs, myand stack, state)
run (Neg:xs, stack, state) = run (xs, neg stack, state)


testAssembler :: Code -> (String, String)
testAssembler code = (stack2Str stack, state2Str state)
  where (_,stack,state) = run(code, createEmptyStack, createEmptyState)

runAllAssemblerTests :: IO ()
runAllAssemblerTests = do
    print $ testAssembler [Push 10,Push 4,Push 3,Sub,Mult] == ("-10","")
    print $ testAssembler [Fals,Push 3,Tru,Store "var",Store "a", Store "someVar"] == ("","a=3,someVar=False,var=True")
    print $ testAssembler [Fals,Store "var",Fetch "var"] == ("False","var=False")
    print $ testAssembler [Push (-20),Tru,Fals] == ("False,True,-20","")
    print $ testAssembler [Push (-20),Tru,Tru,Neg] == ("False,True,-20","")
    print $ testAssembler [Push (-20),Tru,Tru,Neg,Equ] == ("False,-20","")
    print $ testAssembler [Push (-20),Push (-21), Le] == ("True","")
    print $ testAssembler [Push 5,Store "x",Push 1,Fetch "x",Sub,Store "x"] == ("","x=4")
    print $ testAssembler [Push 10,Store "i",Push 1,Store "fact",Loop [Push 1,Fetch "i",Equ,Neg] [Fetch "i",Fetch "fact",Mult,Store "fact",Push 1,Fetch "i",Sub,Store "i"]] == ("","fact=3628800,i=1")
    
-- You should get an exception with the string: "Run-time error"
-- If you test:
    --print $ testAssembler [Tru,Tru,Store "y", Fetch "x",Tru]

-- Part 2

-- Definição das estruturas de dados para a linguagem imperativa
data Aexp = Const Integer | Var String | AddAExpression Aexp Aexp | SubAexp Aexp Aexp | MultAExpression Aexp Aexp | AEmpty
    deriving (Show)

data Bexp = TrueVal | FalseVal | Eq Aexp Aexp | EqB Bexp Bexp | LeBExpression Aexp Aexp | AndBexp Bexp Bexp | Not Bexp | BEmpty | Rec | Aexp Aexp | RecAexp Aexp
    deriving (Show)

data Stm = Assign String Aexp | Seq [Stm] | If Bexp Stm Stm | While Bexp Stm | Empty
    deriving (Show)

-- Funções para compilar expressões aritméticas e booleanas
compA :: Aexp -> Code
compA (Const n) = [Push n]
compA (Var x) = [Fetch x]
compA (AddAExpression a1 a2) = compA a2 ++ compA a1 ++ [Add]
compA (SubAexp a1 a2) = compA a2 ++ compA a1 ++ [Sub]
compA (MultAExpression a1 a2) = compA a2 ++ compA a1 ++ [Mult]

compB :: Bexp -> Code
compB TrueVal = [Tru]
compB FalseVal = [Fals]
compB (Eq a1 a2) = compA a2 ++ compA a1 ++ [Equ]
compB (EqB a1 a2) = compB a2 ++ compB a1 ++ [Equ]
compB (LeBExpression a1 a2) = compA a2 ++ compA a1 ++ [Le]
compB (AndBexp b1 b2) = compB b2 ++ compB b1 ++ [And]
compB (Not b) = compB b ++ [Neg]

-- Função para compilar instruções
compile :: [Stm] -> Code
compile [] = []
compile ((Assign x a):rest) = compA a ++ [Store x] ++ compile rest
compile ((Seq s1):rest) = compile s1 ++ compile rest
compile ((If b s1 s2):rest) = compB b ++ [Branch (compile [s1]) (compile [s2])] ++ compile rest
compile ((While b s):rest) = [Loop (compB b) (compile [s])] ++ compile rest


lexerVar :: String -> String -> (String,String)
lexerVar var [] = (var,[])
lexerVar var (v:' ':rest) = (var++[v],rest)
lexerVar var (v:';':rest) = (var++[v],';':rest)
lexerVar var (v:'(':rest) = (var++[v],'(':rest)
lexerVar var (v:')':rest) = (var++[v],')':rest)
lexerVar var (v:'+':rest) = (var++[v],'+':rest)
lexerVar var (v:'-':rest) = (var++[v],'-':rest)
lexerVar var (v:'*':rest) = (var++[v],'*':rest)
lexerVar var (v:':':rest) = (var++[v],':':rest)
lexerVar var (v:'<':rest) = (var++[v],'<':rest)
lexerVar var (v:'=':rest) = (var++[v],'=':rest)
lexerVar var (v:rest) = lexerVar (var++[v]) rest

-- Função para dividir a string do programa em tokens
lexer :: String -> [String]
lexer [] = []
lexer (' ':rest) = lexer rest
lexer (';':rest) = [";"] ++ lexer rest
lexer ('(':rest) = ["("] ++ lexer rest
lexer (')':rest) = [")"] ++ lexer rest
lexer ('i':'f':rest) = ["if"] ++ lexer rest
lexer ('t':'h':'e':'n':rest) = ["then"] ++ lexer rest
lexer ('e':'l':'s':'e':rest) = ["else"] ++ lexer rest
lexer ('w':'h':'i':'l':'e':rest) = ["while"] ++ lexer rest
lexer ('d':'o':rest) = ["do"] ++ lexer rest
lexer ('n':'o':'t':rest) = ["not"] ++ lexer rest
lexer ('a':'n':'d':rest) = ["and"] ++ lexer rest
lexer ('T':'r':'u':'e':rest) = ["True"] ++ lexer rest
lexer ('F':'a':'l':'s':'e':rest) = ["False"] ++ lexer rest
lexer (':':'=':rest) = [":="] ++ lexer rest
lexer ('<':'=':rest) = ["<="] ++ lexer rest
lexer ('=':'=':rest) = ["=="] ++ lexer rest
lexer ('-':rest) = ["-"] ++ lexer rest
lexer ('+':rest) = ["+"] ++ lexer rest
lexer ('*':rest) = ["*"] ++ lexer rest
lexer ('=':rest) = ["="] ++ lexer rest
lexer rest =
  let (var, rest1) = lexerVar [] rest
  in [var] ++ lexer rest1



-- Funções de Parsing para Aexp, Bexp, e Stm
parseAexp :: Aexp -> [String] -> (Aexp, [String])
parseAexp last [] = (last, [])
parseAexp last (";":rest) = (last,rest)
parseAexp last ("==":rest) = (last,"==":rest)
parseAexp last ("<=":rest) = (last,"<=":rest)
parseAexp last (":=":rest) = (last,rest)
parseAexp last ("=":rest) = (last,"=":rest)
parseAexp last ("(":rest) =
  let (a,rest1) = parseAexpPriority last rest
  in parseAexp a rest1
parseAexp last (")":rest) = (last, ")":rest)
parseAexp last ("and":rest) = (last, "and":rest)
parseAexp last ("do":rest) = (last, "do":rest)
parseAexp last ("then":rest) = (last, "then":rest)
parseAexp last ("else":rest) = (last, rest)
parseAexp last ("+":v1:"*":rest) =
  let (exp1, rest1) = parseAexp last (v1:"*":rest)
  in (AddAExpression last exp1, rest1)
parseAexp last ("-":v1:"*":rest) =
  let (exp1, rest1) = parseAexp last (v1:"*":rest)
  in (SubAexp last exp1, rest1)
parseAexp last ("+":"(":rest) =
  let (exp1, rest1) = parseAexp last ("(":rest)
  in (AddAExpression last exp1, rest1)
parseAexp last ("-":"(":rest) =
  let (exp1, rest1) = parseAexp last ("(":rest)
  in (SubAexp last exp1, rest1)
parseAexp last ("*":"(":rest) =
  let (exp1, rest1) = parseAexp last ("(":rest)
  in (MultAExpression last exp1, rest1)
parseAexp last ("+":v1:rest) =
  let (exp1, _) = parseAexp last [v1]
  in parseAexp (AddAExpression last exp1) rest
parseAexp last ("-":v1:rest) =
  let (exp1, _) = parseAexp last [v1]
  in parseAexp (SubAexp last exp1) rest
parseAexp last ("*":v1:rest) =
  let (exp1, _) = parseAexp last [v1]
  in parseAexp (MultAExpression last exp1) rest
parseAexp last (x:rest)
  | all isDigit x = parseAexp (Const (read x)) rest
  | otherwise     = parseAexp (Var x) rest

parseAexpPriority :: Aexp -> [String] -> (Aexp, [String])
parseAexpPriority last ("(":rest) = parseAexpPriority last rest
parseAexpPriority last (")":rest) = (last, rest)
parseAexpPriority last ("+":v1:"*":rest) =
  let (exp1, rest1) = parseAexp last (v1:"*":rest)
  in (AddAExpression last exp1, rest1)
parseAexpPriority last ("-":v1:"*":rest) =
  let (exp1, rest1) = parseAexp last (v1:"*":rest)
  in (SubAexp last exp1, rest1)
parseAexpPriority last ("+":"(":rest) =
  let (exp1, rest1) = parseAexp last ("(":rest)
  in (AddAExpression last exp1, rest1)
parseAexpPriority last ("-":"(":rest) =
  let (exp1, rest1) = parseAexp last ("(":rest)
  in (SubAexp last exp1, rest1)
parseAexpPriority last ("*":"(":rest) =
  let (exp1, rest1) = parseAexp last ("(":rest)
  in (MultAExpression last exp1, rest1)
parseAexpPriority last ("+":v1:rest) =
  let (exp1, _) = parseAexp last [v1]
  in parseAexpPriority (AddAExpression last exp1) rest
parseAexpPriority last ("-":v1:rest) =
  let (exp1, _) = parseAexp last [v1]
  in parseAexpPriority (SubAexp last exp1) rest
parseAexpPriority last ("*":v1:rest) =
  let (exp1, _) = parseAexp last [v1]
  in parseAexpPriority (MultAExpression last exp1) rest
parseAexpPriority last (x:rest)
  | all isDigit x = parseAexpPriority (Const (read x)) rest
  | otherwise     = parseAexpPriority (Var x) rest


parseBexp :: Bexp -> [String] -> (Bexp, [String]) -- recursive while != then or do
parseBexp last ("then":rest) = (last,rest)
parseBexp last ("do":rest) = (last,rest)
parseBexp Rec (";":rest) = parseBexp Rec rest
parseBexp Rec ("(":rest) = parseBexpPriority BEmpty rest
parseBexp Rec (")":rest) = parseBexp Rec rest
parseBexp Rec ("True":rest) = (TrueVal, rest)
parseBexp Rec ("False":rest) = (FalseVal, rest)
parseBexp (RecAexp last) ("==":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in (Eq last exp1, rest1)
parseBexp (RecAexp last) ("<=":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in (LeBExpression last exp1, rest1)
parseBexp Rec ("not":rest) =
  let (exp, rest1) = parseBexp Rec rest
  in (Not exp, rest1)
parseBexp Rec rest =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexp (RecAexp exp1) rest1
parseBexp last [] = (last,[])
parseBexp last (";":rest) = (last,rest)
parseBexp last ("(":rest) = parseBexpPriority last rest
parseBexp last (")":rest) = parseBexp last rest
parseBexp last ("True":rest) = parseBexp TrueVal rest
parseBexp last ("False":rest) = parseBexp FalseVal rest
parseBexp (Aexp last) ("==":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexp (Eq last exp1) rest1
parseBexp (Aexp last) ("<=":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexp (LeBExpression last exp1) rest1
parseBexp last ("and":rest) =
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexp (AndBexp last exp1) rest1
parseBexp (AndBexp x y) ("=":rest) =
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexp (AndBexp x (EqB y exp1)) rest1
parseBexp last ("=":rest) =
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexp (EqB last exp1) rest1
parseBexp last ("not":rest) =
  let (exp, rest1) = parseBexp Rec rest
  in parseBexp (Not exp) rest1
parseBexp last rest =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexp (Aexp exp1) rest1


parseBexpPriority :: Bexp -> [String] -> (Bexp, [String]) -- recursive while != then or do
parseBexpPriority Rec (";":rest) = parseBexp Rec rest
parseBexpPriority Rec ("(":rest) = parseBexpPriority BEmpty rest
parseBexpPriority Rec (")":rest) = (Rec, rest)
parseBexpPriority Rec ("True":rest) = (TrueVal, rest)
parseBexpPriority Rec ("False":rest) = (FalseVal, rest)
parseBexpPriority (RecAexp last) ("==":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in (Eq last exp1, rest1)
parseBexpPriority (RecAexp last) ("<=":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in (LeBExpression last exp1, rest1)
parseBexpPriority Rec ("not":rest) =
  let (exp, rest1) = parseBexp Rec rest
  in (Not exp, rest1)
parseBexpPriority Rec rest =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexpPriority (RecAexp exp1) rest1
parseBexpPriority last (";":rest) = parseBexpPriority last rest
parseBexpPriority last ("(":rest) = 
  let (l, rest1) = parseBexpPriority last rest
  in parseBexpPriority l rest1
parseBexpPriority last ("True":rest) = parseBexpPriority TrueVal rest
parseBexpPriority last ("False":rest) = parseBexpPriority FalseVal rest
parseBexpPriority (Aexp last) ("==":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexpPriority (Eq last exp1) rest1
parseBexpPriority (Aexp last) ("<=":rest) =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexpPriority (LeBExpression last exp1) rest1
parseBexpPriority last ("and":rest) =
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexpPriority (AndBexp last exp1) rest1
parseBexpPriority (AndBexp x y) (")":"=":rest) =
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexpPriority (EqB (AndBexp x y) exp1) (")":rest1)
parseBexpPriority (AndBexp x y) ("=":rest) =
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexpPriority (AndBexp x (EqB y exp1)) rest1
parseBexpPriority last ("=":rest) =
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexpPriority (EqB last exp1) rest1
parseBexpPriority last ("not":rest) =
  let (exp, rest1) = parseBexp Rec rest
  in parseBexpPriority (Not exp) rest1
parseBexpPriority last (")":rest) = (last, rest)
parseBexpPriority last rest =
  let (exp1, rest1) = parseAexp AEmpty rest
  in parseBexpPriority (Aexp exp1) rest1

parseStm :: [String] -> (Stm, [String])
parseStm [] = (Seq [],[])
parseStm (";":rest) = parseStm rest
parseStm ("if":rest) =
  let (cond, rest1) = parseBexp BEmpty rest
      (stm1, rest2) = parseStm rest1
      (stm2, rest3) = parseStm rest2
  in (If cond stm1 stm2, rest3)
parseStm ("while":rest) =
  let (cond, rest1) = parseBexp BEmpty rest
      (stm, rest2) = parseStm rest1
  in (While cond stm, rest2)
parseStm (var:":=":rest) =
  let (exp, rest1) = parseAexp AEmpty rest
  in (Assign var exp, rest1)
parseStm ("then":rest) = parseStm rest
parseStm ("do":rest) = parseStm rest
parseStm ("else":rest) = parseStm rest
parseStm ("(":rest) =
  let (stm1, rest1) = parseStmPriority rest
  in (stm1 , rest1)
parseStm (")":rest) = parseStm rest

parseStmPriority :: [String] -> (Stm, [String])
partStmPriority (";":rest) = parseStmPriority rest
parseStmPriority ("if":rest) =
  let (cond, rest1) = parseBexp BEmpty rest
      (stm1, rest2) = parseStm rest1
      (stm2, rest3) = parseStm rest2
      (Seq stm, rest4) = parseStmPriority rest3
  in (Seq ([If cond stm1 stm2]++stm),rest4)
parseStmPriority ("while":rest) =
  let (cond, rest1) = parseBexp BEmpty rest
      (stm, rest2) = parseStm rest1
      (Seq stm1, rest3) = parseStmPriority rest2
  in (Seq ([While cond stm]++stm1), rest3)
parseStmPriority (var:":=":rest) =
  let (exp, rest1) = parseAexp AEmpty rest
      (Seq stm, rest2) = parseStmPriority rest1
  in (Seq ([Assign var exp]++stm), rest2)
parseStmPriority ("(":rest) =
  let (stm1, rest1) = parseStmPriority rest
  in (stm1 , rest1)
parseStmPriority (")":rest) = (Seq [], rest)
parseStmPriority ("else":rest) = (Seq [], rest)


-- Função parse final: Converte uma string para Stm
parse :: String -> [Stm]
parse input =
  let (stm, rest) = parseStm (lexer input)
      parseSeq [] = []
      parseSeq rest =
         case parseStm rest of
          (nextStm, remaining) ->
            case nextStm of
              Seq seqStm -> seqStm ++ parseSeq remaining
              _ -> [nextStm] ++ parseSeq remaining
  in [stm] ++ parseSeq rest

testParser :: String -> (String, String)
testParser programCode = (stack2Str stack, state2Str state)
  where (_,stack,state) = run(compile (parse programCode), createEmptyStack, createEmptyState)


runAllParserTests :: IO ()
runAllParserTests = do
  print $ testParser "x := 5; x := x - 1;" == ("","x=4")
  print $ testParser "if (not True and 2 <= 5 = 3 == 4) then x :=1 else y := 2" == ("","y=2")
  print $ testParser "x := 42; if x <= 43 then x := 1; else (x := 33; x := x+1;)" == ("","x=1")
  print $ testParser "x := 42; if x <= 43 then x := 1; else x := 33; x := x+1;" == ("","x=2")
  print $ testParser "x := 42; if x <= 43 then x := 1; else x := 33; x := x+1; z := x+x;" == ("","x=2,z=4")
  print $ testParser "x := 2; y := (x - 3)*(4 + 2*3); z := x +x*(2);" == ("","x=2,y=-10,z=6")
  print $ testParser "i := 10; fact := 1; while (not(i == 1)) do (fact := fact * i; i := i - 1;);" == ("","fact=3628800,i=1")