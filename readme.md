# AKS + NGINX Gateway Fabric Demo

NGINX Gateway Fabric is an implementation of the Kubernetes Gateway API powered by NGINX. It provides a Kubernetes-native way to expose services using Gateway API resources (for example, `Gateway` and `HTTPRoute`) instead of Ingress.

In this demo, NGF runs as the Gateway API controller in the cluster and configures NGINX to route HTTP traffic to workloads based on Gateway API configuration.

## Demo Summary

This repository deploys:

- An AKS cluster
- The Gateway API CRDs (standard channel)
- NGINX Gateway Fabric (installed via Helm into the `nginx-gateway` namespace)
- Two sample “apps” (`coffee` and `tea`) exposed via Kubernetes `Service` objects
- A Gateway API `Gateway` and `HTTPRoute` that route:
	- `/coffee` -> `coffee-svc`
	- `/tea` -> `tea-svc`

All Kubernetes manifests used by the demo are in the `deployment/` folder.

## Prerequisites

- Azure CLI (`az`) logged in to an Azure subscription
- `kubectl`
- `helm`
- Permission to create an AKS cluster and related resources in the target subscription

## Running The Demo

From the repo root:

1. Run the setup script:

	```powershell
    # make any necessary adjustments to the file
	.\setup.ps1
	```

2. Wait for the script to print a **Gateway IP**.

3. Test routing (replace `<GatewayIP>` with the printed IP):

	```powershell
	curl.exe http://<GatewayIP>/coffee
	curl.exe http://<GatewayIP>/tea
	```

## What Gets Applied

The setup script applies these manifests:

- `deployment/coffee.yaml` - Deploys the coffee sample app and exposes it via a Kubernetes Service.
- `deployment/tea.yaml` - Deploys the tea sample app and exposes it via a Kubernetes Service.
- `deployment/gateway.yaml` - Creates the Gateway listener (public entrypoint) managed by NGINX Gateway Fabric.
- `deployment/httproute.yaml` - Defines path-based routing rules that send `/coffee` and `/tea` to the correct backend Services.