# EEG — mTRF decoding of music envelope and beat

MATLAB pipeline that decodes the **acoustic envelope** and the **beat/tempo** of
listened music from EEG, using multivariate Temporal Response Function (mTRF)
models with nested cross-validated ridge regression. Analyses are run per
subject as SLURM array jobs on the Donders cluster.

> **Note on paths.** The decoding paths are centralized in
> [`GDfun_EEG_config.m`](GDfun_EEG_config.m) — edit that one file to point at
> your data/toolbox locations. They default to the Donders cluster
> (`/vol/mbccn1/gdegano/...`); the raw data is not distributed with this repo,
> so the code is shared for transparency/reproducibility, not as a turn-key
> package. See [Configuration](#configuration) and [Data layout](#data-layout).

---

## Repository layout

```
EEG/
├── GDfun_EEG_config.m        # <-- edit paths here (data root, stimulus file, toolboxes)
├── GDfun_EEG_main.m          # driver: envelope analyses
├── GDfun_EEG_mainBeat.m      # driver: beat analyses
├── GD_runbatchEEG.slurm      # SLURM array job -> GDfun_EEG_main
├── GD_runbatchEEG_Beat.slurm # SLURM array job -> GDfun_EEG_mainBeat
├── Preprocessing/            # raw-EEG preprocessing (upstream, run locally)
├── decoding_singletime_env/  # envelope, decoded at each single lag
├── decoding_singletime_beat/ # beat,     decoded at each single lag
├── decoding_fullWind_env/    # envelope, decoded over the whole lag window
├── decoding_fullWind_beat/   # beat,     decoded over the whole lag window
└── decoding_tempgen/         # temporal / cross-condition generalization
```

The pipeline has two stages: **preprocessing** (`Preprocessing/`, interactive
scripts run locally to turn raw BrainVision recordings into the per-session
`data.mat` FieldTrip structs) and **decoding** (the `decoding_*` folders, run as
SLURM array jobs on the cluster). See [Preprocessing](#preprocessing) below.

The two `GDfun_EEG_main*.m` files are **thin scratch drivers**: each sets the
shared `opts`, `cd`s into an analysis folder, and calls one or more analysis
functions. They reflect "what was last run" — to reproduce a given analysis,
call its function directly (see the [catalog](#analysis-catalog)) rather than
relying on the driver's current contents.

---

## Naming convention

Every analysis function is named
`mtrf_decoding_<window>_[variant_]<target>[_synt]`:

| Token | Meaning |
|---|---|
| `singleLag` | decoder fit independently at each lag (time-resolved) |
| `fullWind`  | single decoder using the whole 0–500 ms lag window |
| `Tempo`     | **target = beat** (train of 1-Hz delta pulses) |
| `TempoOut`  | **target = envelope**, with the beat regressed out of the EEG first |
| `cocktail`  | trained on the mixed/"cocktail" condition |
| `AKernel`   | auditory-kernel scheme (train on one condition, transfer to others) |
| `crossGen` / `crossGenAT` | temporal / cross-condition generalization |
| `_synt`     | permutation / surrogate control (null distribution) |

---

## Preprocessing

`Preprocessing/` holds the upstream stage that turns raw BrainVision `.eeg`
recordings into the per-session `data.mat` FieldTrip structs consumed by the
decoding functions. These are **interactive scripts** (manual artefact
inspection, `input()` prompts) that were run locally rather than on the cluster,
so their paths are Windows-style (`Z:\...`, `C:\...`) and must be edited for your
environment. Reference: ground AFz, reference FCz.

| Script | Role |
|---|---|
| `AT_wake_segment_fun.m` | FieldTrip trial-definition function (segments trials from LabJack triggers) |
| `GD_AT_EEG_preproc.m` | Main preproc: segmentation → manual check → re-referencing → save |
| `GD_AT_EEG_concat.m` | Concatenate/merge sessions |
| `GD_AT_EEG_ICA.m` | ICA-based artefact removal |
| `GD_AT_EEG_ITPC.m` | Inter-trial phase coherence (exploratory) |
| `GD_AT_EEG_source_test.m` | Source-localization sketch (exploratory) |
| `labels.mat`, `labelsORIG.mat` | EEG channel-label assets |

## Analysis catalog

Each function is standalone, takes `(sjs, opts)`, runs 8-fold nested CV, and
saves a `save_corr` struct to `S<subj>/Env/`. Conditions tested are listed as
they appear in the code (condition codes are study-specific — see
[Experimental conditions](#experimental-conditions)).

### `decoding_singletime_env/` — envelope, single-lag
| Function | Conditions | Output `.mat` |
|---|---|---|
| `mtrf_decoding_singleLag_TempoOut` | 1–4 | `mTRF_SingleTime_noBeatlagged_audio100` |
| `mtrf_decoding_singleLag_TempoOut_synt` | 1–2 | `..._noBeatlagged_synt_audio100` |
| `mtrf_decoding_singleLag_cocktail_TempoOut` | 5–7 | `..._cocktail_noBeatlagged_audio100` |
| `mtrf_decoding_singleLag_cocktail_TempoOut_synt` | 5–6 | `..._cocktail_noBeatlagged_synt_audio100` |
| `mtrf_decoding_singleLag_AKernel_TempoOut` | train 2, test 3–4 | `mTRF_SingleTime_noBeat_AKernel` |
| `mtrf_decoding_singleLag_AKernel_cocktail_TempoOut` | train 5, test 1/6/7 | `..._noBeat_AKernel_cocktail_wTac` |
| `mtrf_decoding_singleLag_singleAKernel_cocktail_TempoOut` | train 2, test 6–7 | `..._noBeat_singleAKernel_cocktail` |

### `decoding_singletime_beat/` — beat, single-lag
| Function | Conditions | Output `.mat` |
|---|---|---|
| `mtrf_decoding_singleLag_Tempo` | 1–4 | `mTRF_SingleTime_Beatlagged_audio100` |
| `mtrf_decoding_singleLag_Tempo_synt` | 1–4 | `..._Beatlagged_synt_audio100` |
| `mtrf_decoding_singleLag_cocktail_Tempo` | 5–7 | `..._cocktail_Beatlagged_audio100` |
| `mtrf_decoding_singleLag_cocktail_Tempo_synt` | 5–7 | `..._cocktail_Beatlagged_synt_audio100` |
| `mtrf_decoding_singleLag_AKernel_Tempo` | train 2, test 3–4 | `mTRF_SingleTime_Beat_AKernel` |
| `mtrf_decoding_singleLag_AKernel_cocktail_Tempo` | train 5, test 1/6/7 | `.../beat_singletime/..._Beat_AKernel_cocktail_wTac` |

### `decoding_fullWind_env/` and `decoding_fullWind_beat/` — whole-window
| Function | Conditions | Output `.mat` |
|---|---|---|
| `mtrf_decoding_fullWind_TempoOut` | 1–4 | `mTRF_fullWind_noBeat_audio64` |
| `mtrf_decoding_fullWind_cocktail_TempoOut` | 5–7 | `mTRF_fullWind_coktail_noBeat_audio64` |
| `mtrf_decoding_fullWind_Tempo` | 1–4 | `mTRF_fullWind_Beat_audio64` |
| `mtrf_decoding_fullWind_cocktail_Tempo` | 5–7 | `mTRF_fullWind_coktail_Beat_audio64` |

### `decoding_tempgen/` — generalization (all use conditions 1–2)
| Function | Output `.mat` |
|---|---|
| `mtrf_decoding_singleLag_crossGen_Tempo` / `_synt` | `mTRF_TempGen_Beat_AKernel` (+ `_synt`) |
| `mtrf_decoding_singleLag_crossGen_TempoOut` / `_synt` | `mTRF_TempGen_noBeat_AKernel` (+ `_synt`) |
| `mtrf_decoding_singleLag_crossGenAT_Tempo` / `_synt` | `mTRF_TempCrossModGen_Beat_AKernel` (+ `_synt`) |
| `mtrf_decoding_singleLag_crossGenAT_TempoOut` / `_synt` | `mTRF_TempCrossModGen_noBeat_AKernel` (+ `_synt`) |

---

## Key parameters (set in the drivers / functions)

| Parameter | Value | Where |
|---|---|---|
| Envelope filterbank | 100–8000 Hz, 8 bands | `opts` in drivers |
| Resample rate `new_freq` | 64 Hz | `opts` in drivers |
| EEG bandpass | 0.3–30 Hz | analysis functions |
| Music sampling rate | 44100 Hz | analysis functions |
| Runs per subject | 16 | analysis functions |
| Lag window | 0–500 ms | analysis functions |
| Ridge λ grid | `2.^(10:20)` | analysis functions |
| Cross-validation | 8-fold nested | analysis functions |

---

## Configuration

**Decoding.** All decoding paths live in one file,
[`GDfun_EEG_config.m`](GDfun_EEG_config.m), which returns a struct:

```matlab
paths.code_root = '/vol/mbccn1/gdegano/ATmusic/Code';            % toolboxes (MyFun, mTRF_1.5, fieldtrip)
paths.data_root = '/vol/mbccn1/gdegano/ATmusic/EEG/';           % per-subject S<n>/ data
paths.stim_file = '/vol/mbccn1/gdegano/ATmusic/stimuli_matrix.mat';
```

The drivers load it, add the toolboxes to the path, and pass `data_root` /
`stim_file` into the `opts` struct. Each analysis function reads
`opts.data_root` / `opts.stim_file`, falling back to the cluster default if
called directly without them — so functions run both from the drivers and
standalone. **Edit `GDfun_EEG_config.m` only.**

**Preprocessing.** The `Preprocessing/` scripts ran on a separate (Windows)
machine, so each has its own `CONFIGURATION` block at the top holding its
`code_path` / `raw_root` etc. — edit those per script.

## Data layout

Expected on-cluster structure (root `/vol/mbccn1/gdegano/ATmusic/`):

```
ATmusic/
├── stimuli_matrix.mat                 # cell array: stimuli_matrix{mel}(:,idx,1)
├── EEG/
│   ├── S<subj>/Session1/data.mat      # FieldTrip data struct
│   ├── S<subj>/Session2/data.mat
│   ├── S<subj>/Env/                   # <-- outputs written here
│   │   ├── beat_singletime/           #     (must exist for some scripts)
│   │   └── temp_gen/
│   └── IDX/Wake/Index melodies/s0<subj>/idx_matrix_s0<subj>_r0<i>.mat
└── Code/                              # toolboxes added to the path (below)
```

## Dependencies

Added to the MATLAB path from `.../ATmusic/Code/` at the top of each driver:

- **FieldTrip** — EEG preprocessing (`ft_*`).
- **mTRF-Toolbox v1.5** — TRF fitting.
- **`MyFun/`** — project helpers, including `GD_envelope_extraction` and the
  `mTRFtrainSINGLE` / `mTRFpredictSINGLE` single-lag variants used throughout.
- **MATLAB Bioinformatics Toolbox** — `crossvalind` (CV fold assignment).

These toolboxes are **not** included in this repo.

## Running

```bash
sbatch GD_runbatchEEG.slurm        # envelope analyses, subjects 1–12
sbatch GD_runbatchEEG_Beat.slurm   # beat analyses,     subjects 1–12
```

Each array task calls the corresponding `GDfun_EEG_main*(subj)` driver. Edit the
driver to select which analysis function(s) run.

---

## Experimental conditions

The AT-music paradigm crosses **A**udio and **T**actile stimulation. Analyses
select trials by a numeric condition code:

| Code | Condition |
|---|---|
| 1 | Tactile |
| 2 | Audio |
| 3 | Audio–Tactile congruent (ATc) |
| 4 | Audio–Tactile incongruent (ATi) |
| 5–6 | Mixed / "cocktail" conditions (code 5 trains the `cocktail` decoders) |
| 7 | Control constructed in the analysis from code 6 (melody index swapped) |
