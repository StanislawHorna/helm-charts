{{/*
Default Mimir Configuration
*/}}
{{- define "lgtm-stack.MimirDefaultConfig" -}}
# target: all runs Mimir in "single-binary" mode (all components in one process).
# overrides-exporter exposes per-tenant limit overrides as Prometheus metrics.
target: all,overrides-exporter

server:
  log_level: {{ default "info" .Values.mimir.logLevel }}
  log_format: json
  # WHAT: HTTP read/write timeouts and graceful shutdown window.
  # WHY: Prevents premature disconnects for slow remote pushes/queries and allows in-flight requests to drain cleanly.
  http_server_read_timeout: 60s
  http_server_write_timeout: 3m
  graceful_shutdown_timeout: 60s
  
limits:
  # WHAT: Caps the number of samples per second the ingester will accept.
  # WHY: Set to 100k to allow a high volume of metrics without throttling.
  ingestion_rate: 100000
  
  # WHAT: Allows temporary spikes in ingestion traffic up to 1M.
  # WHY: Prevents dropped metrics during sudden bursts (e.g., after a network partition resolves).
  ingestion_burst_size: 1000000
  
  # WHAT: Maximum number of active time series a single tenant can send.
  # WHY: Set to 0 (unlimited) and don't hit artificial ceilings in a trusted environment.
  max_global_series_per_user: 0 

  # WHAT: The maximum number of parallel workers that can execute a single query.
  max_query_parallelism: {{ include "lgtm-stack.Mimir.parallelism" . }}
  
  # WHAT: The time window during which Mimir will accept metrics with older timestamps than the most recently received one.
  # WHY: Accommodates Tailscale/network blips and k0s-prod restarts when standalone Alloy replays buffered WAL metrics.
  out_of_order_time_window: {{ default "1h" .Values.mimir.outOfOrderTimeWindow }}

  # WHAT: Maximum allowed future timestamp skew for incoming samples relative to wall clock.
  # WHY: Explicitly tolerates slight clock drift on standalone hosts pushing via remote_write.
  creation_grace_period: 10m

  # WHAT: Maximum number of label names allowed on a single time series.
  # WHY: Raised from default 40 to prevent 400 rejections on rich node/container/systemd metrics from standalone Alloy.
  max_label_names_per_series: 60
  
  {{ if .Values.mimir.longTermStorage.enabled}}
  # WHAT: Instructs the Querier to check the local Ingester (RAM/Disk) for data up to retention specified in values.yaml + 24h.
  # WHY: Matches `retention_period`. It guarantees Mimir will find the recent data locally.
  query_ingesters_within: {{ include "lgtm-stack.add24h" (include "lgtm-stack.Mimir.hotStorage.retentionHours" .Values.mimir.longTermStorage.localCacheRetention) }}
  {{ end }}
  
  # WHAT: Snaps query start/end times to a standard time grid (e.g., exactly on the minute).
  # WHY: Dramatically increases the likelihood that two identical queries from different users hit the Memcached results cache.
  align_queries_with_step: true


# Configure Mimir to use S3 as the object storage backend for long-term historical data.
common:
  storage:
  {{ if .Values.mimir.longTermStorage.enabled}}
    backend: s3
    s3:
      endpoint: {{ .Values.mimir.longTermStorage.s3Endpoint }}
      access_key_id: ${S3_ACCESS_KEY}
      secret_access_key: ${S3_SECRET_KEY}
      insecure: {{ .Values.mimir.longTermStorage.s3Insecure }}
      bucket_name: {{ .Values.mimir.longTermStorage.s3Bucket }}
      bucket_lookup_type: {{ default "path" .Values.mimir.longTermStorage.s3BucketLookupType }}
      {{- if and .Values.grafana.selfSingedRootCA.enabled (not .Values.mimir.longTermStorage.s3Insecure) }}
      http:
        tls_ca_path: /etc/ssl/certs/root-ca.crt
      {{- end }}
  {{ else }}
    # Fallback to local disk if S3 is disabled.
    backend: filesystem
    filesystem:
      dir: {{ include "lgtm-stack.Mimir.defaultLocalPath" . }}/mimir-storage
  {{ end }}

blocks_storage:
  storage_prefix: blocks
  tsdb:
    dir: {{ include "lgtm-stack.Mimir.defaultLocalPath" . }}/ingester
    # WHAT: Enables compression for TSDB Write-Ahead Log (WAL) segments.
    # WHY: Reduces local disk usage and speeds up WAL replay after pod restarts.
    wal_compression_enabled: true
    {{ if .Values.mimir.longTermStorage.enabled}}
    # WHAT: The time span of a single TSDB block before it is "cut", finalized, and shipped to S3.
    # WHY: Set to 1h to ensure a strict 1-hour Recovery Point Objective (RPO) in case of catastrophic pod failure.
    block_ranges_period: ["1h"]
    
    # WHAT: How long the finalized blocks stay on the local disk of the Ingester.
    # WHY: This acts as a massive local cache, making queries for recent data lightning fast because they don't require S3 network calls.
    retention_period: {{ include "lgtm-stack.add24h" (include "lgtm-stack.Mimir.hotStorage.retentionHours" .Values.mimir.longTermStorage.localCacheRetention) }}

    # WHAT: Flushes and uploads active head blocks to S3 during graceful shutdown.
    # WHY: Reduces data-loss window and speeds up recovery in single-node (replication_factor: 1) mode.
    flush_blocks_on_shutdown: true

    # WHAT: Timeout before closing an idle tenant TSDB.
    # WHY: Default 13h is shorter than query_ingesters_within; disabling prevents premature closure and query gaps.
    close_idle_tsdb_timeout: 0s
    {{ end }}
      
  # --- Caching Configuration (Memcached sidecar) ---
  # These caches drastically reduce S3 API calls and CPU load.
  bucket_store:
  {{ if .Values.mimir.longTermStorage.enabled }}
    # WHERE: Local directory for the Store-Gateway to keep S3 block indexes.
    sync_dir: {{ include "lgtm-stack.Mimir.defaultLocalPath" . }}/store-gateway
  {{ end }}
  
    # WHAT: Caches the actual compressed metric data chunks fetched from S3.
    chunks_cache:
      {{ include "lgtm-stack.MimirConfig.Memcached" . | indent 6 }}

    # WHAT: Caches the index files used to look up which chunks contain specific labels.
    index_cache:
      {{ include "lgtm-stack.MimirConfig.Memcached" . | indent 6 }}

    # WHAT: Caches tenant metadata and label sets.
    metadata_cache: 
      {{ include "lgtm-stack.MimirConfig.Memcached" . | indent 6 }}

# Configure the Query Frontend to use the Results Cache
frontend:
  split_queries_by_interval: {{ include "lgtm-stack.Mimir.querySplit" . }}
  
  # WHAT: Logs any query that takes longer than 10 seconds for troubleshooting.
  log_queries_longer_than: 10s
  
  # WHAT: Caches the final, fully-evaluated results of queries.
  cache_results: true
  results_cache:
    {{- include "lgtm-stack.MimirConfig.Memcached" . | indent 4}}

querier:

  {{ if .Values.mimir.longTermStorage.enabled}}
  # WHAT: Tells the querier to ONLY fetch data from S3 (Store-Gateway) if the requested data is older than couple days.
  # WHY: Works with local retention to ensure the querier relies entirely on fast local disk for the last couple of days of metrics.
  query_store_after: {{ include "lgtm-stack.Mimir.hotStorage.retentionHours" .Values.mimir.longTermStorage.localCacheRetention }}
  {{ end }}
  
  # WHAT: The maximum number of concurrent sub-queries a single Querier worker will process.
  # WHY: Prevents a single complex query from causing out-of-memory (OOM) crashes on the worker.
  max_concurrent: {{ include "lgtm-stack.Mimir.parallelism" . }}

query_scheduler:
  # WHAT: Limits the maximum number of queries a single tenant can queue up at once.
  # WHY: Allows to query hourly blocks without hitting an artificial ceiling in a trusted environment.
  max_outstanding_requests_per_tenant: {{ include "lgtm-stack.Mimir.maxOutstandingRequestsPerTenant" . }}

ingester:
  ring:
    # WHAT: The number of Ingesters that will store a copy of an incoming metric.
    # WHY: Set to 1 because this is a single-binary setup. High Availability (HA) setups usually use 3.
    replication_factor: 1

compactor:
  # WHERE: Local directory for the compactor to download and merge blocks.
  data_dir: {{ include "lgtm-stack.Mimir.defaultLocalPath" . }}/compactor
  
  {{ if .Values.mimir.longTermStorage.enabled}}
  # WHAT: The progression of block sizes the compactor creates over time.
  # WHY: It takes your custom 1h blocks, merges two into a 2h block, then four 2h blocks into an 8h block, etc. This optimizes S3 storage and long-term query speed.
  block_ranges: ["1h", "2h", "8h", "48h"]
  {{ end }}

store_gateway:
  sharding_ring:
    # WHAT: Number of Store-Gateway instances that load each TSDB block from S3.
    # WHY: Defaults to 3 in Mimir; must be 1 in single-binary mode so the ring does not expect missing peers.
    replication_factor: 1
    # WHAT: Minimum time to wait for the sharding ring to stabilize before syncing blocks on startup.
    # WHY: Set to 0s in single-node mode to avoid an unnecessary 1m startup delay on every pod restart.
    wait_stability_min_duration: 0s

usage_stats:
  # WHAT: Disables anonymous usage statistics reporting to Grafana Labs.
  # WHY: Matches Loki analytics setting and avoids unnecessary outbound traffic.
  enabled: false

activity_tracker:
  # WHAT: Path to persist active query tracking logs.
  # WHY: Stores activity log on persistent /data volume instead of ephemeral container rootfs.
  filepath: {{ include "lgtm-stack.Mimir.defaultLocalPath" . }}/metrics-activity.log

{{- end -}}

{{ define "lgtm-stack.MimirConfig.Memcached" }}
backend: memcached
memcached:
  addresses: 127.0.0.1:11211
  timeout: 500ms
  max_idle_connections: {{ include "lgtm-stack.Mimir.parallelism" . }}
{{ end }}