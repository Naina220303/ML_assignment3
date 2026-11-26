# Machine Learning Assignment 3 — CIFAR-10

## Submission contents

- `ML_Assignment_3_Report.pdf` — formatted assignment report.
- `Untitled19.ipynb` — original executed Jupyter notebook containing the experiments and recorded outputs.
- `reproduce.sh` — Linux/macOS/WSL script to set up the environment, obtain CIFAR-10, and execute a temporary copy of the notebook.
- `requirements.txt` — Python package requirements used for reproduction.
- `figures/` — exported figures used in the report.

## Dataset

The experiments use the CIFAR-10 Python dataset. The reproduction script downloads the official archive from the CIFAR-10 website and extracts it under `data/` automatically. An internet connection is required for the initial download and package installation.

## Reproducing the experiments

Recommended environment: Python 3.10 or 3.11, with `bash`, `curl` or `wget`, and an internet connection.

From this directory, run:

```bash
chmod +x reproduce.sh
./reproduce.sh
```

On Windows, run the script from WSL (Windows Subsystem for Linux) or another Bash-compatible environment. The script creates a local `.venv`, installs the required packages, downloads CIFAR-10 if it is not already present, and executes the notebook. The executed copy and generated outputs are written to `reproduced/`.

The original `Untitled19.ipynb` is not modified. The script patches the machine-specific dataset path only in a temporary copy before execution.

## Notes

- Full execution can take a substantial amount of time, particularly model training and SVM experiments.
- Numerical results may vary slightly across hardware, TensorFlow builds, and library versions, even with fixed random seeds.
- The report summarizes the results recorded in the supplied notebook. Re-run the notebook before claiming an independent clean reproduction.
