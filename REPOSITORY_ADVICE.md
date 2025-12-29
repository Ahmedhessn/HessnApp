# Repository Structure Advice

This document provides recommendations for organizing your repositories for the VProfile microservices deployment.

## 🏗️ Recommended Repository Structure

### Option 1: Three Separate Repositories (Recommended)

This is the **best practice** approach for production environments:

#### 1. **Source Code Repository** (`vprofile-source`)
```
Purpose: Application source code, Dockerfiles, Jenkinsfile
Access: Developers, CI/CD systems
```

**Contents**:
- Java source code (`src/`)
- Maven configuration (`pom.xml`)
- Dockerfiles (`Docker-files/`)
- Jenkinsfile
- Application configuration files
- Tests

**Benefits**:
- Clear separation of concerns
- Independent versioning
- Easier access control
- Smaller repository size

#### 2. **Helm Chart Repository** (`vprofile-helm-charts`)
```
Purpose: Kubernetes deployment manifests (Helm charts)
Access: DevOps, CI/CD systems, ArgoCD
```

**Contents**:
- Helm chart directory (`helm-chart/vprofile/`)
- Chart.yaml
- values.yaml
- Templates (deployments, services, etc.)
- Packaged charts (`*.tgz`)
- Repository index (`index.yaml`)

**Benefits**:
- Versioned Helm charts
- Can be used as Helm repository
- Easy to share across teams
- Supports multiple environments (dev, staging, prod)

#### 3. **ArgoCD Configuration Repository** (`vprofile-argocd-config`) [Optional]
```
Purpose: ArgoCD application and project definitions
Access: DevOps, ArgoCD
```

**Contents**:
- ArgoCD application manifests
- ArgoCD project definitions
- Environment-specific configurations

**Benefits**:
- GitOps approach
- Version controlled infrastructure
- Easy rollback
- Audit trail

---

### Option 2: Monorepo (Simpler, Less Recommended)

Single repository containing everything:

```
vprofile-monorepo/
├── src/                    # Source code
├── Docker-files/          # Dockerfiles
├── helm-chart/           # Helm charts
├── argocd/               # ArgoCD configs
├── Jenkinsfile           # CI pipeline
└── README.md
```

**Benefits**:
- Simpler setup
- Everything in one place
- Easier for small teams

**Drawbacks**:
- Mixing concerns
- Larger repository
- Harder access control
- Slower CI/CD (builds everything)

---

## 📋 Repository Setup Checklist

### Source Code Repository Setup

- [ ] Create repository: `vprofile-source`
- [ ] Add `.gitignore` for Java/Maven
- [ ] Initialize with source code
- [ ] Add `Jenkinsfile`
- [ ] Configure branch protection (main/master)
- [ ] Add README with build instructions

### Helm Chart Repository Setup

- [ ] Create repository: `vprofile-helm-charts`
- [ ] Add `.gitignore` for Helm artifacts (optional)
- [ ] Initialize with Helm chart structure
- [ ] Enable GitHub Pages (for Helm repository hosting)
- [ ] Configure branch protection
- [ ] Document chart values

### ArgoCD Configuration Repository Setup

- [ ] Create repository: `vprofile-argocd-config`
- [ ] Add ArgoCD manifests
- [ ] Document environment configurations
- [ ] Configure branch protection

---

## 🔐 Access Control Recommendations

### Source Code Repository
- **Read**: All developers
- **Write**: Development team
- **Admin**: Tech leads, DevOps

### Helm Chart Repository
- **Read**: All developers, CI/CD systems, ArgoCD
- **Write**: DevOps team, CI/CD systems
- **Admin**: DevOps leads

### ArgoCD Configuration Repository
- **Read**: DevOps, ArgoCD
- **Write**: DevOps team
- **Admin**: DevOps leads

---

## 📦 Helm Repository Hosting Options

### Option 1: GitHub Pages (Free)

1. Enable GitHub Pages in repository settings
2. Use `gh-pages` branch for charts
3. Access via: `https://YOUR_USERNAME.github.io/vprofile-helm-charts`

**Pros**: Free, easy setup
**Cons**: Public only (unless GitHub Enterprise)

### Option 2: GitHub Releases

1. Package chart: `helm package helm-chart/vprofile`
2. Create GitHub release
3. Upload `.tgz` file
4. Access via: `https://github.com/YOUR_USERNAME/vprofile-helm-charts/releases`

**Pros**: Versioned, private repos supported
**Cons**: Manual process, not a true Helm repo

### Option 3: ChartMuseum

1. Deploy ChartMuseum in Kubernetes
2. Push charts: `helm push chart.tgz chartmuseum`
3. Add repo: `helm repo add chartmuseum http://chartmuseum:8080`

**Pros**: Full Helm repository features
**Cons**: Requires infrastructure

### Option 4: OCI Registry (DockerHub, Harbor, etc.)

1. Push chart: `helm push chart.tgz oci://registry.example.com/charts`
2. Add repo: `helm repo add myrepo oci://registry.example.com/charts`

**Pros**: Uses existing registry
**Cons**: Requires OCI-compatible registry

---

## 🔄 CI/CD Integration

### Jenkins Integration

**Source Repository**:
- Jenkins monitors for commits
- Triggers build pipeline
- Builds Docker images
- Updates Helm chart values
- Commits to Helm chart repository

**Helm Chart Repository**:
- Jenkins can package and push charts
- ArgoCD monitors for changes
- Auto-syncs deployments

### ArgoCD Integration

**Helm Chart Repository**:
- ArgoCD watches for changes
- Auto-syncs when charts update
- Supports Helm values override

**ArgoCD Config Repository**:
- GitOps approach
- Version controlled infrastructure
- Easy rollback

---

## 📝 Best Practices

1. **Version Control**:
   - Use semantic versioning for Helm charts
   - Tag releases in source repository
   - Keep chart version in sync with app version

2. **Branching Strategy**:
   - `main/master`: Production-ready code
   - `develop`: Development branch
   - `feature/*`: Feature branches
   - `release/*`: Release branches

3. **Helm Chart Versioning**:
   ```yaml
   # Chart.yaml
   version: 1.0.0  # Chart version
   appVersion: "v2" # Application version
   ```

4. **Values Management**:
   - Use `values.yaml` for defaults
   - Create `values-dev.yaml`, `values-prod.yaml` for environments
   - Never commit secrets to Git

5. **Documentation**:
   - README in each repository
   - Document all values in `values.yaml`
   - Keep deployment guides updated

---

## 🚀 Quick Start Commands

### Create Source Repository
```bash
git init
git remote add origin https://github.com/YOUR_USERNAME/vprofile-source.git
git add .
git commit -m "Initial commit"
git push -u origin main
```

### Create Helm Chart Repository
```bash
git init
git remote add origin https://github.com/YOUR_USERNAME/vprofile-helm-charts.git
helm package helm-chart/vprofile
helm repo index . --url https://YOUR_USERNAME.github.io/vprofile-helm-charts
git add .
git commit -m "Initial Helm chart"
git push -u origin main
```

### Create ArgoCD Config Repository
```bash
git init
git remote add origin https://github.com/YOUR_USERNAME/vprofile-argocd-config.git
git add .
git commit -m "Initial ArgoCD config"
git push -u origin main
```

---

## 📚 Additional Resources

- [Helm Documentation](https://helm.sh/docs/)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Jenkins Pipeline Documentation](https://www.jenkins.io/doc/book/pipeline/)
- [GitHub Pages for Helm](https://helm.sh/docs/howto/chart_repository_sync_github_actions/)

---

**Recommendation**: Start with **Option 1 (Three Separate Repositories)** for better organization and scalability.

