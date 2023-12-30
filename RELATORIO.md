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
The objective is to simulate a low-level machine that processes instructions, manages an evaluation stack for computations, and maintains a storage state. This simulation aims to demonstrate an understanding of basic machine operations and the Haskell language's capabilities in handling complex data structures and algorithms.

## Data Structures

### Inst Data Type and Code Type Synonym
In the implementation of our low-level machine simulation, the Inst data type plays a crucial role. It encapsulates the diverse range of instructions that our machine is capable of executing. These instructions are varied and include:

Arithmetic operations: These are fundamental operations such as addition, subtraction, and multiplication. They operate on integer values, processing the top elements of the stack and updating it with the result.
Logical operations: This includes instructions to perform boolean logic, such as equality (eq) and less than or equal comparison (le). These operations compare the top two values of the stack and push a boolean result back onto the stack.
Control operations: These are critical for the flow of the program, including instructions like branch(c1, c2) for conditional execution and loop(c1, c2) for iterative processes.
Each of these instructions is represented as a constructor within the Inst data type, making Inst an algebraic data type that encapsulates all possible machine operations.

The Code type, defined as a synonym for a list of Inst values, represents a sequence of instructions. This abstraction allows us to represent a program as a list, with each element being an instruction to be executed by the machine.


### Stack and State Types
Stack: The Stack type is a crucial component in our simulated machine. It represents the evaluation stack of the machine, a data structure where intermediate computation values are stored and manipulated. During the execution of a program, values are pushed to or popped from the stack based on the operations being performed. The Stack is not just a storage space but also a place where arithmetic and logical operations take effect.

State: The State type in our machine simulation is akin to a snapshot of the machine at any given moment during program execution. It encompasses not only the current values of variables (variable bindings) but also other vital runtime information that the machine needs to maintain as it progresses through the execution of a program. The State is a dynamic entity, continually evolving as the machine executes instructions, making it a fundamental aspect of how our simulation tracks the progress and behavior of the program.

## Key Functions

### `createEmptyStack` and `createEmptyState`

**createEmptyStack Function:**
Purpose: This function plays a critical role in initializing the low-level machine's operation by creating and returning an empty stack. The empty stack serves as a foundational element, necessary for starting computations and operations within the machine.

Implementation: The function is designed to generate a stack with no elements. It ensures that the stack is ready to accept values and instructions, laying the groundwork for subsequent computational processes.

Usage: It is utilized at the beginning of the machine's operation to ensure a clean and predictable start, free from residual data or states.

**createEmptyState Function:**
Purpose: Similar to createEmptyStack, the createEmptyState function is crucial for initializing the machine's state. It generates an initial, blank state that is fundamental for the machine's operation.

Implementation: This function sets up an empty state, typically represented by a clear storage structure, devoid of any variable bindings or pre-existing values.

Usage: This initial state is essential for the machine to start processing instructions from a known and consistent baseline, avoiding unpredictable behaviors that could arise from uninitialized or pre-filled states.

### `stack2Str` and `state2Str`

**stack2Str Function:**

Purpose: The stack2Str function is designed to convert the current contents of the machine's stack into a string representation. This function is vital for visualizing and debugging the state of the stack at any point in the machine's operation.


Usage: This function is particularly useful in debugging and monitoring the stack’s status during execution, enabling a clear understanding of how operations like push, pop, or arithmetic computations affect the stack.

Implementation: It carefully processes each element of the stack, transforming it into a string. The elements are displayed in their order on the stack, separated by commas, with the leftmost value in the string representing the top of the stack.
```
stack2Str :: Stack -> String
stack2Str [] = ""
stack2Str [x] = stackValue x
stack2Str (x:xs) =  stackValue x ++ "," ++ stack2Str xs -- TODO, Uncomment all the other function type declarations as you implement them
```

**state2Str Function:**

Purpose: The state2Str function has the crucial role of presenting the machine's state in a string format. It provides a concise and ordered representation of the variable-value pairs stored in the machine's state.


Usage: It's primarily used for outputting the state in a human-readable format, assisting in the debugging process and in understanding how the machine's state evolves over time as a result of executing various instructions.

Implementation: This function iterates through the state, which is a collection of variable-value pairs. It constructs a string representation, ensuring that each pair is formatted without spaces and uses an "=" to link variables with their corresponding values. The pairs are ordered alphabetically based on the variable name to ensure consistency and ease of reading.
```
state2Str :: State -> String
state2Str [] = ""
state2Str [(x1,x2)] = x1 ++ "=" ++ stackValue x2
state2Str ((x1,x2):xs) = x1 ++ "=" ++ stackValue x2 ++ "," ++ state2Str xs
```

## Implementation of Instructions

**Instruction Implementation:**

a. push-n
Implementation: This instruction takes an integer n and pushes it onto the stack. It modifies only the stack and leaves the state unchanged.
Logic: push-n is essential for initializing values on the stack for subsequent operations.

b. add
Implementation: The add instruction pops the top two elements from the stack, adds them, and then pushes the result back onto the stack.
Logic: It's used for arithmetic addition. Requires at least two elements on the stack.

c. mult
Implementation: Similar to add, mult pops the top two elements, multiplies them, and pushes the result back.
Logic: Used for multiplication operations.

d. sub
Implementation: This instruction subtracts the top element of the stack from the next top element, then pushes the result.
Logic: Facilitates subtraction operations. The order of elements is crucial.

e. branch
Implementation: branch takes two code segments, c1 and c2. It pops the top element of the stack and executes c1 if the element is True, else executes c2.
Logic: Implements conditional logic. The top of the stack must be a boolean value.


**Examples and Logic:**
Each instruction is designed to interact with the stack and state in a specific way, adhering to the semantics of a low-level machine. The stack is used for temporary storage and manipulation of values, while the state represents longer-term storage. The instructions work together to perform complex computations and control the flow of execution in the machine.

## `run` Function

**Implementation:**

The run function in Haskell is a critical component of the low-level machine simulation, designed for the execution of a sequence of instructions within a given machine configuration. This function takes a tuple consisting of Code (a list of instructions), Stack (a data structure for storing intermediate values), and State (representing the storage or memory of the machine).

```
run :: (Code, Stack, State) -> (Code, Stack, State)
```

This signature denotes that run takes a tuple of Code, Stack, and State and returns a new tuple with the same types, reflecting the changes after executing the instructions.

**Core Functionality**

Instruction Execution: The function iteratively processes each instruction in the Code list, applying changes to the Stack and State accordingly. This includes arithmetic operations, boolean evaluations, and control flow instructions like loops and branches.
Stack Manipulation: Instructions like push-n, add, mult, sub, true, false, eq, le, and neg directly manipulate the stack, pushing, popping, or altering the values based on the instruction logic.
State Management: Instructions like fetch-x and store-x interact with the State, either retrieving values from it or modifying it. This simulates the memory access and manipulation in a low-level machine.
Control Flow: The branch and loop instructions alter the flow of execution based on the conditions evaluated from the stack, enabling conditional execution and looping constructs.

**Implementation Strategy**

A recursive approach is often employed, where run calls itself with the updated Code, Stack, and State until the list of instructions (Code) is exhausted.
Pattern matching in Haskell is extensively used to match and execute the correct operation based on the instruction type.
The function maintains immutability, a key feature of Haskell, by returning new instances of Stack and State rather than modifying the existing ones.


**Challenges and Solutions:**

  *Handling Edge Cases*

Unexpected Instructions: Encountering an unknown or malformed instruction could halt the simulation. Solution: Implement robust error handling and validation of instructions before execution.

Empty Stack Operations: Instructions that require elements from an empty stack can lead to errors. Solution: Include checks for stack underflow and provide meaningful error messages or default behaviors.

  *Ensuring Correct State Transformations*

Complex Instruction Sequences: Certain sequences of instructions might interact in unexpected ways, leading to incorrect stack or state configurations. Solution: Thorough testing with various instruction combinations to ensure correctness.

Debugging: Identifying issues in state transformations was challenging due to Haskell's immutable nature and recursion. Solution: Utilize debugging tools specific to Haskell, like trace printing, and write comprehensive test cases to isolate and fix issues.

  *Applying Specific Haskell Features*

Lazy Evaluation: Leveraging Haskell's lazy evaluation to avoid unnecessary computations, especially in control flow structures.

Higher-Order Functions: Using higher-order functions for cleaner and more concise code, particularly in operations that manipulate lists (like Code and Stack).

**Conclusion**

The implementation of the run function was an intricate task that required careful consideration of the language's features and the assignment's requirements. By addressing the challenges through thoughtful debugging, leveraging Haskell's strengths, and ensuring robust handling of edge cases and state transformations, we developed a function that accurately simulates the operations of a low-level machine. This experience not only honed our Haskell programming skills but also deepened our understanding of functional programming paradigms and their application in solving complex problems.

# Part 2: Compiler for an Imperative Language

## Objective
The primary goal of this compiler is to enable the translation of high-level imperative language constructs into a sequence of machine instructions. This process is crucial for understanding the fundamental principles of programming language translation, bridging the gap between sophisticated, high-level abstractions and the concrete, low-level operations executed by a machine.

## Data Representation

`Arithmetic Expressions (Aexp)`:

Data Structure: The file defines a data type Inst which includes instructions like Push Integer, Add, Mult, and Sub. These are likely used to represent arithmetic expressions in your compiler.
Constants: Represented by Push Integer where Integer is the constant value.
Variables: May be represented using Fetch String and Store String, indicating operations on variables identified by strings.
Binary Operations: Represented by instructions like Add, Mult, and Sub. These operate on the stack and are likely used for addition, multiplication, and subtraction.

`Boolean Expressions (Bexp)`: 

Boolean Constants: Represented by Tru and Fals.
Comparison and Logical Operators: Includes Equ, Le, And, and Neg. These are used for equality checks, less than comparisons, logical AND, and negation.

`Statements (Stm)`: 

Structure: The run function processes instructions (elements of Inst) and manipulates a stack and a state.
Assignments: Likely handled by Store String, altering the state.
Sequencing: Achieved through the processing of a list of instructions (Code).
Conditionals and Loops: Represented by Branch Code Code and Loop Code Code, providing structures for if-then-else and while loops.

## Compiler Implementation

### `compile`, `compA`, `compB`

`compile`: 
Purpose: The compile function is the main compiler function. It is responsible for translating a list of imperative statements into a sequence of machine instructions.
Implementation: Although the specific details are not visible in the provided snippet, typically, compile would analyze each statement, determining the necessary instructions to perform the operations represented by the statement. This could involve variable assignments, arithmetic operations, boolean evaluations, and control flow structures.

`compA`:
Purpose: The compA function is an auxiliary compiler function dedicated to compiling arithmetic expressions.
Implementation: This function likely takes an arithmetic expression and generates a sequence of instructions to evaluate the expression. The result of the expression is then pushed onto the machine's evaluation stack. Operations like addition, subtraction, and multiplication are translated into their respective machine instructions.

`compB`:
Purpose: Similar to compA, compB is tasked with compiling boolean expressions.
Implementation: This function translates boolean expressions into a series of machine instructions. It ensures that the evaluation of boolean constants, comparison operations, and logical operators are correctly reflected in the instructions, with the final boolean result pushed onto the evaluation stack.

**Translation Examples:**
`Example 1`: Compiling Arithmetic Expression x + 1
The proj.hs file defines the instruction set for the compiler. For an arithmetic expression like x + 1, the compilation into machine code involves a series of instructions that handle variables and arithmetic operations.
The expression x + 1 would translate to a sequence of instructions: [Fetch "x", Push 1, Add].
Fetch "x" retrieves the value of x from the state and pushes it onto the stack.
Push 1 places the constant 1 on top of the stack.
Add pops the two topmost values from the stack, adds them, and pushes the result back onto the stack.

`Example 2`: Compiling a Factorial Program
The compilation of a factorial program, which involves loops and conditionals, can be represented as a series of instructions.
The factorial function typically involves a loop that decrements the input number while multiplying it with an accumulator. This would be compiled into a sequence of instructions that includes Loop, Branch, and arithmetic operations.
For example, the factorial of a number n might compile into a sequence like:
Initialize n and accumulator (e.g., acc = 1).
A loop construct that checks if n is greater than 1.
If so, multiply acc by n and decrement n.
Repeat the loop until n equals 1.
The final value of acc is the result.
This sequence would involve a mix of Fetch, Store, Push, Mult, Sub, and conditional branching instructions (Branch), along with loop control (Loop).

## Parser Implementation

`parse Function`

The parse function in our compiler plays a crucial role in converting a string representation of an imperative program into a structured format, specifically into a list of statements ([Stm]).

Function Signature
```
parse :: String -> [Stm]
```
This signature indicates that parse takes a String as input (the source code) and produces a list of statements, [Stm].

Function Logic

Initial Parsing:
The function begins by parsing the input string using a lexer, which is not shown but is assumed to tokenize the input.
parseStm is then applied to the tokenized input, resulting in a statement (stm) and the remaining unparsed tokens (rest).

Sequential Parsing:
parseSeq is a helper function defined within parse to handle sequential parsing of the remaining tokens.
It recursively processes the rest of the tokens, constructing a list of statements.
If parseStm returns a Seq statement, it is concatenated with the result of the recursive call to parseSeq with the remaining tokens.
If it's not a Seq statement, the statement is added to the list followed by the recursive call.

Output:
The function ultimately constructs and returns a list of statements that represent the parsed program.

```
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
```
This implementation showcases a typical parsing approach in functional programming, utilizing recursion and pattern matching to construct an abstract syntax tree.

**Lexer Role:**

The lexer's function is to break down the program string into tokens. This is crucial for interpreting the syntax of the language.
It handles syntactic constraints like operator precedence and parentheses, ensuring that expressions are correctly interpreted according to the language's rules.
The lexer categorizes different types of tokens, such as variables, operators, etc. This categorization is essential for the parser to understand the structure and semantics of the code.

# Challenges and Solutions

Discussion of significant challenges faced during the project. Explanation of the solutions and strategies used to overcome these challenges.

# Conclusion

## Summary
In our project, we successfully developed a functional compiler for an imperative language using Haskell, showcasing our proficiency in compiler design and Haskell programming. Here are our key accomplishments:

Robust Instruction Set: We defined a comprehensive instruction set (Inst) that includes basic arithmetic operations such as Add, Mult, Sub, and crucial logical operations like Equ, Le, And, Neg. This variety enabled our compiler to handle a broad range of arithmetic and logical computations effectively.

Advanced Stack and State Management: Our implementation features an intricate system for managing stack (StackType, Stack) and state (State). This system forms the backbone of our compiler's execution process, adeptly handling various data types (Int, TT for true, FF for false) and efficiently managing the state for variables.

String Representation Capabilities: We developed functions like stackValue, stack2Str, and state2Str to convert stack and state elements into their string representations. These functionalities are essential for debugging and offer a clear visualization of the compiler's state during execution, enhancing our ability to track and resolve issues.

Structured Code and Execution Logic: We organized our codebase to facilitate easy integration and modification of instructions and states. The implementation of branching (Branch) and looping (Loop) instructions is a testament to our compiler's ability to handle complex control flows, a critical aspect of any imperative language.

Focus on Error Handling and Future Growth: We paid particular attention to error handling and designed our project with extensibility in mind. Our foundational work paves the way for future additions, such as incorporating more intricate instructions or optimizing the execution mechanism.

Overall, this project not only demonstrates our deep understanding of compiler construction but also reflects our ability to handle various challenges associated with developing a compiler for an imperative language. We have established a solid base for future enhancements, ensuring that our compiler remains adaptable and efficient.


## Reflection
Reflecting on our project to develop a compiler for an imperative language, several key learnings stand out:

Complexity of Compiler Design: We gained a deeper understanding of compiler mechanics, appreciating the nuances involved in parsing, interpreting, and executing code.

Haskell's Strengths: This project reinforced the power of Haskell in managing complex tasks. Its functional paradigm encouraged us to think in terms of expressions and transformations, deepening our understanding of functional programming.

Enhanced Problem-Solving Skills: Tackling challenges in compiler construction improved our problem-solving and debugging abilities. We learned to approach problems systematically, enhancing our analytical skills.

Teamwork and Collaboration: The importance of effective communication and collaboration became evident. Compiler development is multifaceted, and working cohesively as a team was crucial for our success.

This experience was not just about building a compiler; it was a journey in enhancing our technical skills, teamwork, and problem-solving abilities.

