#set text(size: 10pt)
#set par(justify: true)

== Trie

A Trie (also called a prefix tree) is a tree-based data structure used to store and efficiently retrieve strings. Each node represents a character, and each path from the root represents a prefix of one or more stored strings. It supports efficient insertion, searching, and prefix queries in \(O(L)\), where \(L\) is the length of the string.

Integer Trie (Binary Trie):

An Integer Trie is a variation of the Trie designed to store integers in their binary representation instead of characters. Each number is represented by a path of bits (0 or 1), starting from the most significant bit. It is particularly useful for XOR-related problems, allowing efficient maximum or minimum XOR queries, insertion, and deletion in \(O(B)\), where \(B\) is the number of bits used to represent the integers.

=== XOR threshold queries

Store a multiset of fixed-width nonnegative integers with counts at each trie node. A bitwise walk counts stored values `x` for which `(x XOR y) < k` in $O(B)$: when bit `i` of `k` is 1, add the subtree whose XOR bit is 0, then continue into the XOR-1 branch; when it is 0, only the XOR-0 branch can remain valid. Counts support duplicates and deletion.

*Use it for:* count pairs with XOR below a threshold, maintain a sliding multiset while counting XOR pairs, and answer maximum-XOR queries over changing values. For a nonnegative threshold `k`, `countLess(y, k + 1)` gives a count for `<= k` if `k + 1` is representable.

#raw(read("code2.cpp"), lang: "cpp", block: true)

#raw(read("code.cpp"), lang: "cpp", block: true)
