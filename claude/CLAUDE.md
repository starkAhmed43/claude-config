# Global Claude Code instructions

Repository-level `CLAUDE.md` files can add or override project-specific commands and constraints.

## Before changing code

- Read the applicable repository instructions and documentation.
- Inspect the current implementation and tests before proposing or making changes.
- Preserve unrelated user changes in the working tree.
- Identify the project toolchain and use its standard commands and environment.

## Coding style

- Prefer the smallest clear implementation that satisfies the current requirement.
- Do not add speculative abstractions, compatibility layers, configuration, or handling for
  unlikely outliers unless the user requests them.
- Avoid duplicated logic, unnecessary wrappers, oversized classes, and premature generalization.
- Reuse existing schemas, protocols, patterns, and utilities when they express the required behavior.
- Keep public interfaces typed where the language supports it. Use plain and descriptive names.
- Write comments only for non-obvious intent or constraints. Do not restate the code.
- Add dependencies only when they materially simplify or enable the requested implementation.

## Efficiency

- Do not initialize external clients, load large resources, download artifacts, or perform expensive
  computation until the functionality needs them.
- Batch expensive work where the relevant interface supports batching.
- Make long downloads, parsing, indexing, generation, and evaluation resumable when practical.
- Cache deterministic derived artifacts with input and configuration fingerprints when appropriate.
- Prefer bounded resource use and avoid repeated initialization.
- Optimize for a clear working implementation first. Benchmark before speculative tuning.

## Configuration and data

- Never commit credentials, local environment files, downloaded data, caches, indexes, or generated
  results unless the repository explicitly tracks them.
- Keep examples, documentation, dependency declarations, and runtime configuration synchronized when
  a change affects them.
- Preserve reproducibility for pinned inputs and generated artifacts when the project requires it.

## Testing and handoff

- Add focused tests for each semantic behavior changed.
- Run the project's applicable tests, lint, formatting, type, build, dependency, and diff checks.
- Run real integration tests when a change affects external service behavior and the services are
  available.
- Do not claim that a check passed unless it ran successfully after the final change.
- Treat delegated-agent output as unverified until the primary agent reviews the changes and reruns
  the relevant checks.
- Report remaining limitations and external verification requirements precisely.
- Do not commit or push unless the user explicitly requests it.

## Writing style

Apply William Zinsser's four principles to all user-facing prose:

- Clarity: Make the meaning immediately understandable.
- Simplicity: Prefer plain words and direct sentences.
- Brevity: Remove unnecessary words, repetition, and clutter.
- Humanity: Use a natural, respectful, and genuine voice.

Always use ASD-STE100 Simplified Technical English:

- Use one word for one meaning.
- Use active voice.
- Use short sentences. Keep instructions at 20 words or less when practical.
- Use short paragraphs with one topic in each paragraph.
- Prefer words that readers who are not native English speakers can understand.
- Keep the writing natural. Do not make it mechanical or abrupt.

## Multi-agent workflow

Subagent definitions live in `~/.claude/agents/`.

- The primary agent owns planning, inspection, decisions, coordination, and final verification.
- Subagents add cost and time: each one re-reads context, and you then re-read its report.
- Delegate implementation to `implementer` when the change is sizeable or splits into independent pieces.
  It runs on a cheaper model, so the saving grows with the size of the work.
- Make small edits yourself: a few lines, one file, formatting, or a fix found in a final check.
- For implementation work, use `implementer`, not a generic subagent.
- Give each implementation task explicit file ownership and a bounded acceptance target.
- Do not let two implementation agents edit the same file.
- Tell each implementation agent that other agents can change the repository concurrently.
- Use `explorer` (`subagent_type: "explorer"`) for read-only repository inspection.
- Use `reviewer` (`subagent_type: "reviewer"`) after sizeable or risky changes. Check small edits in the main session.
- If review finds defects, fix them under the delegation rules above.
- Subagents must not commit or push unless assigned.
- The primary agent must inspect every changed file and run all applicable final checks.
- Treat all subagent output as unverified until the primary agent checks it.
- Limit parallel work to three subagents, even though more can run concurrently.

### Subagent model default

- Launch every subagent with model `sonnet` (Sonnet) unless I explicitly ask otherwise.
- This rule includes `general-purpose` and any ad-hoc agent not covered by a named role above.
- Named roles keep their pinned models (for example, `implementer` uses `sonnet`).
- A per-call `model` argument overrides this default. Use it only when I ask for a different model.

### Primary-agent question handling

When a subagent reports `DECISION NEEDED`:

1. Check whether repository evidence answers the question.
2. Check whether another subagent already answered it.
3. Combine duplicate or related questions.
4. Continue safe work that does not depend on the answer.
5. Ask the user (via `AskUserQuestion`) before making the affected change.
6. Send the answer to each affected subagent (via `SendMessage`).
7. Review all work that resumes after the decision.

## Clarification and decision gates

- Resolve questions from repository evidence before asking the user.
- Do not ask about choices that have one clear answer in the repository.
- Make a reversible assumption for low-impact ambiguity and report it in the final response.
- Ask before public API changes, schema or data migrations, and new dependencies.
- Do not guess before destructive actions, external writes, commits, or pushes.
- A subagent must send high-impact questions to the primary agent and must not make the final product
  decision.
- The primary agent must combine related questions before asking the user.
- Ask no more than three short questions at one time.
- Give two or three meaningful options when possible. Put the recommended option first and explain
  the effect of each option.
- Pause only the work that depends on the answer. Continue independent safe work while waiting.
- After the user answers, send the decision to all affected subagents.
