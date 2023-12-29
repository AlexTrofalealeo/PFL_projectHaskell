module Proj where
import Data.Char (isDigit)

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


-- Part 2

-- Definição das estruturas de dados para a linguagem imperativa
data Aexp = Const Integer | Var String | AddAExpression Aexp Aexp | SubAexp Aexp Aexp | MultAExpression Aexp Aexp
    deriving (Show)

data Bexp = TrueVal | FalseVal | Eq Aexp Aexp | EqB Bexp Bexp | LeBExpression Aexp Aexp | AndBexp Bexp Bexp | Not Bexp | Empty | Rec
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
parseAexp :: [String] -> (Aexp, [String])
parseAexp (";":rest) = parseAexp rest
parseAexp ("(":rest) = parseAexp rest
parseAexp (")":rest) = parseAexp rest
parseAexp ("+":rest) = 
  let (exp1, rest1) = parseAexp rest
      (exp2, rest2) = parseAexp rest1
  in (AddAExpression exp1 exp2, rest2)
parseAexp ("-":rest) = 
  let (exp1, rest1) = parseAexp rest
      (exp2, rest2) = parseAexp rest1
  in (SubAexp exp1 exp2, rest2)
parseAexp ("*":rest) = 
  let (exp1, rest1) = parseAexp rest
      (exp2, rest2) = parseAexp rest1
  in (MultAExpression exp1 exp2, rest2)
parseAexp (x:rest) 
  | all isDigit x = (Const (read x), rest)
  | otherwise     = (Var x, rest)


parseBexp :: Bexp -> [String] -> (Bexp, [String]) -- recursive while != then or do
parseBexp Rec (";":rest) = parseBexp Rec rest
parseBexp Rec ("(":rest) = parseBexp Rec rest
parseBexp Rec (")":rest) = parseBexp Rec rest
parseBexp Rec ("True":rest) = (TrueVal, rest)
parseBexp Rec ("False":rest) = (FalseVal, rest)
parseBexp Rec (v1:"==":v2:rest) =
  let (exp1, rest1) = parseAexp [v1]
      (exp2, rest2) = parseAexp [v2]
  in (Eq exp1 exp2, rest)
parseBexp Rec (v1:"<=":v2:rest) = 
  let (exp1, rest1) = parseAexp [v1]
      (exp2, rest2) = parseAexp [v2]
  in (LeBExpression exp1 exp2, rest)
parseBexp Rec ("not":rest) = 
  let (exp, rest1) = parseBexp Rec rest
  in (Not exp, rest1)
parseBexp last (";":rest) = parseBexp last rest
parseBexp last ("(":rest) = parseBexp last rest
parseBexp last (")":rest) = parseBexp last rest
parseBexp last ("True":rest) = parseBexp (TrueVal) rest
parseBexp last ("False":rest) = parseBexp (FalseVal) rest
parseBexp last (v1:"==":v2:rest) =
  let (exp1, rest1) = parseAexp [v1]
      (exp2, rest2) = parseAexp [v2]
  in parseBexp (Eq exp1 exp2) rest
parseBexp last (v1:"<=":v2:rest) = 
  let (exp1, rest1) = parseAexp [v1]
      (exp2, rest2) = parseAexp [v2]
  in parseBexp (LeBExpression exp1 exp2) rest
parseBexp last ("and":rest) = 
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexp (AndBexp last exp1) rest1
parseBexp last ("=":rest) = 
  let (exp1, rest1) = parseBexp Rec rest
  in parseBexp (EqB last exp1) rest1
parseBexp last ("not":rest) = 
  let (exp, rest1) = parseBexp Rec rest
  in parseBexp (Not exp) rest1
parseBexp last ("then":rest) = (last,rest)
parseBexp last ("do":rest) = (last,rest)


parseStm :: [String] -> (Stm, [String])
partStm (";":rest) = parseStm rest
partStm ("(":rest) = parseStm rest
partStm (")":rest) = parseStm rest
parseStm ("if":rest) = 
  let (cond, rest1) = parseBexp Empty rest
      (stm1, _:rest2) = parseStm rest1
      (stm2, rest3) = parseStm rest2
  in (If cond stm1 stm2, rest3)
parseStm ("while":rest) = 
  let (cond, rest1) = parseBexp Empty rest
      (stm, rest2) = parseStm rest1
  in (While cond stm, rest2)
parseStm (var:":=":rest) = 
  let (exp, rest1) = parseAexp rest
  in (Assign var exp, rest1)
parseStm tokens = 
  let (stm1, rest1) = parseStm tokens
      (stm2, rest2) = parseStm rest1
  in (Seq stm1 stm2, rest2)


-- Função parse final: Converte uma string para Stm
parse :: String -> Stm
parse input = 
  let (stm, rest) = parseStm (lexer input)
      parseSeq acc [] = acc
      parseSeq acc rest =
        let (nextStm, remaining) = parseStm rest
        in parseSeq (Seq acc nextStm) remaining
  in parseSeq stm rest
