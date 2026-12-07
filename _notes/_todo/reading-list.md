# Reading list: design docs inside the Go tree

HACKING.md-style material to read *before* the code. Paths are relative to
the repo root, and `:N` is the line where the essay starts (at go1.27.4).
Tick an item when it's read, and link the note it produced.

Go keeps most design writing in comment blocks at the top of a file, not in
separate files. To find more, look for long `//` blocks that sit before any code.

## 1. Markdown docs in `src/`

- [x] `src/runtime/HACKING.md`: runtime rules: g/m/p, `systemstack`, nosplit, write barriers
- [ ] `src/cmd/compile/README.md`: **start here for the compiler**; all its phases, from parsing to machine code
- [ ] `src/cmd/compile/abi-internal.md`: register calling convention (long)
- [ ] `src/cmd/compile/internal/ssa/README.md`: the SSA form: values, blocks, passes, rewrite rules
- [ ] `src/cmd/compile/internal/types2/README.md`: the type checker
- [ ] `src/cmd/compile/internal/noder/README.md`: unified IR, source → compiler IR
- [ ] `src/internal/trace/tracev2/EXPERIMENTS.md`: execution tracer format experiments
- [ ] `src/math/big/calibrate.md`: how algorithm thresholds are tuned

## 2. Design essays at the top of files (runtime)

- [ ] `src/runtime/proc.go:25`: **goroutine scheduler**: G/M/P, then worker parking and spinning
- [ ] `src/runtime/mgc.go:5`: **garbage collector**: algorithm, phases, sweeping
- [ ] `src/runtime/mbarrier.go:24`: hybrid Yuasa/Dijkstra write barrier, and why it's correct
- [ ] `src/runtime/malloc.go:10`: allocator: mcache → mcentral → mheap
- [ ] `src/runtime/mpagealloc.go:5`: page allocator (radix tree of summaries)
- [ ] `src/runtime/mgcscavenge.go:5`: returning memory to the OS
- [ ] `src/runtime/mgcstack.go:9`: how the GC scans goroutine stacks
- [ ] `src/runtime/mgcpacer.go:88`: GC pacer (links to the design proposal)
- [ ] `src/runtime/mbitmap.go:5`: heap and type bitmaps
- [ ] `src/runtime/stack.go:567`: stack frame layout (ASCII diagram)
- [ ] `src/runtime/preempt.go:5`: preemption, cooperative and async
- [ ] `src/runtime/cgocall.go:5`: cgo calls and callbacks
- [ ] `src/runtime/sema.go:5`: semaphores (basis of `sync.Mutex`)
- [ ] `src/runtime/time.go:52`: timers
- [ ] `src/runtime/trace.go:5`: execution tracer internals
- [ ] `src/runtime/arena.go:5`: user arenas
- [ ] `src/internal/runtime/maps/map.go:16`: **built-in map**: the Swiss table design
- [ ] `src/internal/runtime/gc/sizeclasses.go:6`: size-class table and the waste in each

## 3. Design essays in the compiler, linker and assembler

- [ ] `src/cmd/compile/internal/escape/escape.go:21`: **escape analysis**: heap vs stack
- [ ] `src/cmd/compile/internal/slice/slice.go:7`: allocating slices on the stack
- [ ] `src/cmd/compile/internal/ssa/regalloc.go:27`: register allocation and spilling
- [ ] `src/cmd/compile/internal/ssa/magic.go:21`: division by a constant via multiplication
- [ ] `src/cmd/compile/internal/typecheck/iexport.go:5`: export data format
- [ ] `src/cmd/compile/internal/liveness/plive.go:42`: liveness analysis
- [ ] `src/cmd/compile/internal/devirtualize/pgo.go:55`: PGO devirtualization
- [ ] `src/cmd/compile/doc.go`: compiler flags, `//go:` and `//line` directives
- [ ] `src/cmd/internal/obj/link.go:48`: the assembler's instruction model (`Addr`, `Prog`)
- [ ] `src/cmd/link/internal/ld/deadcode.go:402`: how the linker removes dead code

## 4. Plain READMEs (no `.md`)

- [ ] `src/cmd/compile/internal/ssa/_gen/README`: writing and regenerating SSA rewrite rules
- [ ] `src/runtime/race/README`: how the race detector is built in
- [ ] `src/cmd/dist/README`: how the toolchain bootstraps itself
- [ ] `src/cmd/go/internal/modindex/index_format.txt`: module index file format
- [ ] `src/database/sql/doc.txt`: design goals of `database/sql`

## 5. Outside `src/`: the `doc/` folder

- [ ] `doc/go_mem.html`: **the memory model**; read before `sync/` or `runtime/chan.go`
- [ ] `doc/asm.html`: Go assembler syntax, needed for `runtime/*.s`
- [ ] `doc/godebug.md`: every `GODEBUG` setting
- [ ] `doc/go_spec.html`: the language spec

## Beyond the tree

- [ ] Design proposals: https://github.com/golang/proposal/tree/master/design
