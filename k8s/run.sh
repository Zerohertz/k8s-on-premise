# ---------------------------- METRICS-SERVER ---------------------------- #
# kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl apply -f metrics-server.yaml

# ---------------------------- LOCAL-PATH ---------------------------- #
kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.28/deploy/local-path-storage.yaml
kubectl apply -f local-path.yaml

# ---------------------------- METALLB ---------------------------- #
# https://metallb.universe.tf/installation/
# Note: Cilium runs with kubeProxyReplacement: true (no kube-proxy ConfigMap patch needed).
kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.14.8/config/manifests/metallb-native.yaml
kubectl -n metallb-system rollout status deploy/controller --timeout=120s
kubectl apply -f metallb.yaml

# ---------------------------- TRAEFIK ---------------------------- #
# helm repo add traefik https://helm.traefik.io/traefik
# helm repo update
# helm search repo traefik/traefik --versions | head -n 5
# helm show values traefik/traefik --version 30.0.2 >traefik.yaml
# helm uninstall traefik -n kube-system

helm install traefik traefik/traefik -f traefik-values.yaml -n kube-system --version 30.0.2

# ---------------------------- OAUTH ---------------------------- #
kubectl create namespace oauth
kubectl apply -f oauth.yaml

# ---------------------------- NGINX ---------------------------- #
# helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
# helm repo update
# kubectl create namespace nginx
# helm install my-nginx ingress-nginx/ingress-nginx -n nginx
