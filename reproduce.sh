#!/usr/bin/env bash
# Reproduce the CIFAR-10 experiments from Untitled19.ipynb.
# Tested workflow target: Linux / macOS / WSL with Python 3.10 or 3.11.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NOTEBOOK="${ROOT_DIR}/Untitled19.ipynb"
DATA_DIR="${ROOT_DIR}/data"
CIFAR_DIR="${DATA_DIR}/cifar-10-batches-py"
ARCHIVE="${DATA_DIR}/cifar-10-python.tar.gz"
OUTPUT_DIR="${ROOT_DIR}/reproduced"

if [[ ! -f "${NOTEBOOK}" ]]; then
  echo "ERROR: Untitled19.ipynb was not found next to reproduce.sh." >&2
  exit 1
fi

# Select a Python interpreter. A virtual environment is created locally so the
# system Python installation is not modified.
PYTHON_BIN="${PYTHON:-python3}"
if ! command -v "${PYTHON_BIN}" >/dev/null 2>&1; then
  echo "ERROR: Python 3 was not found. Install Python 3.10 or 3.11 first." >&2
  exit 1
fi

PY_VERSION="$(${PYTHON_BIN} -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
case "${PY_VERSION}" in
  3.10|3.11) ;;
  *)
    echo "ERROR: This reproduction environment targets Python 3.10 or 3.11; found ${PY_VERSION}." >&2
    exit 1
    ;;
esac

VENV_DIR="${ROOT_DIR}/.venv"
if [[ ! -d "${VENV_DIR}" ]]; then
  "${PYTHON_BIN}" -m venv "${VENV_DIR}"
fi
# shellcheck disable=SC1091
source "${VENV_DIR}/bin/activate"
python -m pip install --upgrade pip

# TensorFlow 2.16.2 is the version recorded in the submitted notebook.
# NumPy is kept below 2 for TensorFlow 2.16 compatibility.
python -m pip install \
  "tensorflow==2.16.2" \
  "numpy<2" \
  "pandas>=2.0,<3" \
  "matplotlib>=3.7,<4" \
  "scikit-learn>=1.3,<2" \
  "jupyter>=1.0,<2" \
  "nbconvert>=7,<8"

mkdir -p "${DATA_DIR}" "${OUTPUT_DIR}"
if [[ ! -d "${CIFAR_DIR}" ]]; then
  echo "Downloading the official CIFAR-10 Python archive..."
  if command -v curl >/dev/null 2>&1; then
    curl -L --fail --retry 3 \
      "https://www.cs.toronto.edu/~kriz/cifar-10-python.tar.gz" \
      -o "${ARCHIVE}"
  elif command -v wget >/dev/null 2>&1; then
    wget -O "${ARCHIVE}" \
      "https://www.cs.toronto.edu/~kriz/cifar-10-python.tar.gz"
  else
    echo "ERROR: Install curl or wget to download CIFAR-10." >&2
    exit 1
  fi
  tar -xzf "${ARCHIVE}" -C "${DATA_DIR}"
fi

# The notebook originally contained a machine-specific Windows data path.
# Create a temporary execution copy that uses the dataset path beside this
# script. The submitted/original notebook is left unchanged.
PATCHED_NOTEBOOK="${OUTPUT_DIR}/Untitled19_reproduction.ipynb"
export ROOT_DIR PATCHED_NOTEBOOK
CIFAR10_DATA_PATH="${CIFAR_DIR}" python - <<'PY'
import json
import os
from pathlib import Path

root = Path(os.environ["CIFAR10_DATA_PATH"]).resolve()
source = Path(os.environ["ROOT_DIR"]) / "Untitled19.ipynb"
target = Path(os.environ["PATCHED_NOTEBOOK"])

notebook = json.loads(source.read_text(encoding="utf-8"))
replacement = f'DATA_PATH = r"{root.as_posix()}"'
found = False
for cell in notebook.get("cells", []):
    if cell.get("cell_type") != "code":
        continue
    code = "".join(cell.get("source", []))
    if "DATA_PATH = r\"C:\\Users\\Naina Madan\\Downloads\\cifar-10-python\\cifar-10-batches-py\"" in code:
        code = code.replace(
            'DATA_PATH = r"C:\\Users\\Naina Madan\\Downloads\\cifar-10-python\\cifar-10-batches-py"',
            replacement,
        )
        cell["source"] = code.splitlines(keepends=True)
        found = True
        break
if not found:
    raise SystemExit("Could not locate the original CIFAR-10 DATA_PATH line; notebook was not modified.")

target.write_text(json.dumps(notebook, indent=1), encoding="utf-8")
print(f"Created execution copy: {target}")
PY

# Execute from the project directory so model checkpoints and generated files
# are kept together. This can take a long time, especially the SVM section.
cd "${ROOT_DIR}"
echo "Executing the full notebook. This may take a while..."
jupyter nbconvert \
  --to notebook \
  --execute "${PATCHED_NOTEBOOK}" \
  --output "Untitled19_executed.ipynb" \
  --output-dir "${OUTPUT_DIR}" \
  --ExecutePreprocessor.timeout=-1 \
  --ExecutePreprocessor.kernel_name=python3

echo
echo "Reproduction finished. Executed notebook: ${OUTPUT_DIR}/Untitled19_executed.ipynb"
echo "Model checkpoints and other generated files are saved in: ${ROOT_DIR}"
