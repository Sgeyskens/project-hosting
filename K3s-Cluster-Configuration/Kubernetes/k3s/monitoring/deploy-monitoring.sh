kubectl apply -f Grafana-Dashboard/deployment-grafana.yml
kubectl apply -f Loki-Monitoring/deployment-loki.yml
kubectl apply -f https://raw.githubusercontent.com/traefik/traefik/v2.10/docs/content/reference/dynamic-configuration/kubernetes-crd-definition-v1.yml
kubectl apply -f ingress.yml

kubectl apply -f Prometheus-Monitoring/