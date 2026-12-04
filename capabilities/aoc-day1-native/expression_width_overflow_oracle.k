// Expression-width oracle for the 512-row plane. The overflow source is
// constructed with exactly 513 logical expression rows: 256 distinct literal
// leaves, 255 addition operators, the capture-seed row, and the print-argument
// capture leaf. Distinct spellings prevent literal interning from reducing row
// pressure. The positive source is constructed with 321 rows (160 distinct
// leaves, 159 operators, seed, print leaf), beyond the old 256-row plane and
// inside the widened one. These are driver-surface measurements: class 7 is
// the execution-input completeness refusal; the capacity run must invoke and
// print 12880.
//~ run
//~ expect: 12880
//~ expect: PASS EXPWIDTH-OVERFLOW-001 expression-plane-overflow rows513 loud-driver-refusal class7 no-eval no-invocation
//~ expect: PASS EXPWIDTH-WIDE-001 rows256-plus-evaluate rows321 distinct-literals1..160 complete-no-failure

std/compiler:paths {
    aburo: {{ ENTRY }}/../../src
    p1cap: {{ ENTRY }}/../aoc-day25-native
    hostcap: {{ ENTRY }}
}

import aburo/driver
import p1cap/row_col_part1
import hostcap/print_int
import std/runtime
import std/io

std/runtime:register(scope: "expr-width-overflow") {
    p1cap.row_col_part1:row-col-part1 -> row-col-part1
    hostcap.print_int:print-int -> print-int
}

tor overflow-source { } -> string
overflow-source -> "capture(acc) {\n    x: 0\n}\n\nrow-col-part1()\n! cell v |> captured {\n    acc.x: ((((((((1 + 2) + (3 + 4)) + ((5 + 6) + (7 + 8))) + (((9 + 10) + (11 + 12)) + ((13 + 14) + (15 + 16)))) + ((((17 + 18) + (19 + 20)) + ((21 + 22) + (23 + 24))) + (((25 + 26) + (27 + 28)) + ((29 + 30) + (31 + 32))))) + (((((33 + 34) + (35 + 36)) + ((37 + 38) + (39 + 40))) + (((41 + 42) + (43 + 44)) + ((45 + 46) + (47 + 48)))) + ((((49 + 50) + (51 + 52)) + ((53 + 54) + (55 + 56))) + (((57 + 58) + (59 + 60)) + ((61 + 62) + (63 + 64)))))) + ((((((65 + 66) + (67 + 68)) + ((69 + 70) + (71 + 72))) + (((73 + 74) + (75 + 76)) + ((77 + 78) + (79 + 80)))) + ((((81 + 82) + (83 + 84)) + ((85 + 86) + (87 + 88))) + (((89 + 90) + (91 + 92)) + ((93 + 94) + (95 + 96))))) + (((((97 + 98) + (99 + 100)) + ((101 + 102) + (103 + 104))) + (((105 + 106) + (107 + 108)) + ((109 + 110) + (111 + 112)))) + ((((113 + 114) + (115 + 116)) + ((117 + 118) + (119 + 120))) + (((121 + 122) + (123 + 124)) + ((125 + 126) + (127 + 128))))))) + (((((((129 + 130) + (131 + 132)) + ((133 + 134) + (135 + 136))) + (((137 + 138) + (139 + 140)) + ((141 + 142) + (143 + 144)))) + ((((145 + 146) + (147 + 148)) + ((149 + 150) + (151 + 152))) + (((153 + 154) + (155 + 156)) + ((157 + 158) + (159 + 160))))) + (((((161 + 162) + (163 + 164)) + ((165 + 166) + (167 + 168))) + (((169 + 170) + (171 + 172)) + ((173 + 174) + (175 + 176)))) + ((((177 + 178) + (179 + 180)) + ((181 + 182) + (183 + 184))) + (((185 + 186) + (187 + 188)) + ((189 + 190) + (191 + 192)))))) + ((((((193 + 194) + (195 + 196)) + ((197 + 198) + (199 + 200))) + (((201 + 202) + (203 + 204)) + ((205 + 206) + (207 + 208)))) + ((((209 + 210) + (211 + 212)) + ((213 + 214) + (215 + 216))) + (((217 + 218) + (219 + 220)) + ((221 + 222) + (223 + 224))))) + (((((225 + 226) + (227 + 228)) + ((229 + 230) + (231 + 232))) + (((233 + 234) + (235 + 236)) + ((237 + 238) + (239 + 240)))) + ((((241 + 242) + (243 + 244)) + ((245 + 246) + (247 + 248))) + (((249 + 250) + (251 + 252)) + ((253 + 254) + (255 + 256))))))))\n}\n| done n |> print-int(value: acc.x)\n"

tor wide-source { } -> string
wide-source -> "capture(acc) {\n    x: 0\n}\n\nrow-col-part1()\n! cell v |> captured {\n    acc.x: ((((((((1 + 2) + 3) + (4 + 5)) + (((6 + 7) + 8) + (9 + 10))) + ((((11 + 12) + 13) + (14 + 15)) + (((16 + 17) + 18) + (19 + 20)))) + (((((21 + 22) + 23) + (24 + 25)) + (((26 + 27) + 28) + (29 + 30))) + ((((31 + 32) + 33) + (34 + 35)) + (((36 + 37) + 38) + (39 + 40))))) + ((((((41 + 42) + 43) + (44 + 45)) + (((46 + 47) + 48) + (49 + 50))) + ((((51 + 52) + 53) + (54 + 55)) + (((56 + 57) + 58) + (59 + 60)))) + (((((61 + 62) + 63) + (64 + 65)) + (((66 + 67) + 68) + (69 + 70))) + ((((71 + 72) + 73) + (74 + 75)) + (((76 + 77) + 78) + (79 + 80)))))) + (((((((81 + 82) + 83) + (84 + 85)) + (((86 + 87) + 88) + (89 + 90))) + ((((91 + 92) + 93) + (94 + 95)) + (((96 + 97) + 98) + (99 + 100)))) + (((((101 + 102) + 103) + (104 + 105)) + (((106 + 107) + 108) + (109 + 110))) + ((((111 + 112) + 113) + (114 + 115)) + (((116 + 117) + 118) + (119 + 120))))) + ((((((121 + 122) + 123) + (124 + 125)) + (((126 + 127) + 128) + (129 + 130))) + ((((131 + 132) + 133) + (134 + 135)) + (((136 + 137) + 138) + (139 + 140)))) + (((((141 + 142) + 143) + (144 + 145)) + (((146 + 147) + 148) + (149 + 150))) + ((((151 + 152) + 153) + (154 + 155)) + (((156 + 157) + 158) + (159 + 160)))))))\n}\n| done n |> print-int(value: acc.x)\n"

overflow-source(): osrc
|> aburo/driver:run(source: osrc, scope: "expr-width-overflow"): r
|> if(r.complete == 0 and r.parseverdict == 0 and r.evalfailurecount == 0 and r.driverfailurecount == 1 and r.driverfailureclasses[0] == 7 and r.invocationcount == 0)
    | then |> std/io:print.ln("PASS EXPWIDTH-OVERFLOW-001 expression-plane-overflow rows513 loud-driver-refusal class7 no-eval no-invocation")
    | else |> std/io:print.ln("RED EXPWIDTH-OVERFLOW-001 overflow-evidence-wrong complete={{ r.complete:d }} parse={{ r.parseverdict:d }} evalf={{ r.evalfailurecount:d }} driverf={{ r.driverfailurecount:d }} driverc0={{ r.driverfailureclasses[0]:d }} inv={{ r.invocationcount:d }}")

wide-source(): wsrc
|> aburo/driver:run(source: wsrc, scope: "expr-width-overflow"): r2
|> if(r2.complete == 1 and r2.parseverdict == 0 and r2.evalfailurecount == 0 and r2.driverfailurecount == 0)
    | then |> std/io:print.ln("PASS EXPWIDTH-WIDE-001 rows256-plus-evaluate rows321 distinct-literals1..160 complete-no-failure")
    | else |> std/io:print.ln("RED EXPWIDTH-WIDE-001 rows256-plus-evidence-wrong complete={{ r2.complete:d }} parse={{ r2.parseverdict:d }} evalf={{ r2.evalfailurecount:d }} evalc0={{ r2.evalfailureclasses[0]:d }} driverf={{ r2.driverfailurecount:d }} inv={{ r2.invocationcount:d }}")
