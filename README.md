<!-- markdownlint-disable MD033 MD041 -->

<div align="center">

# AA-SI Full Pipeline Examples

**Example Jupyter notebooks demonstrating end-to-end active acoustics data processing for NOAA Fisheries AA-SI**

[![Python 3.10+](https://img.shields.io/badge/python-3.10+-blue.svg)](https://www.python.org/downloads/)
[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Code style: black](https://img.shields.io/badge/code%20style-black-000000.svg)](https://github.com/psf/black)

[Getting Started](#getting-started) •
[Example Notebooks](#example-notebooks) •
[Project Structure](#project-structure)

</div>

---

## Getting Started

### Prerequisites

- Python 3.10 or higher
- [Poetry](https://python-poetry.org/) for dependency management

### Installation

```bash
# Clone the repository
git clone https://github.com/BLayman-NOAA/AA-SI_Full_Pipeline_Example.git
cd AA-SI_Full_Pipeline_Example

# Install dependencies with Poetry
poetry install

# Set up pre-commit hooks (optional)
poetry run pre-commit install
```

### Updating the AA-SI Dependencies

The AA-SI packages are installed from GitHub, and `poetry.lock` pins the exact
commit each one resolved to. `poetry install` will keep reusing those pinned
commits, so pulling in newer AA-SI work takes a re-resolve:

```bash
# Pull this repo and move every AA-SI package to the latest commit
bash update_aa_deps.sh

# Same, but also wipe poetry.lock, the poetry caches, and the virtualenv first
bash update_aa_deps.sh --clean
```

`show_dep_commits.py` prints the commit each installed AA-SI package came from,
which the script runs at the end. Note that `poetry update` replaces any local
editable overrides with the GitHub versions, so re-run your `pip install -e`
commands afterwards if you develop against sibling checkouts.

The recipe manager is the exception. When a clone sits beside this repo at
`../AA-SI_recipe_manager`, the script reinstalls it as an editable install
after the update, because the browser client is built inside the clone. The
clone is used as it stands: the script prints its branch and commit and says
when it has uncommitted changes, but does not pull it. Pass `--no-editable` to
keep the GitHub copy instead.

### Running the Notebooks

After installation, open any notebook in `example_notebooks/` with JupyterLab or VS Code:

```bash
poetry run jupyter lab
```

Select the Poetry environment as your Jupyter kernel.

---

## Example Notebooks

| Notebook | Description |
|----------|-------------|
| [NEFSC Use Case 1](example_notebooks/NEFSC_use_case_example_1/) | End-to-end pipeline with EK60 data: raw conversion, calibration comparison, Sv computation, and visualization |
| [NEFSC Use Case 2](example_notebooks/NEFSC_use_case_example_2/) | Extended pipeline with multi-file combination, ML clustering (HDBSCAN), and 3D PyVista export |
| [NEFSC Use Case 2 (Refactored)](example_notebooks/NEFSC_use_case_example_2_refactored/) | Refactored Use Case 2 with multiple notebook variants (granular, two-pass) and a YAML recipe |
| [Workshop Example](example_notebooks/Workshop_example/) | Workshop-oriented pipeline example with a YAML recipe |
| [Zooplankton Example](example_notebooks/zooplankton_example/) | Zooplankton-focused processing pipeline |

### AA-SI Packages Used

These notebooks demonstrate the following AA-SI packages working together:

- **[aa-si-calibration](https://github.com/BLayman-NOAA/AA-SI_calibration)** — Calibration parameter extraction, standardized file I/O, and calibration comparison
- **[aa-si-ml](https://github.com/BLayman-NOAA/AA-SI_ML)** — ML-based data preprocessing and HDBSCAN clustering
- **[aa-si-utils](https://github.com/BLayman-NOAA/AA-SI_Utils)** — Masking, seafloor removal, and general utilities
- **[aa-si-visualization](https://github.com/BLayman-NOAA/AA-SI_Visualization)** — Echogram plotting and Sv difference visualization
- **[aa-si-echogram-gl](https://github.com/BLayman-NOAA/AA-SI_EchogramGL)** — Level-of-detail echogram stores and the WebGPU viewer, built by the survey pyramid recipe

---

## Project Structure

```
├── pyproject.toml              # Dependency management (Poetry)
├── update_aa_deps.sh           # Reinstall the AA-SI packages at their latest commits
├── show_dep_commits.py         # Print the commit each installed package came from
├── README.md
├── CHANGELOG.md
├── LICENSE
├── NOTICE
├── example_notebooks/
│   ├── calibration_files/      # Shared calibration data
│   ├── line_files/             # Shared line/overlay data
│   ├── NEFSC_use_case_example_1/
│   │   ├── NEFSC_use_case_example_1.ipynb
│   │   ├── NEFSC_use_case_1_raw_files/
│   │   ├── NEFSC_use_case_1_json_files/
│   │   ├── NetCDF-files/
│   │   ├── Sv-files/
│   │   ├── Output-Logs/
│   │   └── standardized_cal_files/
│   ├── NEFSC_use_case_example_2/
│   │   └── ...
│   ├── NEFSC_use_case_example_2_refactored/
│   │   ├── nefsc_uc_e2_refactored.ipynb
│   │   ├── nefsc_uc_e2_refactored_two_pass.ipynb
│   │   ├── nefsc_uc_e2_granular.ipynb
│   │   ├── nefsc_us_e2_recipe.yaml
│   │   └── ...
│   ├── Workshop_example/
│   │   ├── workshop_example.ipynb
│   │   ├── workshop_recipe.yaml
│   │   └── ...
│   └── zooplankton_example/
│       └── ...
└── tests/
```

---

## License

This project is licensed under the Apache License 2.0. See [LICENSE](LICENSE) for details.

---

## Disclaimer

This repository is a scientific product and is not official communication of the National Oceanic and Atmospheric Administration, or the United States Department of Commerce. All NOAA GitHub project code is provided on an ‘as is’ basis and the user assumes responsibility for its use. Any claims against the Department of Commerce or Department of Commerce bureaus stemming from the use of this GitHub project will be governed by all applicable Federal law. Any reference to specific commercial products, processes, or services by service mark, trademark, manufacturer, or otherwise, does not constitute or imply their endorsement, recommendation or favoring by the Department of Commerce. The Department of Commerce seal and logo, or the seal and logo of a DOC bureau, shall not be used in any manner to imply endorsement of any commercial product or activity by DOC or the United States Government.
