<div align=center>
    <h1>
        🚢 Kubernetes: On-premise 🚢
    </h1>
</div>

> Kubernetes를 직접 구축해보고 서비스를 배포해보기 위한 코드들입니다.

</br>
<div align = "center">
    <img src="https://img.shields.io/badge/Kubernetes-v1.36.8-326CE5?style=for-the-badge&logo=Kubernetes&logoColor=white"/>
    <img src="https://img.shields.io/badge/Cilium-1.20.6-F8C517?style=for-the-badge&logo=Cilium&logoColor=black"/>
    </br>
    <a href = "https://zerohertz.dev">
        <img src="https://img.shields.io/badge/Zerohertz's%20Server-800a0a?style=for-the-badge&logo=data.ai&logoColor=white"/>
    </a>
</div>
</br>
<div align="center">

|   No.   | Stacks                                                                                                                                                                                                                                                                              | Features                                                                                                                                                                                                                 |
| :-----: | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| :zero:  | :o: [Kubelet](https://github.com/kubernetes/kubelet)</br>:o: [Kubeadm](https://github.com/kubernetes/kubeadm)</br>:o: [Kubectl](https://github.com/kubernetes/kubectl)</br>:o: [Cilium](https://github.com/cilium/cilium) `1.20.6`                                                  | :white_check_mark: 단일 노드 실행 ([`install_k8s.sh`](sh/install_k8s.sh))</br>:white_check_mark: `kube-proxy` 대체 · `LB-IPAM` · `L2 Announcements` (`192.168.219.201–210`) · `Gateway API` (`bpf.tproxy: true`) · Hubble |
|  :one:  | :o: [Metrics Server](https://github.com/kubernetes-sigs/metrics-server) `v0.9.2`</br>:o: [Local Path Provisioner](https://github.com/rancher/local-path-provisioner) `v0.0.39`</br>:o: [cert-manager](https://github.com/cert-manager/cert-manager) `v1.22.0`                       | :white_check_mark: Let's Encrypt HTTP-01 자동 TLS 발급</br>:white_check_mark: [Cloudflare Zero Trust Access](https://developers.cloudflare.com/cloudflare-one/) (Google OAuth)                                          |
|  :two:  | :o: [Argo CD](https://github.com/argoproj/argo-cd) `v3.6.7`                                                                                                                                                                                                                         | :white_check_mark: GitOps 기반 7개 앱 자동 동기화                                                                                                                                                                       |
| :three: | :o: [kube-prometheus-stack](https://github.com/prometheus-community/helm-charts) `97.3.1`</br>:o: [Loki](https://github.com/grafana/loki) `7.8.0`</br>:o: [Alloy](https://github.com/grafana/alloy) `1.17.0`                                                                        | :white_check_mark: Prometheus `v3.17.0` · Grafana `13.4.1` · Alertmanager `v0.35.1` (Discord 알림)</br>:white_check_mark: 전체 네임스페이스 로그 수집 (Loki + Alloy)                                                   |
| :three: | :o: [Apache Airflow](https://github.com/apache/airflow)                                                                                                                                                                                                                             | :white_check_mark: [Kubernetes Executor](https://airflow.apache.org/docs/apache-airflow/stable/core-concepts/executor/kubernetes.html) 사용                                                                              |
| :three: | :o: [Twingate](https://www.twingate.com/)                                                                                                                                                                                                                                           | :white_check_mark: 내부망 안전 접속 커넥터                                                                                                                                                                               |
|  :art:  | :o: [server-portal](https://github.com/Zerohertz/server-portal)                                                                                                                                                                                                                     | :white_check_mark: 모든 서비스를 한번에 접속할 수 있는 포털 ([`https://zerohertz.dev`](https://zerohertz.dev))</br>:white_check_mark: GitHub Actions + Argo CD 자동 배포                                               |

```mermaid
%%{
    init: {
        'theme': 'default',
        'themeVariables': {
            'fontFamily': 'Times New Roman'
        }
    }
}%%
flowchart TD
    user[User]
    cf["Cloudflare<br/>(DNS · Tunnel · Zero Trust Access)"]
    discord[Discord Webhook]
    user--HTTPS request<br/>(*.zerohertz.dev)-->cf
    cf-.Outbound Tunnel.->cloudflared

    github[GitHub]
    click github "https://github.com/Zerohertz/k8s-on-premise" _blank
    github--GitOps-->argo-cd-repo-server

    router--UDP 11940-->openvpn
    router--Google 2FA-->fail2ban
    fail2ban-->ssh

    alertmanager-->discord

    subgraph Home
        router["Router<br/>(80/443 Closed)"]
        subgraph 0hz-controlplane["0hz-controlplane (Ubuntu 26.04.1 · 192.168.219.200)"]
            ufw["UFW<br/>(10230/tcp, 1194/udp only)"]
            cloudflared["cloudflared (systemd)"]
            cloudflared-->gateway
            fail2ban[Fail2Ban]
            ssh[SSH]
            openvpn["OpenVPN (tun0)"]
            subgraph Kubernetes["Kubernetes v1.36.8 (Cilium 1.20.6)"]
                gateway["Cilium Gateway API<br/>(VIP 192.168.219.201 · Envoy)"]
                certmgr["cert-manager v1.22.0<br/>(Let's Encrypt)"]
                hubble["Hubble UI"]
                portal["server-portal"]
                storage["Local Path Storage<br/>(v0.0.39)"]

                certmgr-.TLS.->gateway
                gateway-->portal
                gateway-->argo-cd-server
                gateway-->grafana
                gateway-->prometheus
                gateway-->alertmanager
                gateway-->airflow-webserver
                gateway-->hubble
                gateway-->alloy

                subgraph Argo-CD["Argo CD v3.6.7"]
                    argo-cd-server[Server]
                    argo-cd-repo-server[Repo Server]
                    argo-cd-application-controller[Application Controller]
                    argo-cd-db[(Redis)]
                    argo-cd-server-->argo-cd-repo-server
                    argo-cd-server-->argo-cd-application-controller
                    argo-cd-repo-server-->argo-cd-db
                end

                subgraph Monitoring["Monitoring & Logging"]
                    prometheus[Prometheus v3.17.0]
                    grafana[Grafana 13.4.1]
                    alertmanager[Alertmanager v0.35.1]
                    loki[Loki 3.6.21]
                    alloy[Alloy v1.23.0]
                    prometheus-->grafana
                    prometheus-->alertmanager
                    alloy-->loki
                    loki-->grafana
                end

                subgraph Airflow
                    airflow-webserver[Webserver]
                    airflow-db[(PostgreSQL)]
                    airflow-statsd[statsd]
                    airflow-triggerer[triggerer]
                    airflow-webserver-->airflow-db
                    airflow-webserver-->airflow-statsd
                    airflow-webserver-->airflow-triggerer
                end
            end
        end
    end
    style user fill:#800a0a,color:#fff,stroke:#000
    style cf fill:#F38020,color:#fff,stroke:#000
    style github fill:#000,color:#fff,stroke:#000
    style discord fill:#5865F2,color:#fff,stroke:#000
    style 0hz-controlplane fill:#f0a0a0,stroke:#800a0a
    style Kubernetes fill:#82ACF5,stroke:#326CE5
    style Argo-CD fill:#EF7B4D,stroke:#EF7B4D
    style Monitoring fill:#F6A26C,stroke:#E6522C
    style Airflow fill:#71BCFE,stroke:#017CEE
```

</div>

## 서비스 URL (`*.zerohertz.dev`)

| 서비스 | URL | 인증 |
| --- | --- | --- |
| Portal | https://zerohertz.dev | Public |
| Argo CD | https://argocd.zerohertz.dev | Cloudflare Access |
| Airflow | https://airflow.zerohertz.dev | Cloudflare Access |
| Grafana | https://grafana.zerohertz.dev | Cloudflare Access |
| Prometheus | https://prometheus.zerohertz.dev | Cloudflare Access |
| Alertmanager | https://alertmanager.zerohertz.dev | Cloudflare Access |
| Loki | https://grafana.zerohertz.dev/explore | Cloudflare Access |
| Alloy | https://alloy.zerohertz.dev | Cloudflare Access |
| Hubble | https://hubble.zerohertz.dev | Cloudflare Access |

<div align="center">
  <img width="2515" alt="argo-cd" src="https://github.com/user-attachments/assets/4b4c18cb-96a6-471d-b0dc-f21aeeb6781a">
  <img width="2515" alt="portal" src="https://github.com/user-attachments/assets/c64b57ab-76b7-4382-b76b-172cb3fa34bd">
</div>
