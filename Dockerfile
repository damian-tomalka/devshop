# --- builder: zależności i kod ---
FROM python:3.12-slim AS builder
WORKDIR /app
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/src ./src

# --- test: pytest na kodzie z buildera ---
FROM builder AS test
COPY app/requirements-dev.txt .
RUN pip install --no-cache-dir -r requirements-dev.txt
COPY app/pytest.ini .
COPY app/tests ./tests
RUN pytest -q && touch /tests-passed

# --- final: lekki obraz bez testów ---
FROM python:3.12-slim AS final
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONPATH=/app/src \
    PYTHONUNBUFFERED=1
WORKDIR /app
RUN useradd --create-home app
COPY --from=builder /opt/venv /opt/venv
COPY --from=builder /app/src ./src
# wymusza etap test: bez zielonych testów nie ma obrazu final
COPY --from=test /tests-passed /tmp/tests-passed
USER app
EXPOSE 5000
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health', timeout=2)"
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--access-logfile", "-", "devshop:create_app()"]
