# Machine Learning Assignment 3 — CIFAR-10

This repository contains the notebook, report, figures, and files required to run the CIFAR-10 experiments.

## Submission contents

- `ML_Assignment_3_Report.pdf` — formatted assignment report.
- `Untitled19.ipynb` — Jupyter notebook with the experiments and recorded outputs.
- `reproduce.sh` — script to set up the environment, download CIFAR-10, and run the notebook.
- `requirements.txt` — Python dependencies.
- `figures/` — figures generated from the experiments.

## Results and figures

### Test accuracy

![Test accuracy](figures/q1_test_accuracy.png)

### Occlusion analysis

![Occlusion analysis](figures/q2_occlusion.png)

### Shuffling analysis

![Shuffling analysis](figures/q2_shuffle.png)

### Bottleneck representation

![Bottleneck representation](figures/q3_bottleneck.png)

### Denoising results

![Denoising results](figures/q3_denoise.png)

### SVM results

![SVM results](figures/q4_svm.png)

## Dataset

The experiments use the CIFAR-10 Python dataset. The reproduction script downloads the dataset and extracts it under `data/` automatically. An internet connection is required for the initial download and package installation.

## Running the notebook

Recommended environment: Python 3.10 or 3.11, Bash, and an internet connection.

From this directory, run:

```bash
chmod +x reproduce.sh
./reproduce.sh
```

On Windows, run the script using WSL (Windows Subsystem for Linux) or another Bash-compatible environment. The script creates a virtual environment, installs the required packages, downloads CIFAR-10, and executes a temporary copy of the notebook. The executed notebook and generated outputs are saved in `reproduced/`.

The original `Untitled19.ipynb` remains unchanged.
