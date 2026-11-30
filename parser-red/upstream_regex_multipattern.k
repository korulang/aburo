// Upstream std/regex red probe copied in shape from Koru regression
// 640_016_scan_multi_pattern_pinned. Aburo's terminal layer needs
// leftmost-across-patterns scanning; this desired-positive probe stays red
// until that upstream surface exists.
//~ run
//~ expect: done

import std/io
import std/regex

std/regex:scan(input: "a12")
! `[a-z]+` w |> std/io:print.ln("w={{ w:s }}")
! `[0-9]+` n |> std/io:print.ln("n={{ n:s }}")
| done |> std/io:print.ln("done")
