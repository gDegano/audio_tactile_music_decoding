# fMRI — GLM & MVPA of audio-tactile music

MATLAB/SPM pipeline for the fMRI arm of the AT-music project: a first-level
**GLM** (with beat and envelope parametric modulators), **MVPA** decoding
(searchlight and ROI, via The Decoding Toolbox), and their **group
second-level** analyses. Run per subject as SLURM array jobs on the Donders
cluster.

> **Note on paths.** All paths are centralized in
> [`GDfun_fMRI_config.m`](GDfun_fMRI_config.m) — edit that one file to point at
> your data/toolbox locations. They default to the Donders cluster; raw data is
> not distributed with this repo, so the code is shared for
> transparency/reproducibility. See [Configuration](#configuration).

---

## Pipeline & scripts

Two `.slurm` files launch the drivers (each driver edits which analysis runs):

| Driver | Launched by | Runs |
|---|---|---|
| `GDfun_GLM_main(sjs)` | (manual) | first-level GLM |
| `GDfun_MVPA_main(sjs)` | `GD_runbatchfMRI.slurm` (array 1-12) | MVPA decoding |
| `GDfun_GLM_main_SLevels(sjs)` | `GD_runbatchSecondLevels.slurm` (array 1-3) | group second level |

### First-level GLM
| Function | Role |
|---|---|
| `GDfun_GLM_fullBeatModel(sjs)` | Specify & estimate the "beat" GLM (`glm_Beat_Orth`) on smoothed data |
| `GDfun_GLM_MVPA(sjs)` | Same design on **unsmoothed** data (`glm_Beat_MVPA`) for decoding |
| `GDfun_GLM_Beat_makeRegs(sjs,regT)` | First-level model producing the envelope PM regressors (`glm_Beat_reg1/2`) |
| `GDfun_GLM_Beat_getRegressors(sjs,folder)` | Extract those regressor columns to `regNew_<i>.txt` |
| `GDfun_GLM_fullBeat_manual_Contrast(sjs)` | Define & estimate the per-condition t-contrasts |

### MVPA (The Decoding Toolbox)
| Function | Role |
|---|---|
| `GDfun_MVPA_run(sjs)` | Whole-brain **searchlight** decoding of the condition contrasts |
| `GDfun_MVPA_runROI(sjs)` | **ROI** decoding within auditory ROIs (A1, PT, PP) |
| `GDfun_MVPA_runNorm(sjs)` | Normalise (to MNI) & smooth the searchlight accuracy maps |

### Group second level
| Function | Role |
|---|---|
| `GDfun_GLM_secondLevel()` | GLM group ANOVAs over the Block/Beat/Env contrasts |
| `GDfun_MVPA_secondLevel(sjs)` | MVPA one-sample t-test per contrast (full model) |
| `GDfun_MVPA_secondLevel_3models(sjs)` | MVPA group ANOVA per model family (1=block, 2=beat, 3=env) |
| `GDfun_MVPA_statsROI` | ROI accuracy group stats (sign-rank vs chance) + plots (script) |

---

## Configuration

All paths live in [`GDfun_fMRI_config.m`](GDfun_fMRI_config.m), which returns a
struct; the drivers add the toolboxes to the path and every analysis function
reads its locations from it:

```matlab
paths.code_root             % toolboxes (spm12, decoding_toolbox)
paths.data_root             % per-subject first-level GLM/MVPA data
paths.ssubj_mvpa            % single-subject MVPA accuracy maps
paths.glm_2ndlevel          % GLM group directory
paths.mvpa_2ndlevel_full    % MVPA group (full model)
paths.mvpa_2ndlevel_3models % MVPA group (3-model comparison)
paths.atlas                 % per-subject ROI masks
```

**Edit `GDfun_fMRI_config.m` only.** (Data live on two cluster volumes — the
first-level data under `/vol/dcn/...`, the MVPA/group outputs under
`/vol/mbccn1/...`.)

## Dependencies

Not included in this repo; added to the path from `paths.code_root`:

- **SPM12** — GLM specification/estimation and second-level stats.
- **The Decoding Toolbox (TDT)** — `decoding_toolbox` (+ `/design`), for MVPA.

## Experimental conditions

The AT-music paradigm crosses **A**udio and **T**actile stimulation. The GLM
models one condition per stimulus type, each with **beat** and **envelope**
parametric modulators (plus a `Resp` regressor):

| Condition | Meaning |
|---|---|
| Tactile | tactile only |
| Audio | audio only |
| ATc | audio-tactile, congruent |
| ATi | audio-tactile, incongruent |
| Acp | audio "cocktail-party" (mixed) |
| ATcp | audio-tactile "cocktail-party" (mixed) |

## Data layout (per subject, under `paths.data_root`)

```
S<n>/
├── prep_nostc/       # preprocessed EPI (ua/s8wua...), anatomical, rp_* motion
├── onsets/           # 20mtOnsetsRun<i>.mat
├── PMrun/            # 20mtEnvPMrun<i>.mat envelope modulators
├── glm_Beat_reg1/    # envelope-regressor GLMs -> regNew_*.txt
├── glm_Beat_reg2/
├── glm_Beat_Orth/    # main first-level GLM (smoothed)
└── glm_Beat_MVPA/    # first-level GLM (unsmoothed) for decoding
```

## Running

```bash
sbatch GD_runbatchfMRI.slurm          # MVPA, subjects 1-12
sbatch GD_runbatchSecondLevels.slurm  # group second level, 1-3
```

Edit the corresponding driver to select which analysis function runs.

---

*Exploratory/superseded scripts (`mods/`) and cluster job logs (`slurm*/`) are
git-ignored and not part of this pipeline.*
