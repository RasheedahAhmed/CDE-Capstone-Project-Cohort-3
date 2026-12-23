# Local dbt fixtures

These four small CSVs are synthetic fixtures for local development. They were created from the documented headers and are not exports of the private Google Sheets. The real source extracts must be ingested through the pipeline after approved Google API and cloud access is available.

The seed table names match the raw table names declared in `models/sources.yml`, allowing local staging models to use the same `source()` references planned for the warehouse.
