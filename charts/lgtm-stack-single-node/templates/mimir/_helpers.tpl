{{/*
Helper to convert duration to hours (minimum 1h)
Usage: {{ include "lgtm-stack.Mimir.hotStorage.retentionHours" "1d" }}
*/}}
{{- define "lgtm-stack.Mimir.hotStorage.retentionHours" -}}
  {{- $val := . | lower -}}
  {{- $num := (regexReplaceAll "[^0-9]" $val "") | atoi -}}
  {{- $unit := (regexReplaceAll "[0-9]" $val "") -}}
  
  {{- $hours := 0 -}}
  
  {{- if eq $unit "y" -}}
    {{- $hours = mul $num 8760 -}}
  {{- else if eq $unit "m" -}}
    {{- $hours = mul $num 720 -}}
  {{- else if eq $unit "d" -}}
    {{- $hours = mul $num 24 -}}
  {{- else if eq $unit "h" -}}
    {{- $hours = $num -}}
  {{- else -}}
    {{/* Default for minutes or unknown units: treat as < 1h */}}
    {{- $hours = 0 -}}
  {{- end -}}

  {{- if lt $hours 1 -}}
    {{- printf "1h" -}}
  {{- else -}}
    {{- printf "%vh" $hours -}}
  {{- end -}}
{{- end -}}

{{/*
Helper to add 24 hours to an existing hour-based duration string.
Usage: {{ include "lgtm-stack.add24h" "48h" }} -> "72h"
*/}}
{{- define "lgtm-stack.add24h" -}}
  {{- $currentHours := (regexReplaceAll "h" . "") | atoi -}}
  {{- $newTotal := add $currentHours 24 -}}
  {{- printf "%vh" $newTotal -}}
{{- end -}}

{{/*
Helper to to calculate max_query_parallelism and memcached max_idle_connections based on CPU limits.
Usage: {{ include "lgtm-stack.Mimir.parallelism" . }} -> returns double
*/}}
{{- define "lgtm-stack.Mimir.parallelism" -}}
  {{- $raw := .Values.mimir.resources.limits.cpu | default "2" | toString -}}
  {{- $cpu := 2 -}}
  {{- if hasSuffix "m" $raw -}}
    {{- $cpu = max 1 (div (trimSuffix "m" $raw | atoi) 1000) -}}
  {{- else -}}
    {{- $cpu = max 1 ($raw | atoi) -}}
  {{- end -}}
  {{- printf "%v" (mul $cpu 2) -}}
{{- end -}}

{{/*
Helper to calculate GOMEMLIMIT for Mimir (explicit value or 85% of container memory limit).
Usage: {{ include "lgtm-stack.Mimir.goMemLimit" . }} -> "1740MiB"
*/}}
{{- define "lgtm-stack.Mimir.goMemLimit" -}}
  {{- if .Values.mimir.goMemLimit -}}
    {{- .Values.mimir.goMemLimit -}}
  {{- else if and .Values.mimir.resources .Values.mimir.resources.limits .Values.mimir.resources.limits.memory -}}
    {{- $mb := include "lgtm-stack.toMegabytes" .Values.mimir.resources.limits.memory | atoi -}}
    {{- printf "%dMiB" (div (mul $mb 85) 100) -}}
  {{- end -}}
{{- end -}}

{{- define "lgtm-stack.Mimir.defaultLocalPath" -}}
  /data
{{- end -}}

{{- define "lgtm-stack.Mimir.querySplit" -}}
  24h
{{- end -}}

{{- define "lgtm-stack.Mimir.maxOutstandingRequestsPerTenant" -}}
  {{- /* Get the querySplit value (e.g., "1h", "24h", "1d") */ -}}
  {{- $split := include "lgtm-stack.Mimir.querySplit" . | regexReplaceAll "h" "" | atoi  -}}
  
  {{- /* Prevent division by zero */ -}}
  {{- $split = max 1 $split -}}
  
  {{- /* 1. Math: Total hours in a year (8,760) divided by fraction, to get amount of requests needed to get a year data */ -}}
  {{- $chunksPerSeries := div 8760 $split -}}
  
  {{- /* 2. Multiply by a 30-panel safety factor per dashboard */ -}}
  {{- $calculated := mul $chunksPerSeries 30 -}}

  {{- /* 3. Enforce a sensible floor limit of 4,096 */ -}}
  {{- $calculated := max 4096 $calculated -}}

  {{- /* 4. Enforce a ceiling limit of 1,000,000 */ -}}
  {{- min 1000000 $calculated -}}
{{- end -}}