module Execution where

import Proj
import Data.Map.Strict as HashMap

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
