#!/usr/bin/env bash
# Gera os charts do repositório Helm local em $1 (um diretório por chart/versão).
#   lab/webapp  1.0.0, 1.1.0, 2.0.0   (nginx)
#   lab/apache  0.1.0, 0.2.0          (httpd)
#   lab/static  3.1.0                 (busybox httpd)
set -euo pipefail
OUT="$1"

mkchart() { # nome versão appVersion imagem tag porta
  local name=$1 ver=$2 app=$3 img=$4 tag=$5 port=$6
  local d="$OUT/$name-$ver"
  mkdir -p "$d/templates"
  cat >"$d/Chart.yaml" <<EOF
apiVersion: v2
name: $name
description: CKAD lab chart $name
type: application
version: $ver
appVersion: "$app"
EOF
  cat >"$d/values.yaml" <<EOF
replicaCount: 1
image:
  repository: $img
  tag: "$tag"
  pullPolicy: IfNotPresent
service:
  type: ClusterIP
  port: 80
containerPort: $port
resources:
  requests:
    cpu: 10m
    memory: 16Mi
EOF
  cat >"$d/templates/_helpers.tpl" <<'EOF'
{{- define "app.fullname" -}}
{{- if contains .Chart.Name .Release.Name -}}
{{ .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else -}}
{{ printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end -}}
{{- end -}}
EOF
  cat >"$d/templates/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "app.fullname" . }}
  labels:
    app.kubernetes.io/name: {{ .Chart.Name }}
    app.kubernetes.io/instance: {{ .Release.Name }}
    app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
    helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app.kubernetes.io/name: {{ .Chart.Name }}
      app.kubernetes.io/instance: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app.kubernetes.io/name: {{ .Chart.Name }}
        app.kubernetes.io/instance: {{ .Release.Name }}
    spec:
      containers:
        - name: {{ .Chart.Name }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          {{- if eq .Values.image.repository "busybox" }}
          command: ["httpd", "-f", "-p", "{{ .Values.containerPort }}", "-h", "/tmp"]
          {{- end }}
          ports:
            - containerPort: {{ .Values.containerPort }}
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
EOF
  cat >"$d/templates/service.yaml" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: {{ include "app.fullname" . }}
spec:
  type: {{ .Values.service.type }}
  selector:
    app.kubernetes.io/name: {{ .Chart.Name }}
    app.kubernetes.io/instance: {{ .Release.Name }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: {{ .Values.containerPort }}
EOF
}

mkchart webapp 1.0.0 1.27 nginx 1-alpine 80
mkchart webapp 1.1.0 1.28 nginx 1-alpine 80
mkchart webapp 2.0.0 1.29 nginx 1-alpine 80
mkchart apache 0.1.0 2.4 httpd 2-alpine 80
mkchart apache 0.2.0 2.4 httpd 2-alpine 80
mkchart static 3.1.0 1.36 busybox 1 8080
