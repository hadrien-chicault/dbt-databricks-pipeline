SELECT 
    operation,
    operationMetrics['numOutputRows'] AS rows_written,
    operationMetrics['numSourceRows'] AS rows_merged_in,
    operationMetrics['numTargetRowsUpdated'] AS rows_updated,
    operationMetrics['numTargetRowsInserted'] AS rows_inserted
FROM 
(DESCRIBE HISTORY dev.marts.fct_job_postings)
WHERE operation IN ('CREATE OR REPLACE TABLE AS SELECT','MERGE')
ORDER BY version DESC

DELETE FROM dev.marts.fct_job_postings
WHERE search_date = '2026-06-30'