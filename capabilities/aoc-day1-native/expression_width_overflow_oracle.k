// Expression-width overflow oracle: more than 256 distinct expression rows
// must be explicit incomplete input evidence and the driver must refuse
// before evaluation or invocation. Numeric literals are distinct intentionally;
// literal deduplication is part of the measured surface.
//~ run
//~ expect: 2145
//~ expect: PASS EXPWIDTH-OVERFLOW-001 expression-plane-overflow rows341 overflow85 loud-driver-refusal class7 no-eval no-invocation
//~ expect: PASS EXPWIDTH-WIDE-001 rows64-plus-evaluate rows131 distinct-literals1..65 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    effectfixture: {{ ENTRY }}/../effect-fixtures
    hostcap: {{ ENTRY }}
}

import aburo/driver
import aburo/lowering
import effectfixture/input_lines_13
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "expr-width-overflow") {
    effectfixture.input_lines_13:input-lines -> input-lines
    hostcap.print_int:print-int -> print-int
}

aburo/lowering:lowerexecution(source: "capture(acc) {\n    x: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.x: 1 + 2 + 3 + 4 + 5 + 6 + 7 + 8 + 9 + 10 + 11 + 12 + 13 + 14 + 15 + 16 + 17 + 18 + 19 + 20 + 21 + 22 + 23 + 24 + 25 + 26 + 27 + 28 + 29 + 30 + 31 + 32 + 33 + 34 + 35 + 36 + 37 + 38 + 39 + 40 + 41 + 42 + 43 + 44 + 45 + 46 + 47 + 48 + 49 + 50 + 51 + 52 + 53 + 54 + 55 + 56 + 57 + 58 + 59 + 60 + 61 + 62 + 63 + 64 + 65 + 66 + 67 + 68 + 69 + 70 + 71 + 72 + 73 + 74 + 75 + 76 + 77 + 78 + 79 + 80 + 81 + 82 + 83 + 84 + 85 + 86 + 87 + 88 + 89 + 90 + 91 + 92 + 93 + 94 + 95 + 96 + 97 + 98 + 99 + 100 + 101 + 102 + 103 + 104 + 105 + 106 + 107 + 108 + 109 + 110 + 111 + 112 + 113 + 114 + 115 + 116 + 117 + 118 + 119 + 120 + 121 + 122 + 123 + 124 + 125 + 126 + 127 + 128 + 129 + 130 + 131 + 132 + 133 + 134 + 135 + 136 + 137 + 138 + 139 + 140 + 141 + 142 + 143 + 144 + 145 + 146 + 147 + 148 + 149 + 150 + 151 + 152 + 153 + 154 + 155 + 156 + 157 + 158 + 159 + 160 + 161 + 162 + 163 + 164 + 165 + 166 + 167 + 168 + 169 + 170\n}\n| done n |> print-int(value: acc.x)\n", mode: 0): lx
|> aburo/driver:run(source: "capture(acc) {\n    x: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.x: 1 + 2 + 3 + 4 + 5 + 6 + 7 + 8 + 9 + 10 + 11 + 12 + 13 + 14 + 15 + 16 + 17 + 18 + 19 + 20 + 21 + 22 + 23 + 24 + 25 + 26 + 27 + 28 + 29 + 30 + 31 + 32 + 33 + 34 + 35 + 36 + 37 + 38 + 39 + 40 + 41 + 42 + 43 + 44 + 45 + 46 + 47 + 48 + 49 + 50 + 51 + 52 + 53 + 54 + 55 + 56 + 57 + 58 + 59 + 60 + 61 + 62 + 63 + 64 + 65 + 66 + 67 + 68 + 69 + 70 + 71 + 72 + 73 + 74 + 75 + 76 + 77 + 78 + 79 + 80 + 81 + 82 + 83 + 84 + 85 + 86 + 87 + 88 + 89 + 90 + 91 + 92 + 93 + 94 + 95 + 96 + 97 + 98 + 99 + 100 + 101 + 102 + 103 + 104 + 105 + 106 + 107 + 108 + 109 + 110 + 111 + 112 + 113 + 114 + 115 + 116 + 117 + 118 + 119 + 120 + 121 + 122 + 123 + 124 + 125 + 126 + 127 + 128 + 129 + 130 + 131 + 132 + 133 + 134 + 135 + 136 + 137 + 138 + 139 + 140 + 141 + 142 + 143 + 144 + 145 + 146 + 147 + 148 + 149 + 150 + 151 + 152 + 153 + 154 + 155 + 156 + 157 + 158 + 159 + 160 + 161 + 162 + 163 + 164 + 165 + 166 + 167 + 168 + 169 + 170\n}\n| done n |> print-int(value: acc.x)\n", scope: "expr-width-overflow"): r
|> if(lx.exprcount == 341 and lx.exproverflow == 85 and r.complete == 0 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 1 and r.driverfailureclasses[0] == 7 and r.invocationcount == 0)
    | then |> std/io:print.ln("PASS EXPWIDTH-OVERFLOW-001 expression-plane-overflow rows341 overflow85 loud-driver-refusal class7 no-eval no-invocation")
    | else |> std/io:print.ln("RED EXPWIDTH-OVERFLOW-001 overflow-evidence-wrong lxexprs={{ lx.exprcount:d }} lxoverflow={{ lx.exproverflow:d }} complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }}")

// Positive width control: one balanced 65-literal addition tree projects 129
// operator/literal rows, so evaluation must traverse rows beyond the old 64-row
// boundary. Balanced shape keeps recursion depth small; the measurement is row
// width, not depth. Distinct literals prevent deduplication from collapsing the
// probe below the boundary.
aburo/lowering:lowerexecution(source: "capture(acc) {\n    x: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.x: (((((((1 + 2) + 3) + (4 + 5)) + ((6 + 7) + (8 + 9))) + (((10 + 11) + (12 + 13)) + ((14 + 15) + (16 + 17)))) + ((((18 + 19) + (20 + 21)) + ((22 + 23) + (24 + 25))) + (((26 + 27) + (28 + 29)) + ((30 + 31) + (32 + 33))))) + (((((34 + 35) + (36 + 37)) + ((38 + 39) + (40 + 41))) + (((42 + 43) + (44 + 45)) + ((46 + 47) + (48 + 49)))) + ((((50 + 51) + (52 + 53)) + ((54 + 55) + (56 + 57))) + (((58 + 59) + (60 + 61)) + ((62 + 63) + (64 + 65))))))\n}\n| done n |> print-int(value: acc.x)\n", mode: 0): lx2
|> aburo/driver:run(source: "capture(acc) {\n    x: 0\n}\n\ninput-lines()\n! line l |> captured {\n    acc.x: (((((((1 + 2) + 3) + (4 + 5)) + ((6 + 7) + (8 + 9))) + (((10 + 11) + (12 + 13)) + ((14 + 15) + (16 + 17)))) + ((((18 + 19) + (20 + 21)) + ((22 + 23) + (24 + 25))) + (((26 + 27) + (28 + 29)) + ((30 + 31) + (32 + 33))))) + (((((34 + 35) + (36 + 37)) + ((38 + 39) + (40 + 41))) + (((42 + 43) + (44 + 45)) + ((46 + 47) + (48 + 49)))) + ((((50 + 51) + (52 + 53)) + ((54 + 55) + (56 + 57))) + (((58 + 59) + (60 + 61)) + ((62 + 63) + (64 + 65))))))\n}\n| done n |> print-int(value: acc.x)\n", scope: "expr-width-overflow"): r2
|> if(lx2.exprcount == 131 and lx2.exproverflow == 0 and r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS EXPWIDTH-WIDE-001 rows64-plus-evaluate rows131 distinct-literals1..65 complete-no-failure")
    | else |> std/io:print.ln("RED EXPWIDTH-WIDE-001 rows64-plus-evidence-wrong lxexprs={{ lx2.exprcount:d }} lxoverflow={{ lx2.exproverflow:d }} complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} inv={{ r2.invocationcount:d }}")
