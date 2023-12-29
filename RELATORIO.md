# Project Introduction

## Brief Introduction
This project involves the development of a Haskell program designed to simulate a low-level machine and to compile a small imperative language into machine instructions. This task serves as a practical application of functional programming principles, allowing for a deeper understanding of language translation and execution in computing.

## Haskell Programming Language
The project leverages Haskell's capabilities to manipulate complex data structures and functions in a concise and expressive manner. Haskell's strong typing system aids in preventing many common programming errors, thus ensuring the reliability and correctness of the simulation and compilation processes.

## Purpose of the Assignment
The primary objective of this assignment is twofold:

`Simulate a Low-Level Machine`: To implement a simulation of a low-level machine, where the machine configurations consist of code (a list of instructions), an evaluation stack for arithmetic and boolean expressions, and a storage state. This part of the assignment focuses on understanding the workings of basic computational constructs and their implementations in Haskell.

`Compile an Imperative Language`: To develop a compiler that translates a small imperative programming language into a list of machine instructions. This involves understanding the syntax and semantics of both the source and target languages and effectively mapping high-level constructs to low-level operations.
The assignment challenges students to apply functional programming concepts to solve problems in the domain of language processing and simulation. It also aims to enhance understanding of the core principles behind programming language design, compilation techniques, and the execution of programs.

# Part 1: Low-Level Machine Simulation

## Objective
Goal: The objective is to simulate a low-level machine that processes instructions, manages an evaluation stack for computations, and maintains a storage state. This simulation aims to demonstrate an understanding of basic machine operations and the Haskell language's capabilities in handling complex data structures and algorithms.

## Data Structures

### Inst Data Type and Code Type Synonym
The Inst data type enumerates all possible instructions the machine can execute, including arithmetic, logical, and control operations.
Code is a type synonym for a list of Inst values, representing a sequence of instructions to be executed by the machine.

### Stack and State Types
`Stack`: A new type representing the machine’s evaluation stack, where intermediate values are stored during computation.
`State`: A type representing the machine's state, which includes storage for variable bindings and other runtime information.

## Key Functions

### `createEmptyStack` and `createEmptyState`
`createEmptyStack`: Returns an empty stack, initialized for the machine’s operation.
`createEmptyState`: Generates an initial, empty state for the machine. This is crucial for starting the machine's operation from a known, consistent state.

### `stack2Str` and `state2Str`
`stack2Str`: Converts the stack into a string representation, displaying elements in order and separated by commas.
`state2Str`: Transforms the machine's state into a string format, showing variable-value pairs in a concise, ordered manner.

## Implementation of Instructions

**Instruction Implementation:**
Each instruction (e.g., push-n, add, mult, sub, branch) is implemented to manipulate the stack and state according to its defined operation.
For instance, add pops the top two elements from the stack, adds them, and pushes the result back onto the stack.

**Examples and Logic:**
Example implementations should be included here, with an explanation of the logic behind each instruction.

## `run` Function

**Implementation:**
The run function takes a tuple of Code, Stack, and State, executing the code sequence and returning the modified stack and state.
This function acts as the core of the simulation, orchestrating the execution of instructions and managing the machine's overall state.

**Challenges and Solutions:**
Discuss any difficulties encountered in implementing the run function, such as handling edge cases or ensuring correct state transformations.
Explain how these challenges were addressed, perhaps through debugging, restructuring code, or applying specific Haskell features.

# Part 2: Compiler for an Imperative Language

## Objective
The compiler's goal is to translate high-level imperative language constructs into machine instructions that the low-level machine can execute. This process demonstrates the principles of programming language translation and the bridge between high-level abstractions and low-level operations.

## Data Representation

`Arithmetic Expressions (Aexp)`: Describe how arithmetic expressions are represented in your code. Typically, this includes representations for constants, variables, and binary operations like addition, subtraction, and multiplication.
`Boolean Expressions (Bexp)`: Explain the representation of boolean expressions. This could involve boolean constants, comparison operations (equality, less than, etc.), and logical operators like AND and NOT.
`Statements (Stm)`: Outline the structure for representing imperative statements. This often includes assignments, sequencing (combining multiple statements), conditionals (if-then-else), and loops (while).

## Compiler Implementation

### `compile`, `compA`, `compB`

`compile`: Explain the main compiler function. Discuss how it takes a list of statements and translates them into a sequence of machine instructions.
compA and compB: Describe the implementation of these auxiliary functions for compiling arithmetic and boolean expressions. Emphasize how they generate code that ensures the results are correctly pushed onto the machine's evaluation stack.

**Translation Examples:**
`Example 1`: Show how an arithmetic expression like x + 1 is compiled into machine code, e.g., [push -1, fetch x, add].
`Example 2`: Describe the compilation of a more complex structure, such as the factorial program, highlighting the use of loops and conditionals.

## Parser Implementation

`parse Function`: Explain the parse function, detailing how it takes a string representation of the imperative program and converts it into the structured format ([Stm]) required for compilation.

**Lexer Role:**
  Discuss the lexer function, its role in breaking down the program string into tokens.
  Emphasize how it deals with syntactic constraints like operator precedence, parentheses, and handling of different types of tokens (variables, operators, etc.).

# Challenges and Solutions

Discussion of significant challenges faced during the project. Explanation of the solutions and strategies used to overcome these challenges.

# Conclusion

## Summary
Summarize the key accomplishments of the project.

## Reflection
Reflect on what was learned during the project.

# Appendices

Include any additional code snippets, test results, or relevant data not covered in the main sections.
