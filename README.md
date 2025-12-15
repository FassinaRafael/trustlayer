# 🛡️ TrustLayer - Plataforma de Governança de APIs

TrustLayer é uma plataforma de engenharia de segurança (DevSecOps) projetada para centralizar a autenticação, autorização e governança de microsserviços usando Kubernetes e Kong Gateway.

---

## 🚀 Arquitetura e Fluxo

O projeto implementa o padrão **API Gateway** com **Zero Trust Network Access**:

Cliente -> [Kong Gateway (Auth + Rate Limit)] -> [Serviço Backend]

---

## 🧱 Tech Stack

- **Orquestração:** Kubernetes (Kind)
- **API Gateway:** Kong (Ingress Controller)
- **Policy Engine:** OPA (Open Policy Agent)
- **Infrastructure as Code:** Helm & Manifestos YAML
- **Secret Management:** Kubernetes Secrets (Key Auth)

---

## ⚡ Funcionalidades Implementadas

1. **Roteamento Declarativo**  
   Exposição de serviços via Kubernetes Ingress.

2. **Rate Limiting Global**  
   Proteção contra ataques DoS e abuso de API (5 req/min).

3. **Key Authentication**  
   Segurança via API Key, rejeitando tráfego anônimo (`401 Unauthorized`).

4. **Observabilidade de Bloqueio**  
   Feedback imediato de status HTTP (`429 Too Many Requests`).

---

## 🛠️ Como Rodar Localmente

### Pré-requisitos

- Docker  
- Kind  
- Kubectl  
- Helm  

---

### Instalação (Quickstart)

```bash
# 1. Subir o Cluster
kind create cluster --name trustlayer --config kind-config.yaml

# 2. Instalar o Gateway
helm repo add kong https://charts.konghq.com
helm repo update
helm install kong kong/kong -n kong --create-namespace --set ingressController.installCRDs=false

# 3. Aplicar a Infraestrutura (Backend + Policies + Auth)
kubectl apply -f infra/k8s/base/
```

---

## 🔐 Testando a Segurança

```bash
# Teste sem chave (Deve retornar 401 Unauthorized)
curl -i http://localhost:8000/api/echo

# Teste com chave (Deve retornar 200 OK)
curl -i http://localhost:8000/api/echo -H "apikey: trustlayer-secret-key"

# Teste de Stress (Deve retornar 429 após 5 requests)
for i in {1..10}; do
  curl -s -o /dev/null -w "%{http_code}\n" \
  http://localhost:8000/api/echo -H "apikey: trustlayer-secret-key"
done
```

---

## 📂 Estrutura do Projeto

```plaintext
/infra
  /k8s
    /base
      ├── consumer.yaml        # Definição do Usuário (Dev)
      ├── echo-service.yaml    # Microsserviço alvo
      ├── ingress.yaml         # Roteamento e vínculo de plugins
      ├── key-auth.yaml        # Plugin de Segurança
      ├── rate-limit.yaml      # Plugin de Governança
      └── opa.yaml             # Agente de Políticas
/policies
  └── *.rego                   # Regras Rego (OPA)
```

---

## 🧹 Limpeza (Desligando as Luzes)

```powershell
kind delete cluster --name trustlayer
```
