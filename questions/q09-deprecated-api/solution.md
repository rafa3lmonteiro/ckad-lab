# Solução q09: API deprecada

## Deployment

`extensions/v1beta1` → `apps/v1`. Em `apps/v1` o campo `spec.selector` é **obrigatório**
e precisa casar com os labels do template (na v1beta1 ele era inferido).

```bash
cd /opt/course/${NN}
cp deployment-old.yaml deployment.yaml
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  replicas: ${REPL}
  selector:                 # novo
    matchLabels:
      app: ${APP}
      tier: ${TIER}
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: ${SURGE}
      maxUnavailable: ${UNAVAIL}
  template:
    ...igual ao original...
```

```bash
k apply -f deployment.yaml
```

Dica: `k explain deployment --api-version=apps/v1` e `k api-resources | grep -i deploy`.
(O plugin `kubectl convert` não vem instalado no exame.)

## HPA

```bash
cp hpa-old.yaml hpa.yaml
```

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: ${APP}
  namespace: ${NS}
spec:
  scaleTargetRef:
    apiVersion: apps/v1        # era extensions/v1beta1
    kind: Deployment
    name: ${APP}
  minReplicas: ${HPA_MIN}
  maxReplicas: ${HPA_MAX}
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: ${CPU_UTIL}
  - type: Resource            # nova métrica
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: ${MEM_UTIL}
```

```bash
k apply -f hpa.yaml
k -n ${NS} get hpa ${APP}
```

Utilization (%) só funciona porque o container tem `requests` de cpu/memória.
