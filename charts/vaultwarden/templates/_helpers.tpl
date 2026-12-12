{{- define "vaultwarden.appName" -}}
vaultwarden
{{- end -}}

{{- define "vaultwarden.serviceName" -}}
{{ include "vaultwarden.appName" . }}-svc
{{- end -}}

{{- define "vaultwarden.deployment.labels" -}}
app: "vaultwarden"
{{- end -}}

{{- define "vaultwarden.http.port" -}}
8080
{{- end -}}

{{- define "vaultwarden.adminSecrets.key_name" -}}
vaultwarden-admin
{{- end -}}

{{- define "vaultwarden.adminSecrets" -}}
- key_name_prefix: {{ .Values.vaultwarden.adminPanel.kvPrefix }}
  key_name: {{ include "vaultwarden.adminSecrets.key_name" . }}
  service_hostname: {{ .Values.gateway.rootUrl | trimPrefix "https://" | trimPrefix "http://" }}
  properties:
    - name: ADMIN_TOKEN
      value_length: 64
{{- end -}}

{{- define "vaultwarden.authentikOAuthSecrets.key_name" -}}
vaultwarden-oauth
{{- end -}}

{{- define "vaultwarden.authentikOAuthSecrets" -}}
- key_name_prefix: {{ .Values.generateAuthentikOAuthSecrets.kvPrefix }}
  key_name: {{ include "vaultwarden.authentikOAuthSecrets.key_name" . }}
  service_hostname: {{ .Values.generateAuthentikOAuthSecrets.authentikHost | trimPrefix "https://" | trimPrefix "http://" }}
  properties:
    - name: SSO_CLIENT_ID
      value: "vaultwarden"
    - name: SSO_CLIENT_SECRET
      value_length: 32
    - name: SSO_AUTHORITY
      value: "{{ .Values.generateAuthentikOAuthSecrets.authentikHost }}/application/o/vaultwarden/"
{{- end -}}
