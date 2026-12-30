# Biodatum pipeline development policies

2026-12-30. Items marked **(proposed)** or listed under open questions have not been decided.

These rules apply to published workflows, not to private study analyses. They replace the version of 2026-12-22, written before the
builder got its own tool definitions.

## 1. Definitions
- **Tool:** one step that is useful on its own: its input and output formats are documented, and it can be used without knowing the
  pipeline it was first written for.
- **Glue:** a step that only makes sense inside one pipeline, for example merging that pipeline's own tables.
- **Module:** a tool or glue step written as a Nextflow process.
- **Workflow:** the choices: which tools, how they are connected, the settings, the reference data and other inputs such as panels.

**Test for a new step:** could someone use it without this workflow, knowing only its documentation? Yes: tool. No: glue.
This is a judgement call, taken for each new step.

## 2. What goes where
| Repository | Holds | Does not hold |
|---|---|---|
| `biodatum/biodatum-pipeline-builder` | the editor, the code generators, the tool definitions (`spec/tools/`) and the templates | hand-written workflows |
| `biodatum/nf-modules` (Biodatum Bricks) | Nextflow modules for tools that nf-core does not cover | glue, copies of nf-core modules |
| `biodatum/workflows` | hand-written pipelines, their glue, their test data and configuration | general-purpose modules |
| [nf-core/modules](https://github.com/nf-core/modules) | tool modules maintained by nf-core | our code |

## 3. Where a tool is defined
- **A tool that the builder offers** is defined once, in the builder's `spec/tools/<id>/`. The builder writes its own Nextflow and Snakemake
  code from that definition and uses no nf-core or Biodatum module.
- **A Brick of such a tool**, if nf-core does not have it, is written from the definition by the builder's `tests/brick.sh`, only when all
  checks pass. Change the definition, not the Brick.
- **A tool that the builder does not offer** can be a hand-written module in `nf-modules`.
- **A hand-written workflow** uses the nf-core module where one exists, otherwise a released module from `nf-modules`.

## 4. A new tool
1. Apply the test in section 1.
2. Write the definition as described in the builder's `DEVELOPMENT.md`; others follow its `CONTRIBUTING.md` (pull request to `contrib`).
3. Test it on public or synthetic data.
4. If nf-core does not have the tool, export the Brick and release `nf-modules` (tag).

## 5. Module standards (`nf-modules`, hand-written and exported)
- nf-core layout `modules/biodatum/<tool or topic>/<subcommand>/`; no punctuation in `<subcommand>`.
- One `environment.yml` with exact pins, and a lock file (`bin/update_locks.sh`). Conda is the supported route; `container` lines are a convenience.
- `// Command line:` and `// Methods:` comments on every process (`bin/check_command_comments.py`).
- `meta.yml` describing every input and output format; version output `versions_<tool>` on the `versions` topic.
- A stub, nf-test tests (real and stub) with public or synthetic data only, and `nf-core modules lint` without failures.
- Strict shell options and checks that fail loudly.

## 6. Workflow standards (`workflows`) **(proposed)**
- One folder per workflow with a README (what it does, inputs, outputs, limits), a `test` profile that runs without downloads of personal data,
  and nf-test tests.
- Glue follows the module standards for comments, pins and tests.
- It does not interpret results; it says what was measured and how reliable it is.

## 6a. Drawable or not
Decided 2026-12-30: a hand-written workflow can be published here even if the builder cannot draw it. It is still standard Nextflow or
Snakemake. This replaces the rule of 2026-12-22 that every new workflow must be drawable.

## 7. Public repositories
- All of these repositories are public: no personal genomes, sample identifiers, local paths or results from private data, in files or history.
- Test data are public or synthetic. Check before pushing.
- Nothing is pushed or released without review. `main` is protected against deletion and force-push, and changes from others come
  as pull requests.

## 8. Current state and gaps
- `variant_panel` is hand-written and uses four `variants/*` modules from `nf-modules` v0.3.0; `report` and `truth_check` are its glue.
- The builder cannot yet express: GVCF or aligned long reads as sample inputs, running every panel against every sample, a step that runs only
  when a file is given, splitting by chromosome and gathering.

## 9. Open questions
- Where do templates live? On 2026-12-22 they were to move here, with the builder pinning a commit. They are still in the builder.
- Where does glue live for a workflow drawn in the builder?
- Who decides borderline tool-or-glue cases, and where is the decision noted?

## 10. Open tasks
### Add `variant_panel` to the builder (open since 2026-12-22, not scheduled)
Done when the workflow can be picked in the builder and its generated project has a recorded run on public data.

- [ ] Builder: GVCF and aligned long reads (with index) as sample inputs.
- [ ] Builder: run every panel against every sample.
- [ ] Builder: a step that runs only when a file is given (`truth_check`).
- [ ] Builder: tool definitions for `resolvesites`, `genotypegvcf`, `countlong`, `haplotypes` and the two glue steps.
- [ ] Builder: a template for the workflow.
- [ ] Run with real tools on the public HG002 data and record it.
