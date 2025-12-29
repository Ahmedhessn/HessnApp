# Quick Setup Guide - VProfile Deployment

This guide provides step-by-step instructions for setting up the repositories and deploying the VProfile application.

## 🎯 Quick Start Checklist

- [ ] Create 3 GitHub/GitLab repositories
- [ ] Configure DockerHub credentials
- [ ] Setup Jenkins pipeline
- [ ] Install and configure ArgoCD
- [ ] Deploy application

## 📚 Repository Setup

### Repository 1: Source Code Repository

**Purpose**: Store application source code, Dockerfiles, and Jenkinsfile

**Steps**:
```bash
# 1. Create new repository on GitHub/GitLab named: vprofile-source

# 2. Clone and setup
git clone https://github.com/YOUR_USERNAME/vprofile-source.git
cd vprofile-source

# 3. Copy source code
cp -r ../K8s-Project-Jenkins-/vprofile-microservices-devops-Master/* .

# 4. Commit and push
git add .
git commit -m "Initial commit: VProfile microservices source code"
git push origin main
```

**Contents**:
- `src/` - Java source code
- `pom.xml` - Maven configuration
- `Docker-files/` - Dockerfiles for app, db, web
- `Jenkinsfile` - CI pipeline configuration

### Repository 2: Helm Chart Repository

**Purpose**: Store Helm charts for Kubernetes deployment

**Steps**:
```bash
# 1. Create new repository on GitHub/GitLab named: vprofile-helm-charts

# 2. Clone and setup
git clone https://github.com/YOUR_USERNAME/vprofile-helm-charts.git
cd vprofile-helm-charts

# 3. Copy Helm chart
cp -r ../K8s-Project-Jenkins-/helm-chart .

# 4. Initialize Helm repository
helm package helm-chart/vprofile
helm repo index . --url https://github.com/YOUR_USERNAME/vprofile-helm-charts

# 5. Commit and push
git add .
git commit -m "Initial commit: VProfile Helm charts"
git push origin main
```

**Contents**:
- `helm-chart/vprofile/` - Helm chart directory
- `index.yaml` - Helm repository index (auto-generated)
- `*.tgz` - Packaged Helm charts

### Repository 3: ArgoCD Configuration (Optional)

**Purpose**: Store ArgoCD application and project manifests

**Steps**:
```bash
# 1. Create new repository on GitHub/GitLab named: vprofile-argocd-config

# 2. Clone and setup
git clone https://github.com/YOUR_USERNAME/vprofile-argocd-config.git
cd vprofile-argocd-config

# 3. Copy ArgoCD configs
cp -r ../K8s-Project-Jenkins-/argocd .

# 4. Update repository URLs in vprofile-application.yaml
# Edit: repoURL to point to your Helm chart repository

# 5. Commit and push
git add .
git commit -m "Initial commit: ArgoCD configuration"
git push origin main
```

## 🔐 DockerHub Configuration

### In Jenkins

1. Login to Jenkins
2. Go to **Manage Jenkins** → **Manage Credentials**
3. Click **Add Credentials**
4. Fill in:
   - **Kind**: Username with password
   - **Scope**: Global
   - **Username**: `01061875164`
   - **Password**: `Hessn9276@#`
   - **ID**: `dockerhub-password`
   - **Description**: DockerHub credentials for VProfile
5. Click **OK**

### In Kubernetes

```bash
# Create namespace
kubectl create namespace vprofile

# Create DockerHub secret
kubectl create secret docker-registry dockerhub-secret \
  --docker-server=docker.io \
  --docker-username=01061875164 \
  --docker-password='Hessn9276@#' \
  --namespace=vprofile

# Verify secret
kubectl get secret dockerhub-secret -n vprofile
```

## 🚀 Jenkins Pipeline Setup

### Step 1: Install Required Plugins

1. Go to **Manage Jenkins** → **Manage Plugins**
2. Install:
   - Docker Pipeline
   - Kubernetes CLI
   - Git
   - Credentials Binding
   - Pipeline

### Step 2: Create Pipeline Job

1. **New Item** → Name: `vprofile-ci-pipeline` → **Pipeline** → **OK**

2. **Pipeline Configuration**:
   - **Definition**: Pipeline script from SCM
   - **SCM**: Git
   - **Repository URL**: `https://github.com/YOUR_USERNAME/vprofile-source.git`
   - **Credentials**: (if private repo, add credentials)
   - **Branch**: `*/main` or `*/master`
   - **Script Path**: `Jenkinsfile`

3. **Update Jenkinsfile Variables**:
   Edit `Jenkinsfile` in your source repository:
   ```groovy
   HELM_REPO_URL = 'https://github.com/YOUR_USERNAME/vprofile-helm-charts'
   ARGOCD_SERVER = 'argocd.your-domain.com'  // Or use port-forward
   ```

4. **Save** and click **Build Now**

## 🎯 ArgoCD Setup

### Step 1: Install ArgoCD

```bash
# Create namespace
kubectl create namespace argocd

# Install ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for pods to be ready
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
kubectl wait --for=condition=available --timeout=300s deployment/argocd-repo-server -n argocd
kubectl wait --for=condition=available --timeout=300s deployment/argocd-application-controller -n argocd
```

### Step 2: Access ArgoCD

```bash
# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo

# Port forward
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Access: `https://localhost:8080`
- Username: `admin`
- Password: (from above)

### Step 3: Install ArgoCD CLI (Optional)

```bash
# Linux/Mac
curl -sSL -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x /usr/local/bin/argocd

# Login
argocd login localhost:8080
```

### Step 4: Create ArgoCD Application

**Option A: Using CLI**
```bash
argocd app create vprofile \
  --repo https://github.com/YOUR_USERNAME/vprofile-helm-charts.git \
  --path helm-chart/vprofile \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace vprofile \
  --sync-policy automated \
  --auto-prune \
  --self-heal \
  --revision main
```

**Option B: Using YAML**
```bash
# Update argocd/vprofile-application.yaml with your repository URL
kubectl apply -f argocd/vprofile-application.yaml
```

## ✅ Verification Steps

### 1. Verify Jenkins Pipeline

```bash
# Check Jenkins build logs
# Should see: ✅ Build and deployment completed successfully
```

### 2. Verify Docker Images

```bash
# Login to DockerHub
docker login -u 01061875164 -p 'Hessn9276@#'

# Check images
docker pull 01061875164/vprofileapp:latest
docker pull 01061875164/vprofiledb:latest
```

### 3. Verify Helm Chart

```bash
# Test Helm chart
helm lint helm-chart/vprofile

# Dry run
helm install vprofile ./helm-chart/vprofile -n vprofile --dry-run --debug
```

### 4. Verify Kubernetes Deployment

```bash
# Check namespace
kubectl get namespace vprofile

# Check pods
kubectl get pods -n vprofile

# Check services
kubectl get svc -n vprofile

# Check deployments
kubectl get deployments -n vprofile
```

### 5. Verify ArgoCD Application

```bash
# Check application status
argocd app get vprofile

# Or via UI
# Go to ArgoCD UI → Applications → vprofile
```

## 🔄 Typical Workflow

1. **Developer pushes code** → Source repository
2. **Jenkins triggers** → Builds Docker images
3. **Jenkins pushes images** → DockerHub
4. **Jenkins updates Helm chart** → Helm chart repository
5. **ArgoCD detects changes** → Syncs application
6. **Application deployed** → Kubernetes cluster

## 📝 Important URLs to Update

Before deployment, update these URLs in the following files:

1. **Jenkinsfile**:
   - `HELM_REPO_URL`
   - `ARGOCD_SERVER`
   - Git repository URLs

2. **argocd/vprofile-application.yaml**:
   - `repoURL` (Helm chart repository)

3. **helm-chart/vprofile/values.yaml**:
   - DockerHub username (already set to `01061875164`)

## 🆘 Common Issues

### Issue: Jenkins can't push to Git
**Solution**: Add Git credentials in Jenkins and update Jenkinsfile with credential ID

### Issue: ArgoCD can't access Helm repository
**Solution**: Make Helm repository public or configure repository credentials in ArgoCD

### Issue: Images not pulling
**Solution**: Ensure DockerHub secret exists in namespace:
```bash
kubectl get secret dockerhub-secret -n vprofile
```

### Issue: Helm chart not found
**Solution**: Ensure `index.yaml` exists in Helm repository and charts are packaged

---

**Next Steps**: Follow the main [README.md](README.md) for detailed deployment instructions.

