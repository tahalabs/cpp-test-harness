#!/bin/bash
# Automated Test Harness for C++ Programs
# CSC322 Operating Systems, Terminal Project
# Group: Muhammad Taha (FA24-BCS-085), Muhammad Haris Amanat (FA24-BCS-067)
# Class: BCS-5A

# ---------- Settings ----------
SUBMIT_DIR="submissions"
TEST_DIR="tests"
RESULT_DIR="results"
MARKS_PER_TEST=2
TIME_LIMIT=2          # seconds
OUTPUT_LIMIT=1024     # KB
PASS_PERCENT=50

# ---------- Colors ----------
RED=$'\e[31m'
GREEN=$'\e[32m'
YELLOW=$'\e[33m'
BOLD=$'\e[1m'
RESET=$'\e[0m'

# arrays for the final summary, one entry for each student
names=()
passed_list=()
scores=()
grades=()
remarks=()

show_help() {
    echo "Usage: ./grade.sh [student name]"
    echo
    echo "  ./grade.sh              grade all programs in $SUBMIT_DIR/"
    echo "  ./grade.sh student02    grade only student02.cpp"
    echo "  ./grade.sh -h           show this help"
}

stop_with_error() {
    echo "${RED}Error: $1${RESET}" >&2
    exit 1
}

# check that everything we need is there before starting
check_setup() {
    command -v g++ > /dev/null || stop_with_error "g++ is not installed. Run: sudo apt install g++"
    [ -d "$SUBMIT_DIR" ] || stop_with_error "folder '$SUBMIT_DIR' not found"
    [ -d "$TEST_DIR" ] || stop_with_error "folder '$TEST_DIR' not found"

    # count input1.txt, input2.txt ... until one is missing
    TOTAL_TESTS=0
    while [ -f "$TEST_DIR/input$((TOTAL_TESTS + 1)).txt" ]; do
        TOTAL_TESTS=$((TOTAL_TESTS + 1))
        [ -f "$TEST_DIR/expected$TOTAL_TESTS.txt" ] ||
            stop_with_error "input$TOTAL_TESTS.txt has no expected$TOTAL_TESTS.txt"
    done
    [ $TOTAL_TESTS -gt 0 ] || stop_with_error "no test files in '$TEST_DIR'"

    TOTAL_MARKS=$((TOTAL_TESTS * MARKS_PER_TEST))
}

# compile one program, errors go to compile.log
compile_program() {
    g++ -std=c++17 "$1" -o "$2/program" 2> "$2/compile.log"
}

# run the program on one input and set the variable 'verdict'
run_test() {
    local folder=$1
    local number=$2
    local input="$TEST_DIR/input$number.txt"
    local expected="$TEST_DIR/expected$number.txt"
    local out="$folder/output$number.txt"
    local err="$folder/error$number.txt"

    # ( ) makes a child shell, so the limit is only for this program
    (
        ulimit -f $OUTPUT_LIMIT
        timeout -k 1 $TIME_LIMIT "$folder/program" < "$input" > "$out" 2> "$err"
    ) 2> /dev/null
    local code=$?

    # exit code tells how the program ended
    # code above 128 means a signal killed it (128 + signal number)
    case $code in
        0)
            if diff -bB "$expected" "$out" > "$folder/diff$number.txt"; then
                verdict="PASS"
            else
                verdict="WRONG ANSWER"
            fi ;;
        124 | 137) verdict="TIME LIMIT" ;;
        134) verdict="CRASH (abort)" ;;
        136) verdict="CRASH (divide by zero)" ;;
        139) verdict="CRASH (segmentation fault)" ;;
        153) verdict="OUTPUT LIMIT" ;;
        *)   verdict="RUNTIME ERROR (exit code $code)" ;;
    esac
}

find_grade() {
    local percent=$1
    if   [ "$percent" -ge 85 ]; then grade="A"
    elif [ "$percent" -ge 70 ]; then grade="B"
    elif [ "$percent" -ge 60 ]; then grade="C"
    elif [ "$percent" -ge $PASS_PERCENT ]; then grade="D"
    else grade="F"
    fi
}

# compile, run all tests and give marks to one student
grade_student() {
    local file=$1
    local name
    name=$(basename "$file" .cpp)
    local folder="$RESULT_DIR/$name"
    local passed=0
    local remark="All tests passed"

    mkdir -p "$folder"
    echo "${BOLD}$name${RESET}"

    if compile_program "$file" "$folder"; then
        for ((i = 1; i <= TOTAL_TESTS; i++)); do
            run_test "$folder" "$i"

            if [ "$verdict" = "PASS" ]; then
                passed=$((passed + 1))
                echo "   Test $i: ${GREEN}$verdict${RESET}"
            else
                # keep the first problem as the remark
                [ "$remark" = "All tests passed" ] && remark="Test $i: $verdict"
                echo "   Test $i: ${RED}$verdict${RESET}"
            fi
            echo "Test $i: $verdict" >> "$folder/feedback.txt"
        done
    else
        remark="COMPILE ERROR"
        echo "   ${YELLOW}COMPILE ERROR${RESET} (see $folder/compile.log)"
        echo "COMPILE ERROR" >> "$folder/feedback.txt"
        cat "$folder/compile.log" >> "$folder/feedback.txt"
    fi

    local score=$((passed * MARKS_PER_TEST))
    find_grade $((score * 100 / TOTAL_MARKS))
    echo "   Score: $score/$TOTAL_MARKS"
    echo "Score: $score/$TOTAL_MARKS   Grade: $grade" >> "$folder/feedback.txt"

    names+=("$name")
    passed_list+=("$passed/$TOTAL_TESTS")
    scores+=("$score")
    grades+=("$grade")
    remarks+=("$remark")
}

# table of all students plus class statistics
print_summary() {
    local line="----------------------------------------------------------------------"
    echo "GRADING SUMMARY REPORT"
    echo "Date: $(date '+%d %B %Y, %I:%M %p')"
    echo "$line"
    printf "%-12s %-8s %-8s %-7s %s\n" "Student" "Passed" "Score" "Grade" "Remarks"
    echo "$line"
    for ((i = 0; i < ${#names[@]}; i++)); do
        printf "%-12s %-8s %-8s %-7s %s\n" "${names[i]}" "${passed_list[i]}" \
            "${scores[i]}/$TOTAL_MARKS" "${grades[i]}" "${remarks[i]}"
    done
    echo "$line"

    printf "%s\n" "${scores[@]}" | awk -v total=$TOTAL_MARKS -v pass=$PASS_PERCENT '
        NR == 1 { min = $1; max = $1 }
        {
            sum += $1
            if ($1 < min) min = $1
            if ($1 > max) max = $1
            if ($1 * 100 / total >= pass) ok++
        }
        END {
            printf "Students: %d   Pass: %d   Fail: %d\n", NR, ok, NR - ok
            printf "Highest: %d   Lowest: %d   Average: %.2f\n", max, min, sum / NR
        }'
}

# same data in CSV, so it can be opened in Excel
save_csv() {
    echo "Student,Passed,Score,Total,Grade,Remarks"
    for ((i = 0; i < ${#names[@]}; i++)); do
        echo "${names[i]},${passed_list[i]%/*},${scores[i]},$TOTAL_MARKS,${grades[i]},${remarks[i]}"
    done
}

# ---------- Main ----------
cd "$(dirname "$0")" || exit 1

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    show_help
    exit 0
fi

check_setup

if [ -n "$1" ]; then
    files=("$SUBMIT_DIR/${1%.cpp}.cpp")
    [ -f "${files[0]}" ] || stop_with_error "${files[0]} not found"
else
    files=("$SUBMIT_DIR"/*.cpp)
    [ -f "${files[0]}" ] || stop_with_error "no .cpp files in '$SUBMIT_DIR'"
fi

rm -rf "$RESULT_DIR"
mkdir -p "$RESULT_DIR"

echo "Programs: ${#files[@]}   Tests: $TOTAL_TESTS   Total marks: $TOTAL_MARKS"
echo
for file in "${files[@]}"; do
    grade_student "$file"
done

echo
print_summary | tee "$RESULT_DIR/summary.txt"
save_csv > "$RESULT_DIR/summary.csv"
echo
echo "Saved in $RESULT_DIR/summary.txt and $RESULT_DIR/summary.csv"
