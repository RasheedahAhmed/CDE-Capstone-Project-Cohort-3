# Synthetic S3 fixtures

`app_events.csv` and `driver_gps_pings.csv` are small synthetic examples shaped from the capstone brief. They are not downloaded from the assigned S3 bucket and must not be presented as real source data.

The examples include event time, arrival time, and partition date so local models can be developed for late-arriving records. `event_properties` stays as JSON text in staging until the real nested Parquet schema is inspected. Replace these seeds with an approved S3-to-raw ingestion path when CLI access is working.
