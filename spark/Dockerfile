FROM python:3.11-slim-bookworm
RUN apt-get update \
    && apt-get install --yes --no-install-recommends openjdk-17-jre-headless procps \
    && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir pyspark==3.5.10 numpy==1.26.4 nbconvert==7.16.6 ipykernel==6.29.5
RUN useradd --create-home analyst
USER analyst
WORKDIR /home/analyst
COPY --chown=analyst softcart_analytics.ipynb .
# Run the notebook and write it, with its outputs, to standard output.
CMD ["jupyter", "nbconvert", "--to", "notebook", "--execute", "--stdout", "softcart_analytics.ipynb"]
