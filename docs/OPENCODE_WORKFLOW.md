## Start here: important change to the order

The next task is **Slice 1 checkpoint A (small visual playground)**. Do not begin by authoring the 8–10 production components. The user wants to run a tiny QML demo, play with metrics and color variants, maybe compare Figma concepts, then approve the exact look. This is the first part of Slice 1; checkpoint B (stable reusable controls and complete Studio) requires a new plan and explicit approval. Slice 2 follows later.

The demo must read and export a **portable, versioned `design/geometry.json`** with semantic logical-pixel fields; the dimensions in buttons/tabs must reference reactive token properties, not magic numbers. Copying the JSON alongside its compatible loader into a new app should produce matching geometry. Do not create a second UI repository.

**Paste this short PLAN request into OpenCode first:**

```text
Read AGENTS.md, docs/ROADMAP.md, docs/DESIGN_SYSTEM.md, docs/CURRENT_STATE.md, and inspect the actual Qt app and git status.

PLAN ONLY Slice 1 checkpoint A: a tiny launchable PySide6/QML visual design playground with connected active/inactive tabs, clean flat panels, 2–3 subtly dimensional button looks, and live adjustable semantic geometry/colors. Plan a portable, versioned design/geometry.json baseline, import/export and a reusable QML Metrics loader. Keep colors separately themed. Provide the files to touch, data schema, tests, and expected appearance. Preserve existing app features. Do NOT build a full component library, IDE, or extra repo.

Do not edit files. Stop and wait for my approval.
```

After approval, instruct OpenCode to **build only checkpoint A and STOP** for user visual review. Do not use the original generic "next slice" prompt to implement all Slice 1 criteria at once.

# OpenCode workflow: plan one slice, approve, then build

This is the workflow for developing the template into a launchable component gallery/Studio with two bounded slices. OpenCode must read AGENTS.md and the documents linked there first.

## Where to run OpenCode

Use a clean local checkout of grapes7000/qt-app-template on your computer. OpenCode works on that working tree. First check the branch and uncommitted changes. Use whatever version of OpenCode you have installed; UI/agent-mode names may differ.

Suggested shell setup:
~~~
git status --short --branch
git pull --ff-only
opencode
~~~

Do not run the pull command if there are local changes that would conflict; inspect them first. Any installation/build should use a project-local .venv. Do not install project dependencies into a shared source directory or system Python.

## Step 1: Paste this exact PLAN request

Use OpenCode's Plan agent/mode, if available. Do not grant Build approval yet.

~~~text
Read AGENTS.md, README.md and all docs linked from AGENTS.md, then inspect the actual repository source, tests (if any), and git status.

I want the NEXT INCOMPLETE slice from docs/ROADMAP.md. Before coding, assess whether the documented current state matches the actual code. Treat docs as a plan, not proof of implementation.

PLAN ONLY. Do not write or modify any files, install dependencies, commit, push, merge, rebase, or perform destructive commands.

Produce a concise plan with:
1. Which slice is next and what is already implemented.
2. Files/modules to create or change, with a compact tree.
3. Public reusable QML component APIs and semantic token ownership.
4. How current Theme.qml and theme_engine.py behavior stays compatible.
5. What the launchable gallery/editor or layout playground will demonstrate.
6. Test strategy, concrete validation commands, edge cases, and acceptance checks.
7. Risks, what you will NOT implement, and any decisions needing approval.

Keep this a single bounded slice. No new ui-kit repository and no full IDE/docking system. Preserve the white active/gray inactive connected tabs and flat modern workspace surfaces.

Stop after the plan and WAIT for my approval.
~~~

## Step 2: Review the plan

Before approving, confirm:
- Scope matches only one slice.
- Work stays in this repo and remains PySide6 + QML.
- No separate library extraction, no framework rewrite, no generic drag/dock engine.
- New UI pieces are reused by real demo pages and the gallery.
- Studio overrides are local and do not rewrite the desktop theme contract.
- Existing app startup/bridge/theme reload is preserved.
- Tests and a runnable smoke check are included.

If the plan is bloated, ask OpenCode to shrink it before implementation.

## Step 3: Paste this exact BUILD approval (only after you approve the plan)

Switch to OpenCode's Build agent/mode, if required.

~~~text
Approved: implement ONLY the slice in your just-reviewed plan from docs/ROADMAP.md.

Follow AGENTS.md and docs/DESIGN_SYSTEM.md. Keep this repository as the template and visual Studio; do not create another UI repository.

Build in small verifiable changes. Reuse the existing app.py, theme_engine.py, Theme.qml, QML pages and components. Maintain backward compatibility where practical. Keep the UI modern and bright, with tab-like 1px tactile depth ONLY on tabs and small controls.

Run the required checks from docs/TESTING.md, attempt a real launch where the environment allows it, and explicitly report anything you could not run. Do not claim success for checks you did not execute.

Update docs/CURRENT_STATE.md, docs/ROADMAP.md checkboxes, README.md, and component API examples ONLY for verified completed functionality. Do not start the next slice.

Do not commit, push, merge, rebase, reset, clean, or delete unrelated files unless I explicitly authorize it.

At the end, summarize: files changed, implemented features, how to launch, test results, known limitations, and the next slice.
~~~

## Step 4: Check results

Run (or ask OpenCode to run) the validation commands in docs/TESTING.md. Launch the app and visually inspect:
- component gallery works;
- live control changes show across multiple examples;
- tabs look like the reference;
- large surfaces did NOT become retro/boxed;
- preset save/load/export/import and reset work (Slice 1);
- split views/panel toggles persist/reset correctly (Slice 2);
- keyboard focus and errors are visible and legible.

If acceptance fails, ask OpenCode to **fix only the failing checks in the current slice**. Do not broaden scope.

## Step 5: Later, repeat for the next slice

Only after you are satisfied with Slice 1, run the Step 1 PLAN request again. OpenCode must identify Slice 2 from the code and docs, create a new plan, and wait for approval. After Slice 2, stop and review the visual system before considering new work.

## Recovery if OpenCode forgot the goal

Paste:

~~~text
Stop expansion. Read AGENTS.md and docs/ROADMAP.md again. You are building one bounded slice of a reusable PySide6/QML design-system Studio, NOT an IDE and NOT a Windows-95 theme. Compare current code to acceptance criteria; report remaining blockers before adding features. Do not start the next slice without approval.
~~~

## What "done" means

"Done" is **not** a beautiful-looking mockup or a checklist claimed as complete. It is:
- a real launchable PySide6/QML app;
- importable reusable production components;
- working semantic tokens, live gallery/editor or Slice-2 playground;
- passed tests, runnable demo, concise APIs;
- a truthful CURRENT_STATE update.

Docs alone are not implementation.
