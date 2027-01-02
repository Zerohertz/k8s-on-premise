# ---------------------------- METRICS-SERVER ---------------------------- #
# kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl apply -f metrics-server.yaml

# ---------------------------- LOCAL-PATH ---------------------------- #
kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.28/deploy/local-path-storage.yaml
kubectl apply -f local-path.yaml

# ---------------------------- CILIUM LB-IPAM & GATEWAY API ---------------------------- #
# Requires Gateway API v1.6.3 experimental CRDs + cert-manager v1.22.0
# Cilium runs with kubeProxyReplacement: true, gatewayAPI.enabled: true, l2announcements.enabled: true, bpf.tproxy: true
kubectl apply -f gateway/cilium-l2.yaml
kubectl apply -f gateway/cluster-issuer.yaml
kubectl apply -f gateway/reference-grant.yaml
kubectl apply -f gateway/gateway.yaml
kubectl apply -f gateway/httproutes.yaml

# ---------------------------- OAUTH ---------------------------- #
kubectl create namespace oauth
kubectl apply -f oauth.yaml

# ---------------------------- NGINX ---------------------------- #
# helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
# helm repo update
# kubectl create namespace nginx
# helm install my-nginx ingress-nginx/ingress-nginx -n nginx
