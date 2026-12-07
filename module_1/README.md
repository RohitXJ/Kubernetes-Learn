# Setting up Kubernetes Environment on Windows (PowerShell)

This guide walks through installing all necessary tools to run Kubernetes locally using **kind** (Kubernetes in Docker) on Windows via PowerShell.

---

## Prerequisites

Before installing `kind` and `kubectl`, your Windows machine needs a container runtime and WSL 2:

1. **Windows Subsystem for Linux 2 (WSL 2)**:
   Open PowerShell as Administrator and run:
   ```powershell
   wsl --install
   ```
   *(Restart your computer if prompted).*

2. **Docker Desktop**:
   - Download and install [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop/).
   - Ensure the **WSL 2 backend** is enabled during setup.
   - Start Docker Desktop and ensure it is running.

---

## Installing Tools via PowerShell

Modern Windows 10 and 11 include **winget** (Windows Package Manager), which makes installing `kubectl` and `kind` trivial. Open **PowerShell** (normal user or administrator) and run the following commands:

### 1. Install `kubectl` (Kubernetes CLI)
```powershell
winget install Kubernetes.kubectl
```
*Alternative (Manual download)*:
```powershell
$version = (Invoke-RestMethod -Uri "https://dl.k8s.io/release/stable.txt").Trim()
Invoke-WebRequest -Uri "https://dl.k8s.io/release/$version/bin/windows/amd64/kubectl.exe" -OutFile "$env:USERPROFILE\kubectl.exe"
# Add to PATH if needed or place in a directory already in PATH.
```

### 2. Install `kind` (Kubernetes in Docker)
```powershell
winget install Kubernetes.kind
```
*Alternative (Manual download)*:
```powershell
Invoke-WebRequest -Uri "https://github.com/kubernetes-sigs/kind/releases/latest/download/kind-windows-amd64.exe" -OutFile "$env:USERPROFILE\kind.exe"
```

> **Note**: After installing via `winget`, close and reopen your PowerShell terminal so your system `PATH` updates.

---

## Verification

Verify that all components are correctly installed and operational:

1. **Check Docker / WSL 2**:
   ```powershell
   docker version
   ```

2. **Check `kubectl`**:
   ```powershell
   kubectl version --client
   ```

3. **Check `kind`**:
   ```powershell
   kind version
   ```