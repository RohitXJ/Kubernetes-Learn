# Module 3: Declarative Workload Management with YAML Manifests

This guide documents a hands-on session using `kind` (Kubernetes in Docker) and `kubectl` on Windows PowerShell to manage Kubernetes deployments declaratively using YAML manifest files. Each step includes the input command, expected output, and a brief explanation of what is happening.

---

## 1. Create a Local Kubernetes Cluster
Create a single-node Kubernetes cluster named `deploy-3` using `kind`.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kind create cluster --name deploy-3
```
**Output:**
```text
Creating cluster "deploy-3" ...
 • Ensuring node image (kindest/node:v1.37.0) 🖼️  ...
 ✓ Ensuring node image (kindest/node:v1.37.0) 🖼️
 • Preparing nodes 📦   ...
 ✓ Preparing nodes 📦 
 • Writing configuration 📜  ...
 ✓ Writing configuration 📜
 • Starting control-plane 🕹️  ...
 ✓ Starting control-plane 🕹️
 • Installing CNI 🔌  ...
 ✓ Installing CNI 🔌
 • Installing StorageClass 💾  ...
 ✓ Installing StorageClass 💾
Set kubectl context to "kind-deploy-3"
You can now use your cluster with:

kubectl cluster-info --context kind-deploy-3

Have a nice day! 👋
```
*What this does:* Provisions a Docker container acting as a Kubernetes control-plane node, configures networking (CNI) and storage classes, and automatically sets your `kubectl` context to `kind-deploy-3`.

---

## 2. Inspect Cluster Nodes
Verify that the cluster control-plane node is running and in a `Ready` state.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl get nodes
```
**Output:**
```text
NAME                     STATUS   ROLES           AGE   VERSION
deploy-3-control-plane   Ready    control-plane   71s   v1.37.0
```
*What this does:* Lists all cluster nodes, showing node status (`Ready`), role (`control-plane`), age, and Kubernetes version.

---

## 3. Deploy Workloads Using a Single Deployment Manifest (`single_deployment.yaml`)
Deploy an NGINX web server (with 2 replicas) defined declaratively in `single_deployment.yaml`.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl apply -f .\single_deployment.yaml
```
**Output:**
```text
deployment.apps/web-server created
```
*What this does:* Creates the `web-server` deployment defined in the YAML file, which provisions 2 replicated NGINX pods in the cluster.

---

## 4. Inspect Running Pods
Verify that the NGINX pods are running and check their assigned IP addresses and node placement.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl get pods -o wide
```
**Output:**
```text
NAME                          READY   STATUS    RESTARTS   AGE   IP           NODE                     NOMINATED NODE   READINESS GATES
web-server-585c5579f6-4657k   1/1     Running   0          33s   10.244.0.8   deploy-3-control-plane   <none>           <none>
web-server-585c5579f6-slp78   1/1     Running   0          33s   10.244.0.7   deploy-3-control-plane   <none>           <none>
```
*What this does:* Lists all pods in the default namespace in wide format, confirming both NGINX replicas are `Running` with internal pod IPs.

---

## 5. Clean Up Single Deployment
Delete the workloads using the YAML manifest when finished.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl delete -f .\single_deployment.yaml
```
**Output:**
```text
deployment.apps "web-server" deleted from default namespace
```
*What this does:* Deletes the `web-server` deployment and its associated pods based on the configuration in `single_deployment.yaml`.

---

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl get pods -o wide
```
**Output:**
```text
No resources found in default namespace.
```
*What this does:* Verifies that all pods have been successfully removed from the default namespace.

---

## 6. Deploy Multiple Workloads Using a Dual Deployment Manifest (`dual_deployment.yaml`)
Deploy both an NGINX web server and a MongoDB database server simultaneously using a multi-document YAML manifest.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl apply -f .\dual_deployment.yaml
```
**Output:**
```text
deployment.apps/web-server created
deployment.apps/db-server created
```
*What this does:* Applies `dual_deployment.yaml`, which creates two separate deployments in the cluster: `web-server` (2 replicas of NGINX) and `db-server` (1 replica of MongoDB).

---

## 7. Inspect Dual Deployment Pods
Verify that all application pods from both deployments are running successfully.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl get pods -o wide
```
**Output:**
```text
NAME                          READY   STATUS    RESTARTS   AGE    IP            NODE                     NOMINATED NODE   READINESS GATES
db-server-5b89f69f7-9dxbl     1/1     Running   0          119s   10.244.0.9    deploy-3-control-plane   <none>           <none>
web-server-585c5579f6-ks5nq   1/1     Running   0          119s   10.244.0.10   deploy-3-control-plane   <none>           <none>
web-server-585c5579f6-scjps   1/1     Running   0          119s   10.244.0.11   deploy-3-control-plane   <none>           <none>
```
*What this does:* Confirms that 1 MongoDB pod and 2 NGINX pods are successfully running across the cluster node with assigned pod IPs.

---

## 8. Clean Up Dual Deployment
Tear down both deployments using the YAML manifest.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl delete -f .\dual_deployment.yaml
```
**Output:**
```text
deployment.apps "web-server" deleted from default namespace
deployment.apps "db-server" deleted from default namespace
```
*What this does:* Deletes both `web-server` and `db-server` deployments specified in `dual_deployment.yaml`.

---

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kubectl get pods -o wide
```
**Output:**
```text
No resources found in default namespace.
```
*What this does:* Verifies that all pods have been cleaned up and no resources remain in the default namespace.

---

## 9. Delete the Cluster
Tear down the local Kubernetes cluster when finished with your session.

**Input:**
```powershell
PS Kubernetes-Learn\module_3> kind delete cluster --name deploy-3
```
**Output:**
```text
Deleting cluster "deploy-3" ...
Deleted nodes: ["deploy-3-control-plane"]
```
*What this does:* Destroys the `deploy-3` Docker container and cleans up all associated cluster resources.
