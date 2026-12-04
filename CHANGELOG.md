# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- HB1603 `UC1/demo_smooth_sv.yaml` smooths a window of full resolution Sv from
  the demo survey with `smooth_sv`. The window is selected with a `pad` and
  trimmed back after smoothing, and the default window crosses a file
  boundary. Needs `smooth_sv` and `pad` in AA-SI_Utils and the recipe manager
  specs.
- `update_aa_deps.sh --no-editable` keeps the GitHub recipe manager. Without
  it the script reinstalls a `../AA-SI_recipe_manager` clone as an editable
  install after the update, as before, and now prints the clone's branch and
  commit and says when it has uncommitted changes. The clone is not pulled.
- HB2407 `Survey/survey_echogram_pyramid.yaml` builds the whole cruise in one
  run: the per-file Sv for the shared survey cache (`crop_survey_range` and
  `compute_transducer_depth`, 1554 files read from the bucket's raw folder;
  `compute_sv` is not checkpointed, since the crop keeps the whole recording
  and a second copy would double the store) and an EchogramGL pyramid of
  per-file MVBS on depth,
  five frequencies, 2 m by 2 s, eleven levels. It follows the HB1603 UC1
  pyramid recipe, with its own sub-recipes under `Survey/sub_recipes/` and its
  own `aa-recipe.config.yaml` (survey cache
  `derived_products/Shared_Cache/Henry_B._Bigelow/HB2407`, dask executor).
  `local_test.config.yaml` runs a time window on a laptop with local caches.
  The seabed is picked per file with `phase_detect_seafloor` on 38 kHz with
  split-beam angles and masked with a 2 m buffer. The range crop is 500 m,
  the whole recording. Calibration comes from the repo's
  `HB2407/HB2407_calibration_files`, because the bucket's
  `Manufacturer_Reports` folder holds the 18 kHz report twice. Needs the
  `omit_unset` option of `extract_standardized_cal_params` (AA-SI_calibration
  and the recipe manager spec) and the one-ping and rechunk fixes in
  AA-SI_Utils.
- HB1603 `UC1/survey_echogram_pyramid.yaml` now masks the seabed. A new
  `sub_recipes/processing_lvl_2_viewer_seabed.yaml` adds split-beam angles to
  the survey's `ep_add_depth` output (echopype will not attach them to a
  cropped dataset), repeats the survey crop, picks the seabed per file with
  `phase_detect_seafloor` (no .bot file, no Echoview line, no depth window;
  pings whose seabed lies below the 1800 m crop are kept whole with
  `missing: max_range`), and masks it at full-resolution Sv before noise
  removal and before MVBS. Level 3 and the pyramid are unchanged and still
  grid 2 m by 10 s, the dive analysis grid. The run builds on the
  `compute_sv` and `compute_transducer_depth` checkpoints; only
  `crop_survey_range` is not reused. The seabed-in variant
  `processing_lvl_2_viewer.yaml` is kept. The analysis grids depth from the
  transducer (`dive_depth_offset: 0.0`) while the viewer is surface
  referenced, so cells coincide in time and bin size but sit about 8.9 m
  apart vertically until one side changes reference.
- `aa-si-echogram-gl` is now a declared dependency, since the pyramid ops the
  survey pyramid recipe uses live there.
- Initial project structure from NOAA Fisheries AA-SI Python template

### Changed
- HB1603 UC1: `demo_dive_analysis.yaml` (2.1) analyses one time window whole.
  `analysis_start` and `analysis_end` decide the raw files queried, the pings
  kept, the grid and what HDBSCAN clusters. Dive OE09's profile and 99% bounds
  are drawn where the window covers them, and `cluster_stats` gives the
  client's statistics pane its per-cluster Sv. The recipe writes no SVCode
  tables, so the window can be any time the raw files cover, including one
  that misses the dive. It queries its own window and reads nothing from the
  demo survey cache.
- HB1603 UC1: `dive_analysis.yaml` starts level 2b from `${compute_sv.ds_Sv}`,
  which is checkpointed, in place of `${ep_add_depth.ds_Sv}`, which is not and
  needed the raw file read again to learn whether a window touches it. The
  dive selection and every step after it have new hashes, so they compute once
  more; the survey Sv is reused.
- echodataflow: `edf_raw2Sv_MVBS_postprocessing.yaml` checkpoints its file and
  window lists, so the mapped steps' saved outputs can be found without a run.
- HB1603 UC1: `full_analysis.yaml` now fans the survey in below a pinned depth grid
  (per-file MVBS, then merge) and dedups the overlapping dive windows; the former
  `full_analysis_revised.yaml` is this file.
- HB1603 UC1: `survey_preprocess.yaml` builds the same gridded survey tier, so
  curating the shared cache and running the analysis address one set of checkpoints.
- HB1603 UC1: `sv_window_example.yaml` grids each file before fanning in, and empty
  instances pass through per-file steps.

### Deprecated
- Nothing yet

### Removed
- HB1603 UC1: `dive_profiles.yaml`, `smoke_test.yaml`, `sub_recipes/dive_windows.yaml`
  and `sub_recipes/survey_sv.yaml`, the pre-grid dive-tier shape that merged raw
  per-file Sv on `ping_time` (NaN-padded across sample-interval changes and did not
  fit in memory at cruise scale).

### Fixed
- Nothing yet

### Security
- Nothing yet

## [0.1.0] - YYYY-MM-DD

### Added
- Initial release
- NEFSC Use Case 1 pipeline notebook
- Poetry-based dependency management with AA-SI package dependencies
- Development tooling (pytest, black, pylint, pre-commit)

<!--
=============================================================================
CHANGELOG GUIDELINES
=============================================================================

When adding entries, use the following categories:
- Added: for new features
- Changed: for changes in existing functionality
- Deprecated: for soon-to-be removed features
- Removed: for now removed features
- Fixed: for any bug fixes
- Security: in case of vulnerabilities

Each release should have a version number and date in the format:
## [X.Y.Z] - YYYY-MM-DD

Link definitions should be added at the bottom (optional)
