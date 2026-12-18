# Test the removal of nested outlines when maxDepth decreases

Issue #3 · `master` · `92bee392dd44f8986f3fc1735c06ea995f36524b`

## Goal

Verify that changing only `maxDepth` on a mounted DebugWidget removes obsolete outlines while preserving the outlines that remain in scope. The current depth test already covers expanding from 1 to null.

## Acceptance criteria

- In `test/debug_widget_test.dart`, use the existing scene with a constant child, without remounting it between frames.
- Begin with unlimited depth and check the inner outline at (15, 50). Switch to depth 1 and verify that (10, 50) stays red while (15, 50) clears.
- Switch to depth 0 and verify that (0, 50) stays red while (10, 50) clears.
- Run the full package test suite with coverage and the example tests separately. Record the checked commit and results.

## Boundaries

Test-only change. Keep API, rendering, dependencies and version intact. No publication. A failing assertion requires investigation before changing implementation.

This is the first step of the local regression pilot. Implementation requires explicit approval of the specification commit. A separate review of the implementation commit and a human merge decision are required.
