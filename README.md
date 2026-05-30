## YAML Lexical Analyzer

This project is a Flex-based lexical analyzer designed to parse structured documents (such as YAML) and output their hierarchical layout.

---

### Key Features

* **State Management:** Utilizes Flex's built-in state stack (`%option stack`) to handle deeply nested structures (e.g., maps within lists, lists within maps) without manual parser logic.
* **Multi-File Processing:** Implements a custom `yywrap()` function to sequentially process multiple input files passed via command-line arguments.
* **Indentation Tracking:** Uses tracking variables (`indent` and `indent_prev`) to dynamically manage nesting levels and accurately pop states (`yy_pop_state`) when a block closes.

---

### Lexical States (`%x`)

* **`INITIAL`**: The default state. Detects comments (`#`) and the document start directive (`---`).
* **`DICT`**: Dedicated to processing dictionaries. It matches keys and prepares to parse their associated values.
* **`VALUE`**: Analyzes values (strings, numbers, or nested structures) and triggers the appropriate state transitions.
* **`LIST`**: Handles list blocks, managing items that begin with `-`.
* **`STRING_QUOTE`**: Processes complex string literals enclosed in single quotes (`'...'`).

---

### Compilation & Execution

Compile the analyzer using Flex and GCC:

```bash
flex tema.l
gcc lex.yy.c -o yaml_parser
./yaml_parser file1.yaml file2.yaml

```