# pionless-matrix

My personal [Agent Skills](https://agentskills.io) library. Every skill is a plain `SKILL.md` folder, so the same files work in Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode, and any other host that reads the format. I check how skills behave only in Claude Code and Codex, the two hosts I use daily. There is no build step.

## Skills

| Skill | What it does |
|---|---|
| [deep-research](skills/deep-research/SKILL.md) | Plan-board research loop: parallel evidence gathering, adversarial claim checks, and a cited report in one of six styles. |
| [markdown-to-pdf](skills/markdown-to-pdf/SKILL.md) | Markdown to PDF through Pandoc and headless Chrome, with KaTeX math, mermaid, and citations matching the editor preview. |
| [no-comments](skills/no-comments/SKILL.md) | Delete comments in a diff through an independent Comment Sicko pass, flag the code they excuse, and fix it at the root. Adapted from backnotprop/pstack. |
| [writing-ai-tells](skills/writing-ai-tells/SKILL.md) | Rewrite AI-sounding prose so it reads like the writer without changing what it says. From blader/humanizer, with the plain-style rules of pstack's unslop merged in. |
| [writing-logic](skills/writing-logic/SKILL.md) | Write or restructure prose with strong, blunt logic: one of four paragraph types per paragraph (answer, argument, explanation, critique), one main claim per document, answer-first or guided (step-by-step) shape, plain scientific sentences, a logic skeleton shown before and after drafting, a counted length budget (one claim plus at most three sentences per paragraph), then a logic-critic pass. |
| [writing-bq-stories](skills/writing-bq-stories/SKILL.md) | Turn a real experience into a behavioral-interview answer you say from memory: written for a listener who hears it once, built to sell your judgment and scope, returned as a memory card (causal skeleton plus 3 to 5 must-say lines) and a practice script, then checked by a cold interviewer pass against STAR as a rubric. |
| [skill-authoring](skills/skill-authoring/SKILL.md) | Create, revise, or blind-test a host-neutral Agent Skill: lean prose, references and roles split out, a folder checker, and a cold read by a fresh subagent. Also folds a session's lessons into skills. Adapted in part from pstack. |
| [socratic-tutor](skills/socratic-tutor/SKILL.md) | Teach by guided questioning with controlled depth and periodic zoom-out recaps. |
| [question-the-question](skills/question-the-question/SKILL.md) | Check whether the user is asking the right question and replace it: down to the deeper question many questions circle, up from a vague question to concrete ones, back from a solution to the problem it solves, or reverse to audit the assistant's unconfirmed assumptions. Stops once the user confirms the better question. |
| [unknown-unknowns](skills/unknown-unknowns/SKILL.md) | Find what you don't know you don't know about a plan, decision, or unfamiliar field. Names the box you are thinking inside, then searches three layers: inside it (what the field knows and you don't), outside it (stepping across each wall: field, goal, people, time, premises), and unknown to everyone (a small early probe plus tripwires). After Thariq's "Know your unknowns". |
| [code-unknowns](skills/code-unknowns/SKILL.md) | Find the gap between a coding plan and the real codebase: a blindspot pass before implementation that also reads past the plan's frame and runs a small spike, a deviation log during it, and a plan-against-diff check with a quiz before merge. After Thariq's "Know your unknowns" and the blindspot-pass skill in arniesaha/ctxops. |
| [ui-copy-trim](skills/ui-copy-trim/SKILL.md) | Trim the text on an app or web screen: delete subtitles that restate their title and filler that says nothing, move once-needed detail behind a "?" or into a sharper title, rewrite what stays, then redesign the layout the cuts changed and check it on screen. Merged from impeccable's clarify, grimoire-core's write-microcopy, and ui-copy-skill. |

Skills that split work across subagents (deep-research, no-comments, skill-authoring, writing-logic, writing-bq-stories, unknown-unknowns, code-unknowns) keep the subagent prompts in their own `roles/` folder. On a host without subagents, the agent runs each role itself as a separate pass.

## Install

Pick one method per host.

Local symlinks to a stable copy, for daily use on your own machine:

```bash
bash scripts/install-stable-copy.sh
```

This keeps a clean clone on `main` at `~/.local/share/pionless-matrix` and links every core skill from it into `~/.claude/skills` (Claude Code) and `~/.agents/skills` (Codex and other hosts that read the shared folder). Hosts never read a development checkout, so switching branches or half-finished edits there do not reach them. Re-run it after each merge to `main` to update every host. `PIONLESS_INSTALL_DIR` moves the copy; `SKILL_LINK_DESTS` chooses other link folders.

Skills that only some projects need are grouped into bundles (`metadata.bundle` in their frontmatter): `ui` has ui-copy-trim and `career` has writing-bq-stories. They are not linked globally. Turn bundles on inside a project:

```bash
bash ~/.local/share/pionless-matrix/scripts/use-skills.sh ui      # --list, --remove, --all
```

This links the bundle's skills into the project's `.claude/skills` and `.agents/skills` and keeps them out of its git status.

`bash scripts/link-skills.sh` links straight from the checkout you run it in. Use it only to try a branch in your hosts; `--unlink` removes the links.

Any agent, through the [skills CLI](https://github.com/vercel-labs/skills):

```bash
npx skills add yangzichao/pionless-matrix -g
```

Claude Code plugin (skills are namespaced `pionless-matrix:<skill>`):

```text
/plugin marketplace add yangzichao/pionless-matrix
/plugin install pionless-matrix@pionless-matrix-marketplace
```

## Layout

```text
skills/<skill-name>/            SKILL.md + optional references/ roles/ assets/ scripts/
archive/                        retired skills, kept for reading only, never installed
.claude-plugin/                 Claude Code marketplace + plugin manifest
scripts/validate-skills.py      checks every skill (also runs in CI)
scripts/install-stable-copy.sh  clean copy on main + local symlink install
scripts/link-skills.sh          symlinks the core skills of the checkout it runs in
scripts/use-skills.sh           turns skill bundles on or off for one project
evals/trigger-probe/            checks Claude Code and Codex load the right skill per prompt
docs/authoring/                 how to write a skill for this repo
```

## Contributing a skill

Read [docs/authoring/README.md](docs/authoring/README.md), then run:

```bash
python3 scripts/validate-skills.py
```
