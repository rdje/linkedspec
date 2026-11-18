# Bounded monitor recovery prototype

Owner: `TYPE-REFERENCE-BOOK.1.2.23.4.45.1.0`.
Activation: `08e40f997d93e20128cf1ce22edfe531dbd3c344`.

Test two dated, small, older monitor packs. Preserve their actual input bytes,
mode and namespace throughout. The latest operational monitor remains available.
Actual source/codec/reader/wrapper inputs precede their uses; public parent-Git
index/verify metadata supplies optional byte-range and dictionary hints. Program
or dependency implementation is never inspected or executed. Raw ranges remain
opaque; their complete ordered partition preserves even an unoptimized range.

For a large range, try matching verified bytes from a Git blob already reachable
from activation. Retain exact literal fragments and COPY offsets/lengths. A pure
bounded decoder must reproduce the original range and whole file byte-for-byte,
with independent source comparison and hashes. Unsupported or nonbeneficial
matches remain verbatim. This avoids a dependency on reproducing a compressor's
old encoding; the actual encoded bytes themselves are preserved by the recipe.

Use one worker. Bound dictionary/range buffers and temporary data to repository
storage. Check host headroom before native index/verify work. Every dictionary
has a content identity and activation reachability; no missing/lazy-fetched input
may acquire credit. Corrupt literals, copies, dictionary identities and ordering
must reject. Preserve the original full channels and each refused attempt.

The prototype establishes only the two named cases and its actual resource
footprint. It provides no projection of whole-cohort, joint or future savings.
Full-copy45.1.1 follows only qualified results. Canonical final admission and any
original disposal remain45.2. Existing raw-pack/native/physical/source-origin
repair owners30/4.2/SESSION5 remain; no public/native fixture admission follows.
