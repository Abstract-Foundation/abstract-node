{{/*
Shared name, label and capability helpers.

These replace the stakewise/common library chart, whose Helm repository
(charts.stakewise.io) is no longer reachable. Rendered output is kept identical
to that chart so existing installs upgrade cleanly: StatefulSet selectors are
immutable, so the matchLabels output must not change.
*/}}

{{- define "common.names.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "common.names.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "common.names.chartWithoutVersion" -}}
{{- .Chart.Name | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "common.names.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- define "common.names.serviceAccountName" -}}
{{- if or .Values.global.serviceAccount.create .Values.serviceAccount.create -}}
{{- default (include "common.names.fullname" .) .Values.serviceAccount.name -}}
{{- else -}}
{{- default "default" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}

{{- define "common.names.clusterRoleName" -}}
{{- if or .Values.global.rbac.create .Values.rbac.create -}}
{{- default (include "common.names.fullname" .) .Values.rbac.name -}}
{{- else -}}
{{- default "default" .Values.rbac.name -}}
{{- end -}}
{{- end -}}

{{/*
Extra labels appended to every label set below.
*/}}
{{- define "common.labels.additional" -}}
{{- with .Values.additionalLabels }}
{{ toYaml . }}
{{- end -}}
{{- end -}}

{{- define "common.labels.standard" -}}
app.kubernetes.io/name: {{ include "common.names.name" . }}
helm.sh/chart: {{ include "common.names.chart" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- include "common.labels.additional" . }}
{{- end -}}

{{/*
Like common.labels.standard, but the chart label omits the version so it stays
stable across upgrades (used in StatefulSet volumeClaimTemplates).
*/}}
{{- define "common.labels.statefulset" -}}
app.kubernetes.io/name: {{ include "common.names.name" . }}
helm.sh/chart: {{ include "common.names.chartWithoutVersion" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- include "common.labels.additional" . }}
{{- end -}}

{{/*
Selector labels for spec.selector.matchLabels and Service selectors.
*/}}
{{- define "common.labels.matchLabels" -}}
app.kubernetes.io/name: {{ include "common.names.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- include "common.labels.additional" . }}
{{- end -}}

{{- define "common.capabilities.kubeVersion" -}}
{{- if and .Values.global .Values.global.kubeVersion -}}
{{- .Values.global.kubeVersion -}}
{{- else -}}
{{- default .Capabilities.KubeVersion.Version .Values.kubeVersion -}}
{{- end -}}
{{- end -}}

{{- define "common.capabilities.policy.apiVersion" -}}
{{- if semverCompare "<1.21-0" (include "common.capabilities.kubeVersion" .) -}}
policy/v1beta1
{{- else -}}
policy/v1
{{- end -}}
{{- end -}}

{{- define "common.capabilities.statefulset.apiVersion" -}}
{{- if semverCompare "<1.14-0" (include "common.capabilities.kubeVersion" .) -}}
apps/v1beta1
{{- else -}}
apps/v1
{{- end -}}
{{- end -}}
