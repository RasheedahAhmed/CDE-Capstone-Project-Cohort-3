FROM apache/airflow:2.10.5

USER root
RUN python -m venv /opt/dbt-venv
COPY dbt/requirements.txt /tmp/dbt-requirements.txt
RUN /opt/dbt-venv/bin/pip install --no-cache-dir -r /tmp/dbt-requirements.txt
USER airflow

COPY --chown=airflow:root airflow/dags /opt/airflow/dags
COPY --chown=airflow:root airflow/input /opt/airflow/input
