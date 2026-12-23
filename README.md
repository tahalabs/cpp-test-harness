# Automated Test Harness for C++ Programs

CSC322 Operating Systems, Terminal Project

COMSATS University Islamabad, Department of Computer Science

| Group Member | Registration No | Class |
|---|---|---|
| Muhammad Taha | FA24-BCS-085 | BCS-5A |
| Muhammad Haris Amanat | FA24-BCS-067 | BCS-5A |
| Muhammad Ibrahim | FA24-BCS-073 | BCS-5A |

**Submitted to:** Ma'am Zahida Walayat

This is a Bash tool that checks C++ programs of students automatically. It compiles every program, runs it on ready made inputs, compares the output with the correct output, gives marks and makes a summary report of the whole class.

![Summary report](docs/summary.png)

## Contents

1. [Problem](#problem)
2. [Features](#features)
3. [Requirements](#requirements)
4. [How to Run](#how-to-run)
5. [Folder Structure](#folder-structure)
6. [How It Works](#how-it-works)
7. [Exit Codes and Verdicts](#exit-codes-and-verdicts)
8. [Sample Programs](#sample-programs)
9. [Use It for Your Own Problem](#use-it-for-your-own-problem)
10. [Settings](#settings)
11. [OS Concepts Used](#os-concepts-used)
12. [Common Problems](#common-problems)
13. [Limitations](#limitations)

## Problem

Checking lab programs by hand is slow. The teacher has to compile each file, type the same inputs again and again, and look at the output. One program with an infinite loop can also stop the whole work. This tool does all of this with one command.

## Features

- Compiles all `.cpp` files with `g++` and saves the compiler errors
- Runs every program on all test inputs
- Saves the normal output (stdout) and error output (stderr) in separate files
- Compares the output using `diff`, extra spaces and blank lines are ignored
- Stops infinite loops after 2 seconds
- Stops programs that print too much (more than 1 MB)
- Detects crashes and tells the reason, like segmentation fault
- Gives marks, a grade and a feedback file for each student
- Makes a class summary in text and CSV (opens in Excel)

## Requirements

- Linux (tested on Ubuntu 24.04), a virtual machine or WSL is also fine
- Bash
- g++

`timeout`, `diff` and `awk` are already in Ubuntu. To install g++:

```bash
sudo apt install g++
```

## How to Run

```bash
git clone https://github.com/tahalabs/cpp-test-harness.git
cd cpp-test-harness
chmod +x grade.sh
./grade.sh
```

| Command | What it does |
|---|---|
| `./grade.sh` | grades all programs in `submissions/` |
| `./grade.sh student02` | grades only `student02.cpp` |
| `./grade.sh -h` | shows help |

Every run deletes the old `results/` folder and makes a new one.

## Folder Structure

```
cpp-test-harness/
├── grade.sh              main script
├── submissions/          C++ programs of students
│   ├── student01.cpp
│   └── ...
├── tests/
│   ├── problem.txt       the question given to students
│   ├── input1.txt        input for test 1
│   ├── expected1.txt     correct output for test 1
│   └── ...
├── docs/                 diagrams and screenshots
└── results/              made by the script
    ├── summary.txt
    ├── summary.csv
    └── student01/
        ├── compile.log   compiler errors
        ├── output1.txt   what the program printed
        ├── error1.txt    what it printed on stderr
        ├── diff1.txt     difference from correct output
        └── feedback.txt  result of all tests and marks
```

## How It Works

![Architecture](docs/architecture.png)

| Function | Work |
|---|---|
| `check_setup` | checks g++, folders and test files before starting |
| `compile_program` | compiles one program, errors go to `compile.log` |
| `run_test` | runs the program on one input and decides the verdict |
| `find_grade` | changes percentage into a grade |
| `grade_student` | uses the above functions for one student and saves the marks |
| `print_summary` | prints the class table, and finds highest, lowest and average with `awk` |
| `save_csv` | writes the same data in CSV |

The most important part is this line in `run_test`:

```bash
timeout -k 1 $TIME_LIMIT "$folder/program" < "$input" > "$out" 2> "$err"
```

- `<` gives the input file to the program in place of the keyboard
- `>` saves stdout and `2>` saves stderr
- `timeout` sends SIGTERM to the program after 2 seconds
- `-k 1` sends SIGKILL after 1 more second, if the program ignored SIGTERM

This runs inside `( )`, which makes a child shell. `ulimit -f` is set in that child shell only, so the limit does not affect the main script.

Flow of one program:

![Data flow](docs/data_flow.png)

## Exit Codes and Verdicts

When a program ends, Linux gives an exit code. If a signal killed the program, the code is 128 + signal number.

| Exit code | Reason | Verdict |
|---|---|---|
| 0 | ended normally, output is same | PASS |
| 0 | ended normally, output is different | WRONG ANSWER |
| 124 | stopped by `timeout` | TIME LIMIT |
| 137 | 128 + 9 (SIGKILL) | TIME LIMIT |
| 134 | 128 + 6 (SIGABRT) | CRASH (abort) |
| 136 | 128 + 8 (SIGFPE) | CRASH (divide by zero) |
| 139 | 128 + 11 (SIGSEGV) | CRASH (segmentation fault) |
| 153 | 128 + 25 (SIGXFSZ) | OUTPUT LIMIT |
| other | program returned an error | RUNTIME ERROR |

## Sample Programs

The sample question is: read N numbers, then print their sum and max. These 8 programs are written by us with different mistakes, to show that the tool catches all of them.

| File | What is in it | Result |
|---|---|---|
| student01 | correct program | 10/10 |
| student02 | max starts from 0 and sum is `int` | 6/10, WRONG ANSWER |
| student03 | missing semicolon | 0/10, COMPILE ERROR |
| student04 | infinite loop when N is 0 | 8/10, TIME LIMIT |
| student05 | uses NULL pointer when N is 0 | 8/10, CRASH |
| student06 | prints forever | 0/10, OUTPUT LIMIT |
| student07 | correct, but with extra spaces and lines | 10/10 |
| student08 | only a comment, no code | 0/10, COMPILE ERROR |

## Use It for Your Own Problem

1. Put the C++ files in `submissions/`. The file name becomes the student name.
2. Put `input1.txt`, `input2.txt` and so on in `tests/`.
3. For every input, make `expected1.txt`, `expected2.txt` and so on.
4. Run `./grade.sh`.

The numbers must start from 1 and have no gap.

## Settings

These are at the top of `grade.sh`:

| Variable | Default | Meaning |
|---|---|---|
| `MARKS_PER_TEST` | 2 | marks of one test |
| `TIME_LIMIT` | 2 | seconds allowed for one test |
| `OUTPUT_LIMIT` | 1024 | biggest output file in KB |
| `PASS_PERCENT` | 50 | less than this is F |

Grades: A from 85%, B from 70%, C from 60%, D from 50%.

## OS Concepts Used

- **Processes:** every student program runs as a separate child process, so if it crashes the script keeps running
- **Exit status:** `$?` tells how the process ended
- **Signals:** SIGTERM, SIGKILL, SIGSEGV, SIGXFSZ
- **Resource limits:** `ulimit` and `timeout`
- **I/O redirection:** `<`, `>` and `2>`
- **Shell scripting:** functions, arrays, loops, `if` and `case`

## Common Problems

| Problem | Solution |
|---|---|
| `Permission denied` | run `chmod +x grade.sh` |
| `g++ is not installed` | run `sudo apt install g++` |
| `bad interpreter` or `\r` error | the file was saved in Windows style, run `sed -i 's/\r$//' grade.sh` |
| `input3.txt has no expected3.txt` | make the missing file in `tests/` |
| Programs do not run in a VirtualBox shared folder | copy the project in your home folder |

## Limitations

- Programs run with the same permissions as the user, so only trusted code should be tested
- There is no memory limit
- Each student can submit only one `.cpp` file
- One question is graded at a time
