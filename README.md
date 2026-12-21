# Student Performance ML API : modèle de Machine Learning servi par FastAPI + client Streamlit

![Tests](https://github.com/aziz-005/student-performance-ml-api/actions/workflows/tests.yml/badge.svg)

Projet académique (ISET Sfax, Licence Technologies de l'Informatique) : entraîner un modèle de ML,
le **servir via une API REST** et le consommer depuis une **interface web**, le tout couvert par des **tests automatisés**.

Le modèle prédit si un étudiant va **réussir** (note de maths ≥ 60) ou **échouer**, à partir de son profil
(notes de lecture et d'écriture, niveau d'études des parents, cours de préparation, genre, groupe, type de repas).

## Architecture

```
Client Streamlit  ──HTTP/JSON──▶  API FastAPI  ──▶  Pipeline scikit-learn (.joblib)
(client/)                         (app/)             (models/)
```

| Dossier | Rôle |
|---|---|
| `training/train_model.py` | Charge les données, prétraite, entraîne et sauvegarde le modèle |
| `app/` | API FastAPI : validation des entrées (Pydantic), chargement du modèle, route `/predict` |
| `client/streamlit_app.py` | Interface web pour saisir un profil et afficher la prédiction |
| `tests/test_api.py` | 8 tests pytest sur l'API |
| `models/` | Modèle entraîné (`students_model.joblib`) |
| `data/` | Jeu de données *Students Performance* (1 000 étudiants) |

## Points techniques

- **Pipeline scikit-learn complet** : `StandardScaler` (variables numériques), `OrdinalEncoder` avec ordre explicite
  (niveau d'études), `OneHotEncoder` (variables nominales), puis `LogisticRegression`.
  Le prétraitement est sauvegardé avec le modèle, donc l'API reçoit des données brutes.
- **Pas de fuite de données** : la note de maths sert uniquement à fabriquer la cible, elle n'est pas dans les variables d'entrée.
- **Validation stricte des entrées** avec Pydantic : notes entre 0 et 100, valeurs catégorielles limitées à une liste
  (une valeur invalide renvoie une erreur 422).
- **Modèle chargé une seule fois** au démarrage du serveur (`lifespan`), et erreurs internes jamais exposées au client.
- **Précision d'environ 91 %** sur le jeu de test (80 % entraînement / 20 % test, découpage stratifié).

## Installation

Python 3.12 ou plus récent.

```bash
git clone https://github.com/aziz-005/student-performance-ml-api.git
cd student-performance-ml-api

python -m venv .venv
source .venv/bin/activate        # Windows : .venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Sous Windows, le script `setup.ps1` fait tout (environnement, dépendances, entraînement) :

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

## Utilisation

**1. (Optionnel) Réentraîner le modèle**

```bash
python training/train_model.py
```

**2. Lancer l'API** (documentation interactive sur http://127.0.0.1:8000/docs)

```bash
uvicorn app.main:app --reload
```

**3. Lancer l'interface web** (dans un second terminal)

```bash
streamlit run client/streamlit_app.py
```

**Exemple d'appel direct à l'API**

```bash
curl -X POST http://127.0.0.1:8000/predict \
  -H "Content-Type: application/json" \
  -d '{
    "reading_score": 90,
    "writing_score": 88,
    "parental_level_of_education": "bachelor'"'"'s degree",
    "test_preparation_course": "completed",
    "gender": "female",
    "race_ethnicity": "group D",
    "lunch": "standard"
  }'
```

Réponse :

```json
{
  "class_id": 1,
  "class_name": "reussite",
  "probabilities": { "echec": 0.006, "reussite": 0.994 }
}
```

| Route | Méthode | Description |
|---|---|---|
| `/` | GET | Message de vie de l'API |
| `/health` | GET | État de l'API et du modèle |
| `/predict` | POST | Prédiction pour un profil d'étudiant |

## Tests

```bash
pytest -v
```

Les 8 tests couvrent : les routes `/` et `/health`, la prédiction d'un bon et d'un faible profil, un champ manquant,
une note hors limites, une catégorie inconnue, et le fait que les probabilités somment à 1.
Ils sont exécutés automatiquement à chaque push par GitHub Actions (`.github/workflows/tests.yml`).

## Technologies

Python · FastAPI · Pydantic · scikit-learn · pandas · joblib · Streamlit · pytest · GitHub Actions

## Pistes d'amélioration

- Conteneuriser l'application (Dockerfile) et la déployer en ligne.
- Comparer plusieurs modèles et ajouter des métriques (rappel, F1, matrice de confusion).
- Journaliser les requêtes et ajouter une route de version du modèle.

## Auteur

Mohamed Aziz Ghamissou : [LinkedIn](https://linkedin.com/in/mohamed-aziz-ghamissou-b9a4aa34b) · [GitHub](https://github.com/aziz-005)

## Données

Jeu de données public *Students Performance in Exams* (1 000 lignes), utilisé à des fins pédagogiques.
