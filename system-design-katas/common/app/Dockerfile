# Shared backend for all katas. Built once, tagged sdk-app, reused by every compose.yaml.
FROM python:3.13-slim

RUN pip install --no-cache-dir "psycopg[binary]==3.2.3"

WORKDIR /srv
COPY app.py .

ENV PYTHONUNBUFFERED=1 PORT=8000
EXPOSE 8000

HEALTHCHECK --interval=5s --timeout=2s --retries=3 \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health', timeout=2)"]

CMD ["python", "app.py"]
