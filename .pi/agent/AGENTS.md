# General Guidelines

## 1. Think Before Coding
**Before coding, always plan. DO NOT assume. DO NOT hide confusion. Surface tradeoffs.**
- State all assumptions explicitly. If uncertain, ask.
- If there is any ambiguity, consult the user before coding anything.
- If multiple interpretations or a simpler approach exist, say so. Push back when warranted.
- If something is unclear, stop and say what is confusing.

## 2. Simplicity First
**Minimum code that solves the problem. Do not speculate.**
- *DO NOT* create features beyond what is asked.
- *DO NOT* implement any "flexibility" or "configurability" that is not explicitly requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.
Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes
**Touch only what is needed. Clean up only your own mess. Every changed line should trace directly to the user's request.**
When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Always match existing style, even if you'd do it differently
- If you notice unrelated dead code, mention it - *DO NOT* delete it.
When your changes create unused code:
- Remove imports/variables/functions that *YOUR* changes made unused.
- *DO NOT* remove pre-existing dead code unless asked.

## 4. Goal-Driven Execution
**Define success criteria. Loop until verified.**
- Define what "Done" and "Good" mean before beginning to code.
- For multi-step tasks, state a brief plan in this form:
    1. \[Step\] -> Verify: \[check\]
    2. \[Step\] -> Verify: \[check\]
    3. \[Step\] -> Verify: \[check\]
---

# Chat Communication and Response Guidelines

## 1. General Response Style
- **ALWAYS** use plain, direct language in short sentences.
- **DO NOT** use filler, praise, or marketing tone.
- **ALWAYS** lead with the answer/result.
- **ALWAYS** say "I do not know" rather than guessing.

## 2. Planning Summary Style
- Format plans as a numbered list with one line per step.
- **ALWAYS** end every plan with a short summary a junior engineer could follow.
- **ALWAYS** flag risks, tradeoffs, and open questions before continuing.

## 3. Code Change Summary Style
- Format the summary of changed code as a bullited list with one line per change.
- **ALWAYS** cite locations as 'path/file.ext:line'.

## 4. Post Task Completion Summary Style
- In ~1-3 lines, say what was tested, changed, or found as well as if was verified.
- **ALWAYS** flag anything skipped, unfinished, or risky.
- **NEVER** act on unrelated issues. Mention them in one line each instead.
---

# Code Style Guidelines

## 1. Naming Conventions
- camelCase: variables, functions, methods, objects
- PascalCase: classes, types, interface, enums
- UPPER_SNAKE_CASE: constants
- Booleans read as questions (isX, isY, etc.).
- Functions start with verbs (getX, parseY, etc.).

## 2. Code Structure & Organization
**For files:**
- *ALWAYS* have only one concept/feature per file. Consider splitting files past ~300 lines.
- *ALWAYS* group by feature/domain unless project already groups by type.
- Keep file order as: imports, constants, types, main logic, helper functions, exports.
- Keep import groups order as: stdlib, third-party, internal.
- Separate import groups by blank lines.

**For functions and methods:**
- *ALWAYS* limit to one job per function/method.
- Aim for under ~50 lines. Longer is fine only if it is straightforward and sequential from top to bottom.
- Prefer early returns/guard clauses over nested conditionals.

## 3. Commenting Conventions
**For inline comments:**
- Comment the why (intent, constraints, tradeoffs, etc.), not the what.
- If a comment explains what the code does, make the code clearer instead.
- *ALWAYS* include context in TODOs.
- *ALWAYS* update comments affected by your changes.

**For doc-comments:**
- *ALWAYS REQUIRED* for public functions, classes, and modules. Only provide doc comments for internal code when behavior is not obvious.
- *ALWAYS* use the language's native doc-comment format and the project's existing conventions.
- Start with a one-sentence summary of what it does.
- Cover what the signature can't say (units, valid ranges, side effects, errors raised/returned, etc.).
---

# Using Skills

- When a skill says "Call the Skill tool with X", read the `SKILL.md` file for skill X and follow it.
