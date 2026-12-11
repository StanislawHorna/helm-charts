{{- define "actual.appName" -}}
actual-budget
{{- end -}}

{{- define "actual.serviceName" -}}
{{ include "actual.appName" . }}-svc
{{- end -}}

{{- define "actual.deployment.labels" -}}
app: "actual"
{{- end -}}

{{- define "actual.http.port" -}}
5006
{{- end -}}

{{- define "actual.authentikOAuthSecrets.key_name" -}}
actual-oauth
{{- end -}}
{{- define "actual.authentikOAuthSecrets" -}}
- key_name_prefix: {{ .Values.generateAuthentikOAuthSecrets.kvPrefix }}
  key_name: {{ include "actual.authentikOAuthSecrets.key_name" . }}
  service_hostname: {{ .Values.generateAuthentikOAuthSecrets.authentikHost | trimPrefix "https://" | trimPrefix "http://" }}
  properties:
    - name: ACTUAL_OPENID_CLIENT_ID
      value: "actual"
    - name: ACTUAL_OPENID_CLIENT_SECRET
      value_length: 32
    - name: ACTUAL_OPENID_DISCOVERY_URL
      value: "{{ .Values.generateAuthentikOAuthSecrets.authentikHost }}/application/o/actual/.well-known/openid-configuration"
{{- end -}}