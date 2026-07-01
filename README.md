# Donders_repo

Code for the **AT-music** project (audio-tactile music perception), run on the
Donders cluster. Two independent analysis arms, each documented in its own
README:

- **[EEG/](EEG/)** — mTRF decoding of the music envelope and beat from EEG.
  See [EEG/README.md](EEG/README.md).
- **[fMRI/](fMRI/)** — SPM GLM and MVPA (searchlight/ROI) of audio-tactile
  music. See [fMRI/README.md](fMRI/README.md).

Each arm centralizes its filesystem paths in a single `*_config.m` file; the
raw data is not distributed. See the per-arm READMEs for dependencies, the
script catalog, and how to run.
