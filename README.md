# PyDevOps Suite


Project created for Simplon Maghreb - Consolidation Python DevOps.


## Quickstart


1. Create and activate venv:


```bash
python3 -m venv venv
source venv/bin/activate # or venv\Scripts\activate on Windows
pip install -r requirements.txt
```


2. Run tests:


```bash
pytest
```


3. Run API:


```bash
uvicorn pydevops.api.main:app --reload
```