# Windows Build & Test Guide for Ex5 Compiler

## Prerequisites

1. **Java JDK** (version 8 or higher)
   - Verify: `java -version` and `javac -version`

2. **JFlex** (lexer generator)
   - Verify: `jflex --version`
   - Install from: https://jflex.de/download.html
   - Add to PATH

3. **SPIM** (MIPS simulator) - Optional but recommended for testing
   - Download from: http://spimsimulator.sourceforge.net/
   - Or use QtSpim (GUI version)

## Quick Start

### Option 1: Using build.bat (Easiest on Windows)

```batch
cd c:\Users\kotz9\OneDrive\Desktop\school\current\compliation\hw\ex5persona
build.bat
```

This will:
1. Clean old files
2. Generate Lexer.java with JFlex
3. Generate Parser.java with CUP
4. Compile all Java files
5. Create COMPILER.jar

### Option 2: Manual Compilation

```batch
REM 1. Generate Lexer
jflex -d src jflex\LEX_FILE.lex

REM 2. Generate Parser
java -jar external_jars\java-cup-11b.jar -nowarn -parser Parser -symbols TokenNames -destdir src cup\CUP_FILE.cup

REM 3. Compile (create bin directory first)
mkdir bin
javac -cp external_jars\java-cup-11b-runtime.jar -d bin src\*.java src\ast\*.java src\ir\*.java src\regalloc\*.java src\mips\*.java src\types\*.java src\symboltable\*.java src\cfg\*.java src\temp\*.java

REM 4. Create JAR
jar cfm COMPILER manifest\MANIFEST.MF -C bin .
```

## Testing

### Test 1: Simple Addition (Included)

```batch
java -jar COMPILER input\Input.txt output\Output.s
```

Should create `output\Output.s` with MIPS assembly code.

### Test 2: Using Self-Check Tests

```batch
REM Test on TEST_18 (simple function)
java -jar COMPILER ..\self-check-ex5\tests\TEST_18.txt test18_output.s

REM Test on TEST_13 (overflow/saturation)
java -jar COMPILER ..\self-check-ex5\tests\TEST_13_Overflow.txt test13_output.s
```

### Test 3: Run MIPS in SPIM (if installed)

```batch
spim -file output\Output.s
```

Or use QtSpim GUI to load and run the .s file.

## Expected Output

### Compilation Success
```
[Person A] IR Generation: X commands
[Person B] Register Allocation: SUCCESS
[Person C] MIPS Generation: SUCCESS
Compilation complete: output\Output.s
```

### Register Allocation Failure
```
[Person A] IR Generation: X commands
[Person B] Register Allocation: FAILED (too many live temporaries)
```

Output file will contain: `Register Allocation Failed`

### Sample MIPS Output

For the simple addition test (5 + 10):

```assembly
.data
msg_div_zero: .asciiz "Illegal Division By Zero"
msg_null_ptr: .asciiz "Invalid Pointer Dereference"
msg_bounds: .asciiz "Access Violation"

.text
.globl main

main:
    # Temp_X := 5
    li $t0, 5

    # Temp_Y := 10
    li $t1, 10

    # Temp_Z := Temp_X + Temp_Y (saturated add)
    add $t0, $t0, $t1
    li $at, 32767
    bgt $t0, $at, saturate_add_max_0
    ...

    # PrintInt(Temp_Z)
    move $a0, $t0
    li $v0, 1
    syscall
    ...
```

## Troubleshooting

### Issue: "jflex: command not found"
- **Solution**: Install JFlex and add to PATH, or download jflex.jar and use:
  ```batch
  java -jar path\to\jflex-full-1.8.2.jar -d src jflex\LEX_FILE.lex
  ```

### Issue: Compilation errors in regalloc or mips packages
- **Solution**: Make sure all three persons' code is copied:
  - `src\ir\` - Person A's IR commands
  - `src\ast\` - Person A's AST extensions
  - `src\regalloc\` - Person B's register allocator
  - `src\mips\` - Person C's MIPS generator

### Issue: "Cannot find symbol: getCommands()"
- **Solution**: Make sure `Ir.java` has the `getCommands()` method added (Person B's modification)

### Issue: MIPS output looks wrong
- **Check**:
  1. IR generation completed successfully
  2. Register allocation succeeded
  3. No exceptions during MIPS translation
  4. Output file ends with error handlers

## Project Structure

```
ex5persona/
├── src/
│   ├── Main.java           # Compiler entry point
│   ├── ast/                # Person A: AST nodes with irMe()
│   ├── ir/                 # Person A: IR commands
│   ├── regalloc/           # Person B: Register allocation
│   ├── mips/               # Person C: MIPS generation
│   ├── types/              # Type system
│   ├── symboltable/        # Symbol table
│   ├── cfg/                # Control flow graph
│   └── temp/               # Temporary variables
├── jflex/                  # Lexer specification
├── cup/                    # Parser specification
├── external_jars/          # CUP runtime jars
├── manifest/               # JAR manifest
├── input/                  # Test inputs
├── output/                 # Generated MIPS files
├── bin/                    # Compiled .class files
├── build.bat               # Windows build script
├── Makefile                # Unix/Linux build script
└── COMPILER                # Final JAR executable

```

## Testing Workflow

1. **Write/Copy L Program**
   ```batch
   copy ..\self-check-ex5\tests\TEST_XX.txt input\test.txt
   ```

2. **Compile L → MIPS**
   ```batch
   java -jar COMPILER input\test.txt output\test.s
   ```

3. **Check Output**
   - If success: `output\test.s` contains MIPS assembly
   - If register allocation failed: file contains "Register Allocation Failed"

4. **Run in SPIM** (optional)
   ```batch
   spim -file output\test.s
   ```

5. **Compare with Expected**
   ```batch
   fc output\test.s ..\self-check-ex5\expected_output\TEST_XX_Expected_Output.txt
   ```

## Manual Testing Examples

### Test saturation arithmetic:
```L
void main() {
    int x := 32767;
    int y := 1;
    int z := x + y;  // Should saturate to 32767
    PrintInt(z);
}
```

Expected SPIM output: `32767`

### Test array operations:
```L
void main() {
    int[] arr := new int[5];
    arr[2] := 42;
    PrintInt(arr[2]);
}
```

Expected SPIM output: `42`

### Test strings:
```L
void main() {
    string s1 := "Hello";
    string s2 := "World";
    string s3 := s1 + s2;
    PrintString(s3);
}
```

Expected SPIM output: `HelloWorld`

## Next Steps

- Test all 26 self-check tests
- Fix any issues found
- Document any limitations
- Prepare for submission

## Support Files

- **Build script**: `build.bat`
- **Makefile**: `Makefile` (for Linux/Mac or Windows with make)
- **Documentation**: All `*.md` files in ex5persona and parent ex5 directory

