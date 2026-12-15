{{- define "zensical-site.appName" -}}
zensical-site
{{- end -}}

{{- define "zensical-site.serviceName" -}}
{{ include "zensical-site.appName" . }}-svc
{{- end -}}

{{- define "zensical-site.deployment.labels" -}}
app: "zensical-site"
component: "web"
{{- end -}}

{{- define "zensical-site.http.port" -}}
8080
{{- end -}}

{{- define "zensical-site.gatewayHost" -}}
{{- .Values.gateway.rootUrl | trimPrefix "https://" | trimPrefix "http://" | trimSuffix "/" -}}
{{- end -}}

{{/* site_url passed to Zensical: explicit override, otherwise gateway.rootUrl (with trailing slash) */}}
{{- define "zensical-site.siteUrl" -}}
{{- if .Values.builder.siteUrl -}}
{{- .Values.builder.siteUrl -}}
{{- else if .Values.gateway.enabled -}}
{{- printf "%s/" (.Values.gateway.rootUrl | trimSuffix "/") -}}
{{- end -}}
{{- end -}}
