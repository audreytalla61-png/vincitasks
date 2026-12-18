
# Étape 1 : Installation des dépendances
FROM python:3.12-slim AS build

WORKDIR /app

# Mise à jour des paquets système
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

RUN python -m venv /install

ENV PATH="/install/bin:$PATH"

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt


# Étape 2 : Image finale
FROM python:3.12-slim

WORKDIR /app

# Mise à jour des paquets système
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

# Copie des dépendances installées
COPY --from=build /install /install

ENV PATH="/install/bin:$PATH"
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Version de l'application
ARG APP_VERSION=1.0.0
ENV APP_VERSION=${APP_VERSION}

# Base SQLite
ENV VINCITASKS_DB=/tmp/VINCITASKS.db

# Utilisateur non root
RUN useradd --uid 10001 --create-home appuser

# Copie du code sans les fichiers compilés
COPY app/ ./app/
COPY wsgi.py .

# Suppression des éventuels fichiers Python compilés
RUN find /app -type d -name "__pycache__" -exec rm -rf {} + \
    && chown -R appuser:appuser /app \
    && chown appuser:appuser /tmp

USER 10001

EXPOSE 8000

# Vérification de santé
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')" || exit 1

CMD ["gunicorn", "-b", "0.0.0.0:8000", "wsgi:app"]
