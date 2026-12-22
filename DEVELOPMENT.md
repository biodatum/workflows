# Biodatum pipeline development policies

2026-12-22. Items marked **(proposed)** have not been decided yet.

These rules apply to published workflows, not to private study analyses.

## 1. Definitions
- **Module:** one step (one process) that is useful on its own: its input and output formats are documented, and it can be used without
  knowing the pipeline it was first written for.
- **Glue:** a step that only makes sense inside one pipeline, for example merging that pipeline's own tables. It is not published as a module.
- **Workflow:** the choices: which modules, how they are connected, the settings, the reference data and other inputs such as panels.

**Test for a new step:** could someone use it without this workflow, knowing only its documentation? Yes: module. No: glue.
This is a judgement call, taken for each new step.

## 2. What goes where
| Repository | Holds | Does not hold |
|---|---|---|
| [nf-core/modules](https://github.com/nf-core/modules) | tool modules maintained by nf-core | our code |
| `biodatum/nf-modules` | modules that nf-core does not cover, including our own single-step scripts | glue, unchanged copies of nf-core modules |
| `biodatum/workflows` | pipelines, their glue, their test data and configuration | general-purpose modules |
| `biodatum/biodatum-pipeline-builder` | the editor, the code generator and the module catalogue | workflows |

If a module exists in nf-core, use that one.

## 3. Workflows are drawable
- Every new workflow must be expressible as a builder template (diagram). If the builder cannot express it, extend the builder first.
- A template lives in `workflows`: the diagram together with the code generated from it. The builder pins a `workflows` commit, as it pins `nf-modules`.
- The diagram is the source. A test fails if the generated code no longer matches its diagram; generated files are not edited by hand.
- The builder reads glue from `workflows`, so glue is drawable without being published as a module.

## 4. From a new step to the builder
1. Develop the step inside the workflow that needs it.
2. Apply the test in section 1.
3. A module moves to `nf-modules`, is released (tag), and the workflow pins that release.
4. Add a catalogue entry in the builder (ports, settings, methods text).
5. Add or update the template, run it with real tools on public data, record the run.

## 5. Module standards (`nf-modules`)
- nf-core layout `modules/biodatum/<tool or topic>/<subcommand>/`; no punctuation in `<subcommand>`.
- One `environment.yml` with exact pins, and a lock file (`bin/update_locks.sh`). Conda is the supported route; `container` lines are a convenience.
- `// Command line:` and `// Methods:` comments on every process (`bin/check_command_comments.py`).
- `meta.yml` describing every input and output format; version output `versions_<tool>` on the `versions` topic.
- A stub, nf-test tests (real and stub) with public or synthetic data only, and `nf-core modules lint` without failures.
- Strict shell options and checks that fail loudly. Scripts in `resources/usr/bin` (needs `nextflow.enable.moduleBinaries`).

## 6. Workflow standards (`workflows`) **(proposed)**
- One folder per workflow with a README (what it does, inputs, outputs, limits), a `test` profile that runs without downloads of personal data,
  and nf-test tests.
- Glue follows the module standards for comments, pins and tests, so that the builder can write methods text for it.
- It does not interpret results; it says what was measured and how reliable it is.

## 7. Public repositories
- All of these repositories are public: no personal genomes, sample identifiers, local paths or results from private data, in files or history.
- Test data are public or synthetic. Check before pushing.
- Nothing is pushed or released without review.

## 8. Current state and gaps
- `variant_panel` is hand-written and uses four `variants/*` modules from `nf-modules` v0.3.0; `report` and `truth_check` are its glue.
  It becomes a template later, when the builder can express it.
- The test for diagram against generated code does not exist yet.
- The builder cannot yet express: GVCF or aligned long reads as sample inputs, running every panel against every sample, a step that runs only
  when a file is given, splitting by chromosome and gathering.

## 9. Open questions
- Who decides borderline module-or-glue cases, and where is the decision noted?

## 10. Open tasks
### Add `variant_panel` to the builder (open since 2026-12-22, not scheduled)
Done when the workflow can be picked in the builder, its generated project matches the diagram and it has a recorded run on public data.

- [ ] Builder: GVCF and aligned long reads (with index) as sample inputs.
- [ ] Builder: run every panel against every sample.
- [ ] Builder: a step that runs only when a file is given (`truth_check`).
- [ ] Builder: take glue modules (`report`, `truth_check`) from `workflows`.
- [ ] Builder: catalogue entries for `variants/resolvesites`, `genotypegvcf`, `countlong`, `haplotypes` and the two glue steps.
- [ ] Workflow diagram and generated code in `workflows`, replacing the hand-written `main.nf`.
- [ ] Test that fails when the generated code no longer matches its diagram (all workflows).
- [ ] Run with real tools on the public HG002 data and record it.
