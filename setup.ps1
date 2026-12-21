# Repare l'environnement : a lancer depuis la racine du projet
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1
$ErrorActionPreference = "Stop"
if (Test-Path .venv) { Remove-Item -Recurse -Force .venv }
py -3.12 -m venv .venv
& .\.venv\Scripts\python.exe -m pip install --upgrade pip
& .\.venv\Scripts\python.exe -m pip install -r requirements.txt
& .\.venv\Scripts\python.exe -c "import fastapi, sklearn, joblib, pandas, pydantic; print('OK')"
& .\.venv\Scripts\python.exe training\train_model.py
Write-Host "Termine. Activez le venv avec : .\.venv\Scripts\Activate.ps1"
