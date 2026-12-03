FROM python:3.12-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libglib2.0-0 libgl1 && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY server.py .
COPY scripts ./scripts
COPY web_prototype ./web_prototype
COPY data/SPAS-Dataset-BD-cleaned.csv ./data/SPAS-Dataset-BD-cleaned.csv
COPY artifacts/best_production_model.joblib ./artifacts/best_production_model.joblib

ENV HOST=0.0.0.0
ENV PORT=8000
EXPOSE 8000

CMD ["python", "-u", "server.py"]
