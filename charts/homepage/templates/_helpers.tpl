{{- define "homepage.appName" -}}
homepage
{{- end -}}

{{- define "homepage.serviceName" -}}
{{ include "homepage.appName" . }}-svc
{{- end -}}

{{- define "homepage.serviceAccountName" -}}
{{ include "homepage.appName" . }}
{{- end -}}

{{- define "homepage.deployment.labels" -}}
app: "homepage"
component: "dashboard"
{{- end -}}

{{- define "homepage.http.port" -}}
3000
{{- end -}}

{{- define "homepage.gatewayHost" -}}
{{- .Values.gateway.rootUrl | trimPrefix "https://" | trimPrefix "http://" | trimSuffix "/" -}}
{{- end -}}

{{- define "homepage.allowedHosts" -}}
{{- $hosts := list (printf "$(MY_POD_IP):%s" (include "homepage.http.port" .)) -}}
{{- if .Values.gateway.enabled -}}
  {{- $gatewayHost := include "homepage.gatewayHost" . -}}
  {{- if $gatewayHost -}}
    {{- $hosts = append $hosts $gatewayHost -}}
  {{- end -}}
{{- end -}}
{{- range .Values.homepage.extraAllowedHosts -}}
  {{- $hosts = append $hosts . -}}
{{- end -}}
{{- join "," $hosts -}}
{{- end -}}
