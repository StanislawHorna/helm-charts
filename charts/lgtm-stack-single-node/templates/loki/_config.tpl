{{/*
Default Loki Configuration
*/}}
{{- define "lgtm-stack.LokiDefaultConfig" -}}
auth_enabled: false

server:
  http_listen_port: 3100
  http_path_prefix: /
  log_level: {{ default "info" .Values.loki.logLevel }}
  log_format: json

common:
  path_prefix: /data/loki
  replication_factor: 1
  ring:
    kvstore:
      store: inmemory
  storage:
    filesystem:
      chunks_directory: /data/loki/chunks
      rules_directory: /data/loki/rules

schema_config:
  configs:
{{- if .Values.loki.longTermStorage.enabled }}
  {{- if .Values.loki.longTermStorage.s3SchemaFrom }}
    - from: 2025-09-18
      store: tsdb
      object_store: filesystem
      schema: v13
      index:
        prefix: tsdb_index_
        period: 24h
    - from: {{ .Values.loki.longTermStorage.s3SchemaFrom }}
      store: tsdb
      object_store: s3
      schema: v13
      index:
        prefix: tsdb_index_
        period: 24h
  {{- else }}
    - from: 2025-09-18
      store: tsdb
      object_store: s3
      schema: v13
      index:
        prefix: tsdb_index_
        period: 24h
  {{- end }}
{{- else }}
    - from: 2025-09-18
      store: tsdb
      object_store: filesystem
      schema: v13
      index:
        prefix: tsdb_index_
        period: 24h
{{- end }}

storage_config:
  tsdb_shipper:
    active_index_directory: /data/loki/tsdb-index
    cache_location: /data/loki/tsdb-cache
    cache_ttl: {{ include "lgtm-stack.Loki.localCacheRetentionHours" .Values.loki.longTermStorage.localCacheRetention }}
{{- if .Values.loki.longTermStorage.enabled }}
  aws:
    endpoint: {{ .Values.loki.longTermStorage.s3Endpoint }}
    region: {{ default "us-east-1" .Values.loki.longTermStorage.s3Region }}
    bucketnames: {{ .Values.loki.longTermStorage.s3Bucket }}
    access_key_id: ${S3_ACCESS_KEY}
    secret_access_key: ${S3_SECRET_KEY}
    s3forcepathstyle: {{ .Values.loki.longTermStorage.s3ForcePathStyle }}
    insecure: {{ .Values.loki.longTermStorage.s3Insecure }}
{{- end }}

ingester:
{{- if .Values.loki.longTermStorage.enabled }}
  chunk_idle_period: 30m
  max_chunk_age: 1h
  chunk_retain_period: 15m
{{- else }}
  chunk_idle_period: 60s
  chunk_retain_period: 60s
{{- end }}
  wal:
    enabled: true
    dir: /data/loki/wal

{{- if .Values.loki.longTermStorage.enabled }}

querier:
  query_ingesters_within: 2h
{{- end }}

query_range:
  results_cache:
    cache:
      memcached_client:
        consistent_hash: true
        addresses: "127.0.0.1:11211"
        timeout: 500ms
        update_interval: 1m

chunk_store_config:
  chunk_cache_config:
    memcached_client:
      consistent_hash: true
      addresses: "127.0.0.1:11211"

limits_config:
  retention_period: {{ default "30d" .Values.loki.retentionPeriod }}
  ingestion_rate_mb: 10
  ingestion_burst_size_mb: 20
  max_streams_per_user: 5000
  max_entries_limit_per_query: 10000
  max_query_parallelism: 32
  max_query_series: 50000

compactor:
  working_directory: /data/loki/retention
  retention_enabled: true
  retention_delete_delay: 24h
  delete_request_store: {{ if .Values.loki.longTermStorage.enabled }}s3{{ else }}filesystem{{ end }}

analytics:
  reporting_enabled: false
{{- end -}}
