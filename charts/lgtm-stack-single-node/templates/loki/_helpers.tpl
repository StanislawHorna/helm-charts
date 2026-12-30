{{/*
Helper to convert duration to hours (minimum 1h)
Usage: {{ include "lgtm-stack.Loki.localCacheRetentionHours" "7d" }}
*/}}
{{- define "lgtm-stack.Loki.localCacheRetentionHours" -}}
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
Helper to calculate GOMEMLIMIT for Loki (explicit value or 85% of container memory limit).
Usage: {{ include "lgtm-stack.Loki.goMemLimit" . }} -> "1740MiB"
*/}}
{{- define "lgtm-stack.Loki.goMemLimit" -}}
  {{- if .Values.loki.goMemLimit -}}
    {{- .Values.loki.goMemLimit -}}
  {{- else if and .Values.loki.resources .Values.loki.resources.limits .Values.loki.resources.limits.memory -}}
    {{- $mb := include "lgtm-stack.toMegabytes" .Values.loki.resources.limits.memory | atoi -}}
    {{- printf "%dMiB" (div (mul $mb 85) 100) -}}
  {{- end -}}
{{- end -}}
