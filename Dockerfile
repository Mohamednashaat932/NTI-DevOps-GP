FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py db.py ./

RUN useradd --system --no-create-home appuser
USER appuser

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:3000/healthz')"

CMD ["gunicorn", "--bind", "0.0.0.0:3000", "--workers", "2", "app:app"]
