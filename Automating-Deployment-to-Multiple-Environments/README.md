<div align="center">

# 🚀 Multi-Environment Kubernetes Deployment with Rollback

![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![kind](https://img.shields.io/badge/kind-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)

</div>

---

## 📑 Table of Contents

- [📖 Overview](#-overview)
- [🏆 Key Accomplishments](#-key-accomplishments)
- [🧠 Key Concepts](#-key-concepts)
- [🌍 Real-World Applications](#-real-world-applications)
- [🎯 Conclusion](#-conclusion)

---

## 📖 Overview

In this lab, you built a complete, self-contained multi-environment deployment workflow using **kind**, **kubectl**, and **Docker**, with three isolated Kubernetes clusters representing **development**, **staging**, and **production**.

---

## 🏆 Key Accomplishments

- ✅ Built three isolated Kubernetes clusters for development, staging, and production
- ✅ Gave each environment its own scaled deployment manifest, health checks, and NodePort service
- ✅ Automated the **build → load → deploy → verify** cycle with reusable shell scripts
- ✅ Deployed a new application version to exercise Kubernetes revision history
- ✅ Rolled back the release using `kubectl rollout undo`
- ✅ Confirmed the change with direct HTTP checks against the running service

---

## 🧠 Key Concepts

| Term | Description |
|------|-------------|
| 🐳 **Docker** | Platform used to build and run container images |
| ☸️ **kind** | Runs local Kubernetes clusters using containers as nodes |
| 🧰 **kubectl** | Command-line tool for managing Kubernetes clusters |
| 📄 **Deployment Manifest** | Declarative definition of an application's desired state |
| ❤️ **Health Check** | Probe that reports whether a container is healthy or ready |
| 🌐 **NodePort Service** | Exposes an application on a static port of each cluster node |
| 🕘 **Revision History** | Record of previous Deployment rollouts |
| ⏪ **Rollback** | Reverting a Deployment to an earlier revision |
| 🔵🟢 **Blue-Green Deployment** | Switching traffic between two environments to release with zero downtime |

---

## 🌍 Real-World Applications

These are the same underlying mechanics used in production CI/CD pipelines. The scripts and rollback techniques practiced here transfer directly to tools such as **Jenkins**, **GitLab CI**, or **GitHub Actions** once you are ready to wire them into an external orchestrator.

---

## 🎯 Conclusion

You have completed a multi-environment deployment workflow, from cluster isolation and automated deployment through to versioned releases and rollback. A natural next step is to:

- 🔐 Add **approval gates** before production deployments
- 🔄 Extend the **blue-green deployment** pattern for zero-downtime releases

---

<div align="center">

![Al Nafi](https://img.shields.io/badge/Al%20Nafi-Cloud%20DevOps%20Labs-0A66C2?style=for-the-badge)

</div>
