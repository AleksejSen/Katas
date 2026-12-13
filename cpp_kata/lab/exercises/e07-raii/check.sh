#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "Compile-fail tests"
compile_fail copy_file_handle.cpp "2 a FileHandle cannot be copied"
compile_fail copy_scope_guard.cpp "4 a ScopeGuard cannot be copied"

section "Rules"
require task.hpp 5 'res_release'           "5 the deleter calls res_release"
forbid  task.hpp 6 '\b(try|catch)\b'       "6 no try/catch: RAII releases the resources"
forbid  task.hpp 8 '\b(try|catch)\b'       "8 no try/catch: the Transaction rolls back"
require task.hpp 8 'Transaction'           "8 add_all uses a Transaction"

finish
