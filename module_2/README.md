# Module 2: Working with Kubernetes Clusters, Nodes, and Deployments

This guide documents a complete hands-on session using `kind` (Kubernetes in Docker) and `kubectl` on Windows PowerShell. Each step includes the input command, expected output, and a brief explanation of what is happening.

---

## 1. Verify Installed Tools
Before creating a cluster, verify that `kind` and `kubectl` are installed and accessible in your terminal.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kind --version
```
**Output:**
```text
kind version 0.33.0
```
*What this does:* Checks the installed version of `kind` (Kubernetes in Docker).

---

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl version
```
**Output:**
```text
Client Version: v1.36.1
Kustomize Version: v5.8.1
Unable to connect to the server: dial tcp [::1]:8080: connectex: No connection could be made because the target machine actively refused it.
```
*What this does:* Displays the `kubectl` client version. The connection error is normal here because no local Kubernetes cluster has been created or configured yet.

---

## 2. Create a Local Kubernetes Cluster
Create a single-node Kubernetes cluster named `learn-cluster` using `kind`.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kind create cluster --name learn-cluster
```
**Output:**
```text
Creating cluster "learn-cluster" ...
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
Set kubectl context to "kind-learn-cluster"
You can now use your cluster with:

kubectl cluster-info --context kind-learn-cluster

Have a nice day! 👋
```
*What this does:* Provisions a Docker container acting as a Kubernetes control-plane node, configures networking (CNI) and storage classes, and automatically sets your `kubectl` context.

---

## 3. Inspect Cluster Nodes
Verify that the cluster node is running and check its detailed status.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl get nodes -o wide
```
**Output:**
```text
NAME                          STATUS   ROLES           AGE   VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                       KERNEL-VERSION                             CONTAINER-RUNTIME
learn-cluster-control-plane   Ready    control-plane   92s   v1.37.0   172.20.0.2    <none>        Debian GNU/Linux 13 (trixie)   6.6.87.2-microsoft-standard-WSL2 (amd64)   containerd://2.3.4
```
*What this does:* Lists all cluster nodes in wide format, showing node status (`Ready`), role, Kubernetes version, internal IP, OS image, and container runtime.

---

## 4. Check Initial Pods
Check running pods in the default namespace before creating any workloads.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl get pods
```
**Output:**
```text
No resources found in default namespace.
```
*What this does:* Lists pods in the default namespace. Initially, no user workloads exist.

---

## 5. Create Workloads (Deployments)
Deploy application containers (`mongo` database and `nginx` web server with 2 replicas) to the cluster.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl create deployment db-server --image=mongo
```
**Output:**
```text
deployment.apps/db-server created
```
*What this does:* Creates a Kubernetes deployment named `db-server` running MongoDB.

---

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl create deployment web-server --image=nginx --replicas=2
```
**Output:**
```text
deployment.apps/web-server created
```
*What this does:* Creates a deployment named `web-server` running NGINX with 2 replicated pods for high availability.

---

## 6. Monitor Pod Initialization and Readiness
Observe pods transitioning from creation to running status.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl get pods -o wide
```
**Output (While creating):**
```text
NAME                          READY   STATUS              RESTARTS   AGE   IP       NODE                          NOMINATED NODE   READINESS GATES
db-server-85dc8cf794-mrhhp    0/1     ContainerCreating   0          53s   <none>   learn-cluster-control-plane   <none>           <none>
web-server-674cbff9fd-5zhvx   0/1     ContainerCreating   0          24s   <none>   learn-cluster-control-plane   <none>           <none>
web-server-674cbff9fd-hff2c   0/1     ContainerCreating   0          24s   <none>   learn-cluster-control-plane   <none>           <none>
```
*What this does:* Shows pods being pulled and initialized (`ContainerCreating`).

**Input / Output (Once running):**
```text
NAME                          READY   STATUS    RESTARTS   AGE    IP           NODE                          NOMINATED NODE   READINESS GATES
db-server-85dc8cf794-mrhhp    1/1     Running   0          114s   10.244.0.5   learn-cluster-control-plane   <none>           <none>
web-server-674cbff9fd-5zhvx   1/1     Running   0          85s    10.244.0.7   learn-cluster-control-plane   <none>           <none>
web-server-674cbff9fd-hff2c   1/1     Running   0          85s    10.244.0.6   learn-cluster-control-plane   <none>           <none>
```
*What this does:* Confirms all three pods (1 MongoDB, 2 NGINX replicas) have successfully started and are in the `Running` state with assigned pod IPs.

---

## 7. Clean Up Deployments
Delete deployments one by one when they are no longer needed.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl delete deployment db-server
```
**Output:**
```text
deployment.apps "db-server" deleted from default namespace
```
*What this does:* Deletes the `db-server` deployment and its associated pod.

---

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl get pods -o wide
```
**Output:**
```text
NAME                          READY   STATUS    RESTARTS   AGE     IP           NODE                          NOMINATED NODE   READINESS GATES
web-server-674cbff9fd-5zhvx   1/1     Running   0          2m58s   10.244.0.7   learn-cluster-control-plane   <none>           <none>
web-server-674cbff9fd-hff2c   1/1     Running   0          2m58s   10.244.0.6   learn-cluster-control-plane   <none>           <none>
```
*What this does:* Verifies that only the `web-server` deployment pods remain running.

---

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kubectl delete deployment web-server
```
**Output:**
```text
deployment.apps "web-server" deleted from default namespace
```
*What this does:* Deletes the `web-server` deployment and its remaining replica pods.

---

## 8. Delete the Cluster
Tear down the local Kubernetes cluster when finished with your session.

**Input:**
```powershell
PS Kubernetes-Learn\module_2> kind delete cluster --name learn-cluster
```
**Output:**
```text
Deleting cluster "learn-cluster" ...
Deleted nodes: ["learn-cluster-control-plane"]
```
*What this does:* Destroys the `learn-cluster` Docker container and cleans up all associated cluster resources.
