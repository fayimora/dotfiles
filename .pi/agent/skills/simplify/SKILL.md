---
name: simplify
description: Simplify working code by deleting concepts, state, indirection, and work while keeping behavior identical. Use after building a feature or fix, or as review guidance on complexity.
---

# Simplify

Every edit is **lossless**: features, public interfaces, error behavior, and
lifecycle guarantees survive. Removing a capability is the user's call, so
suggest it instead. Prefer explicit code to fewer lines.

1. **Scope.** Default to the branch's changes plus uncommitted work. Run the
   tests and typechecks that cover it. Read the current files and their callers
   fresh, even on a repeat pass.

2. **Find cuts.** Ask: how would we delete 40 to 50% of this with the exact same
   behavior? Then look for:
   - dead code, unused options, and wrappers that hide no complexity
   - state that can be derived or is stored twice
   - code the repo, framework, or standard library already provides
   - parameter sprawl and leaky interfaces
   - guards against cases that types or an earlier boundary rule out
   - repeated work on hot paths
   - nesting, naming, and comments that obscure the logic

   For a large scope, split these across parallel read-only subagents.

3. **Challenge each cut** against real callers and tests, using one fresh
   subagent for a large scope. Drop it if it is cosmetic or moves the complexity
   elsewhere. If you can't prove it lossless, report it instead of applying it.
   Zero cuts is a good result.

4. **Apply** in small batches, rerunning the checks after each. In a review-only
   task, report the cuts instead.

5. **Report** what is gone, what you couldn't verify, and what needs the user's
   decision.
