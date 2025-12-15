Write-Host "🚀 Iniciando a TrustLayer Platform..." -ForegroundColor Cyan

# 1. Verifica se o cluster já existe
 = kind get clusters
if ( -contains "trustlayer") {
    Write-Host "✅ Cluster 'trustlayer' já está rodando." -ForegroundColor Green
} else {
    Write-Host "🔨 Criando cluster Kubernetes..." -ForegroundColor Yellow
    kind create cluster --name trustlayer --config kind-config.yaml
}

# 2. Instala o Kong Gateway (se não estiver instalado)
Write-Host "🦍 Verificando Kong Gateway..." -ForegroundColor Yellow
helm repo add kong https://charts.konghq.com 2> 
helm upgrade --install kong kong/kong -n kong --create-namespace --set ingressController.installCRDs=false --wait

# 3. Aplica a Infraestrutura (Kong CRDs precisam de um tempo, vamos esperar 10s)
Write-Host "⏳ Aguardando CRDs do Kong estabilizarem (10s)..." -ForegroundColor Cyan
Start-Sleep -Seconds 10

Write-Host "🏗️ Aplicando manifestos (Apps, Plugins, Rotas)..." -ForegroundColor Yellow
kubectl apply -f infra/k8s/base/

# 4. Recria o Segredo (Auth) se não existir
 = kubectl get secret rafael-apikey -n default 2> 
if (-not ) {
    Write-Host "🔑 Recriando Segredo de API Key..." -ForegroundColor Yellow
    kubectl create secret generic rafael-apikey --from-literal=kongCredType=key-auth --from-literal=key=trustlayer-secret-key -n default
    kubectl label secret rafael-apikey konghq.com/credential=key-auth -n default
} else {
    Write-Host "✅ Segredo de API Key já existe." -ForegroundColor Green
}

Write-Host "🎉 Ambiente Pronto!" -ForegroundColor Green
Write-Host "---------------------------------------------------"
Write-Host "Para acessar, abra NOVAS janelas do PowerShell e rode:" -ForegroundColor White
Write-Host "1. API: kubectl port-forward -n kong service/kong-kong-proxy 8000:80" -ForegroundColor Cyan
Write-Host "2. OPA: kubectl port-forward -n kong service/opa 8181:8181" -ForegroundColor Cyan
