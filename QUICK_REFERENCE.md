# Quick Reference Card - VProfile Deployment

## 🚀 Quick Commands

### DockerHub Login
```bash
docker login -u 01061875164 -p 'Hessn9276@#'
```

### Build Docker Images Locally
```bash
# App
cd vprofile-microservices-devops-Master/Docker-files/app
docker build -t 01061875164/vprofileapp:latest .

# DB
cd ../db
docker build -t 01061875164/vprofiledb:latest .

# Web
cd ../web
docker build -t 01061875164/vprofileweb:latest .
```

### Push to DockerHub
```bash
docker push 01061875164/vprofileapp:latest
docker push 01061875164/vprofiledb:latest
docker push 01061875164/vprofileweb:latest
```

### Helm Commands
```bash
# Lint chart
helm lint helm-chart/vprofile

# Package chart
helm package helm-chart/vprofile

# Install
helm install vprofile ./helm-chart/vprofile -n vprofile --create-namespace

# Upgrade
helm upgrade vprofile ./helm-chart/vprofile -n vprofile

# Uninstall
helm uninstall vprofile -n vprofile

# List releases
helm list -n vprofile
```

### Kubernetes Commands
```bash
# Create namespace
kubectl create namespace vprofile

# Create DockerHub secret
kubectl create secret docker-registry dockerhub-secret \
  --docker-server=docker.io \
  --docker-username=01061875164 \
  --docker-password='Hessn9276@#' \
  --namespace=vprofile

# Check pods
kubectl get pods -n vprofile

# Check services
kubectl get svc -n vprofile

# View logs
kubectl logs -n vprofile deployment/vproapp -f

# Port forward
kubectl port-forward svc/vproapp-service -n vprofile 8080:80
```

### ArgoCD Commands
```bash
# Login
argocd login localhost:8080

# Create app
argocd app create vprofile \
  --repo https://github.com/YOUR_USERNAME/vprofile-helm-charts.git \
  --path helm-chart/vprofile \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace vprofile \
  --sync-policy automated

# Sync app
argocd app sync vprofile

# Get status
argocd app get vprofile

# Delete app
argocd app delete vprofile
```

## 📋 Key URLs

- **DockerHub**: https://hub.docker.com/u/01061875164
- **ArgoCD UI**: https://localhost:8080 (port-forward)
- **Application**: http://localhost:8080 (port-forward)

## 🔑 Credentials

- **DockerHub Username**: `01061875164`
- **DockerHub Password**: `Hessn9276@#`
- **ArgoCD Username**: `admin`
- **ArgoCD Password**: (get from secret)

## 📁 Important Files

- **Jenkinsfile**: `vprofile-microservices-devops-Master/Jenkinsfile`
- **Helm Chart**: `helm-chart/vprofile/`
- **ArgoCD App**: `argocd/vprofile-application.yaml`
- **Values**: `helm-chart/vprofile/values.yaml`

## 🎯 Default Values

- **Namespace**: `vprofile`
- **App Image**: `01061875164/vprofileapp:latest`
- **DB Image**: `01061875164/vprofiledb:latest`
- **App Replicas**: 1
- **Service Type**: LoadBalancer

## 📚 Documentation

- **Full Guide**: [README.md](README.md)
- **Setup**: [SETUP_GUIDE.md](SETUP_GUIDE.md)
- **Repositories**: [REPOSITORY_ADVICE.md](REPOSITORY_ADVICE.md)

