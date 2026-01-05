# variables
$group = "rg-nginx-fabric"
$location = "eastus2"
$clusterName = "nginxfabriccluster"

# create resource group
az group create -n $group -l $location

# create AKS cluster
az aks create `
  -n $clusterName `
  -g $group `
  -l $location `
  --node-count 1 `
  --node-vm-size Standard_DS2_v2 `
  --network-plugin azure

# get cluster credentials
az aks get-credentials -n $clusterName -g $group --overwrite-existing

# install Gateway API CRDs
kubectl kustomize "https://github.com/nginx/nginx-gateway-fabric/config/crd/gateway-api/standard?ref=v2.3.0" | kubectl apply -f -

# install NGINX Gateway Fabric using Helm from OCI registry
helm install ngf oci://ghcr.io/nginx/charts/nginx-gateway-fabric --create-namespace -n nginx-gateway

# wait for deployment to be ready
Write-Host "Waiting for NGINX Gateway Fabric to be ready..."
kubectl wait --timeout=5m -n nginx-gateway deployment/ngf-nginx-gateway-fabric --for=condition=Available

# deploy sample applications
kubectl apply -f deployment/coffee.yaml
kubectl apply -f deployment/tea.yaml

# create Gateway
kubectl apply -f deployment/gateway.yaml

# create HTTPRoute
kubectl apply -f deployment/httproute.yaml

# wait for LoadBalancer IP
Write-Host "`nWaiting for LoadBalancer IP..."
Start-Sleep -Seconds 30
$gatewayIp = kubectl get svc -n nginx-gateway cafe-gateway-nginx -o jsonpath='{.status.loadBalancer.ingress[0].ip}'

Write-Host "`n=== Deployment Complete ==="
Write-Host "Gateway IP: $gatewayIp"
Write-Host "`nTest the application:"
Write-Host "  curl http://$gatewayIp/coffee"
Write-Host "  curl http://$gatewayIp/tea"