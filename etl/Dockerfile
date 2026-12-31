FROM python:3.11-slim
RUN pip install --no-cache-dir mysql-connector-python==9.4.0 psycopg2-binary==2.9.10
WORKDIR /app
COPY automation.py .
USER nobody
CMD ["python", "automation.py"]
