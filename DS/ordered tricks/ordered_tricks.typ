== Ordered Multisets and Disjoint Intervals

=== Two multisets for a running median

Maintain `low` and `high` so every value in `low` is at most every value in `high`, and `low` has either the same number of elements as `high` or one extra. Then `max(low)` is the lower median. Insertions and deletions take $O(log n)$; reading the lower median is $O(1)$.

*Use it for:* online medians, sliding-window medians, and maintaining the two middle values when the set changes. Erase by iterator so only one duplicate is removed.

=== Disjoint interval set

Store maximal, non-overlapping inclusive intervals in a `map` keyed by the left endpoint. Insert an interval by merging every overlap; erase a range by removing intersecting intervals and reinserting any leftover pieces.

*Use it for:* tracking free/occupied ranges, merging connected integer ranges, and “next unprocessed position” tasks. If intervals merge when adjacent, take care with endpoint overflow.

=== Template

#raw(read("code.cpp"), lang: "cpp", block: true)
