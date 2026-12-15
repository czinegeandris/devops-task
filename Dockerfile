# 3.13 is the newest Python the pinned Werkzeug 2.0.1 runs on: its routing
# uses ast.Str, which 3.14 removed.
# Keep in sync with python-version in .github/workflows/ci-cd.yaml.
FROM python:3.13-slim

WORKDIR /app
# Dependencies first, so code-only changes reuse the cached install layer.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY helloapp/ helloapp/

# Numeric UID, so Kubernetes' runAsNonRoot can verify the user isn't root.
USER 10001
EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "-w", "2", "helloapp.app:app"]
