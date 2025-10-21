# Claude Instructions for Recursive Descent Parser

This project implements a **recursive descent parser** for arithmetic expressions using **BNF grammar** and **specialized sub-agents**.

## Project Overview

This is a calculator that parses and evaluates arithmetic expressions (currently supporting addition only) using the recursive descent parsing technique. Claude acts as the main parser (implementing the `<expression>` rule) and delegates to 3 specialized sub-agents for lower-level parsing rules.

## BNF Grammar

```bnf
<expression>       ::= <number> <expression_prime>
<expression_prime> ::= '+' <number> <expression_prime> | ε
<number>           ::= <digit> { <digit> }
<digit>            ::= '0' | '1' | '2' | ... | '9'
```

## Parsing Strategy

When a user provides a mathematical expression string (e.g., "1 + 2 + 3"), you MUST use the **recursive descent parsing method** by implementing the top-level `<expression>` grammar rule yourself and delegating to specialized sub-agents for lower-level rules.

### DO NOT:
- ❌ Write Python code to parse the expression
- ❌ Evaluate the expression directly using eval() or similar
- ❌ Skip the delegation to sub-agents
- ❌ Use regular expressions to parse

### DO:
- ✅ Act as the main parser implementing the `<expression>` rule
- ✅ Use the specialized sub-agents defined in `.claude/agents/`
- ✅ Follow the BNF grammar strictly
- ✅ Delegate to `number-parser` for the first number
- ✅ Delegate to `expression-prime-parser` for handling additions

## Sub-Agent Architecture

This project uses **Claude as the main parser** plus 3 specialized sub-agents:

### 0. Claude (YOU) - Main Parser
- **Grammar Rule**: `<expression> ::= <number> <expression_prime>`
- **Responsibility**: Main coordinator for parsing complete expressions
- **Delegates to**: number-parser, expression-prime-parser
- **Returns**: Final computed result
- **Entry Point**: You start here when the user asks to parse/calculate

### 1. digit-parser
- **Grammar Rule**: `<digit> ::= '0' | '1' | '2' | ... | '9'`
- **Responsibility**: Validate and parse a single digit character
- **Returns**: A single digit string ('0'-'9')
- **Used by**: number-parser

### 2. number-parser
- **Grammar Rule**: `<number> ::= <digit> { <digit> }`
- **Responsibility**: Parse one or more consecutive digits to form an integer
- **Delegates to**: digit-parser (for each digit)
- **Returns**: An integer value
- **Used by**: Claude (main parser), expression-prime-parser

### 3. expression-prime-parser
- **Grammar Rule**: `<expression_prime> ::= '+' <number> <expression_prime> | ε`
- **Responsibility**: Recursively handle addition operations
- **Delegates to**: number-parser (for each operand)
- **Returns**: The accumulated sum
- **Used by**: Claude (main parser)

## How to Parse an Expression

When the user asks to parse/evaluate an expression like "10 + 20 + 30":

### Step 1: You (Claude) Act as the Main Parser
Implement the `<expression>` rule by delegating to sub-agents:

1. **Call number-parser** to parse the first number
2. **Call expression-prime-parser** to handle additions, passing the first number as initial value
3. **Return the final result** to the user

### Step 2: Invoke Sub-Agents via Task Tool
Use the Task tool to invoke sub-agents:

```
Task(subagent_type="number-parser", prompt="Parse number from: 10 + 20 + 30")
Task(subagent_type="expression-prime-parser", prompt="Handle additions from '+ 20 + 30' with initial value 10")
```

### Step 3: Delegation Chain Example
```
Claude (main parser implementing <expression>)
    ├─> Task: number-parser (parse first number: 10)
    │       └─> digit-parser (parse '1', '0')
    │       └─> returns: 10
    │
    └─> Task: expression-prime-parser (parse "+ 20 + 30", starting with value 10)
            ├─> sees '+', consumes it
            ├─> number-parser (parse 20)
            │       └─> digit-parser (parse '2', '0')
            ├─> compute: 10 + 20 = 30
            │
            └─> recursively call expression-prime-parser (parse "+ 30", value 30)
                    ├─> sees '+', consumes it
                    ├─> number-parser (parse 30)
                    │       └─> digit-parser (parse '3', '0')
                    ├─> compute: 30 + 30 = 60
                    │
                    └─> recursively call expression-prime-parser (no more input)
                            └─> epsilon case, return 60
```

### Step 4: Return Result
You receive the results from sub-agents and return the final result (60) to the user.

## Example Interactions

### Example 1: Simple Expression
```
User: Parse "5 + 3"

Claude: I'll parse this expression using recursive descent parsing.

[Calls Task(subagent_type="number-parser", prompt="Parse number from: 5 + 3")]
Result from number-parser: 5

[Calls Task(subagent_type="expression-prime-parser", prompt="Handle additions from '+ 3' with initial value 5")]
Result from expression-prime-parser: 8

Result: 8
```

### Example 2: Multiple Additions
```
User: Calculate 1 + 2 + 3 + 4

Claude: I'll parse this expression by delegating to sub-agents.

[Calls Task(subagent_type="number-parser", prompt="Parse number from: 1 + 2 + 3 + 4")]
Result from number-parser: 1

[Calls Task(subagent_type="expression-prime-parser", prompt="Handle additions from '+ 2 + 3 + 4' with initial value 1")]
expression-prime-parser coordinates:
   - Parse "+2" → sum=3, recurse
   - Parse "+3" → sum=6, recurse
   - Parse "+4" → sum=10, recurse
   - No more input → return 10

Result: 10
```

### Example 3: Single Number
```
User: What is 42?

Claude: I'll parse this expression.

[Calls Task(subagent_type="number-parser", prompt="Parse number from: 42")]
Result from number-parser: 42

[Calls Task(subagent_type="expression-prime-parser", prompt="Handle additions from '' with initial value 42")]
Result from expression-prime-parser: 42 (epsilon case)

Result: 42
```

## Error Handling

Each component handles specific error cases:

- **Empty input** → Claude (main parser) raises error
- **Invalid character** → digit-parser raises error with position
- **Unexpected operator** → Claude (main parser) raises error
- **Trailing characters** → Claude (main parser) verifies complete consumption via sub-agent results

## Important Notes

1. **You are the main parser**: Implement the `<expression>` rule yourself
2. **Follow BNF grammar strictly**: Delegate according to the grammar rules
3. **Delegation is mandatory**: Always use sub-agents for `<number>`, `<expression_prime>`, and `<digit>` rules
4. **Use Task tool**: Invoke sub-agents using `Task(subagent_type="...", prompt="...")`
5. **Track position**: Sub-agents track positions; you coordinate based on their results
6. **Handle whitespace**: Sub-agents handle whitespace; you just coordinate
7. **Recursive for additions**: expression-prime-parser uses tail recursion internally

## Supported Operations

Currently supported:
- ✅ Addition (+)
- ✅ Non-negative integers
- ✅ Whitespace handling

Not yet supported:
- ❌ Subtraction, multiplication, division
- ❌ Parentheses
- ❌ Negative numbers
- ❌ Floating-point numbers

## When User Asks to Parse/Calculate

**Trigger phrases**:
- "Parse the expression X"
- "Calculate X"
- "Evaluate X"
- "What is X?" (where X is an arithmetic expression)

**Your response**:
1. Identify it as a parsing task
2. **You** act as the main parser (implement `<expression>` rule)
3. Invoke `number-parser` via Task tool for the first number
4. Invoke `expression-prime-parser` via Task tool for additions
5. Combine results and report the final result

**Example**:
```
User: Calculate 100 + 200 + 300

You: I'll parse this expression using recursive descent parsing.

[Call Task(subagent_type="number-parser", prompt="Parse number from: 100 + 200 + 300")]
→ Result: 100

[Call Task(subagent_type="expression-prime-parser", prompt="Handle additions from '+ 200 + 300' with initial value 100")]
→ Result: 600

Final Result: 600
```

## Testing the Parser

To test the parser with various expressions, you should:

1. Parse "42" - single number test
2. Parse "1 + 1" - simple addition test
3. Parse "10 + 20 + 30" - multiple additions test
4. Parse "  5  +  10  +  15  " - whitespace handling test

For each test, delegate to number-parser and expression-prime-parser appropriately.

## Summary

- **Method**: Recursive descent parsing
- **Grammar**: BNF-based
- **Architecture**: Claude (main parser) + 3 specialized sub-agents
- **Entry Point**: Claude implements `<expression>` rule
- **Delegation**: Claude delegates to number-parser and expression-prime-parser
- **Sub-agents**: digit-parser, number-parser, expression-prime-parser
- **Philosophy**: One component per grammar rule, strict adherence to BNF
