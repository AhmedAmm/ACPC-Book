#set text(size: 10pt)
#set par(justify: true)
#set heading(numbering: "1.")

== Queue-like undo

*Problem.* We have a structure that supports `push` (apply an update) and `undo` (cancel the _newest_ update), i.e. LIFO. We want to cancel the _oldest_ update instead (FIFO), so the structure behaves like a queue.

*Trick.* Keep the updates in a stack, each tagged with a `type`: 0 for recent, 1 for already reordered. To pop the oldest:
+ If no element is of type 1, undo everything and re-push it reversed, so the oldest is on top, tagging all as type 1.
+ Undo elements until the popped type-1 count catches up with the type-0 count, which keeps the rebuild balanced.
+ Re-apply the others, then undo and drop the oldest.

*Requirement.* The updates must be *commutative*: applying them in a different order gives the same structure.

=== Complexity

Let $T$ be the cost of one `push` or `undo` of the underlying structure, and $m$ the number of updates.

- `push`: $O(T)$.
- `pop`: amortized $O(T log m)$.

*Use.* Sliding window over the updates (two pointers): `push` on the right, `pop` on the left, then query the structure.

=== Code

#raw(read("code.cpp"), lang: "cpp", block: true)