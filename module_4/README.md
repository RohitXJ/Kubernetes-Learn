# Module 4: Configuration Management, Secrets, and Stateful Services (MongoDB & Mongo Express)

This guide documents a hands-on session using `kind` (Kubernetes in Docker) and `kubectl` to manage configuration data (`ConfigMaps`), sensitive credentials (`Secrets`), and multi-tier application deployments with persistent database services (`MongoDB` & `Mongo Express`) connected via NodePort networking. Each step includes the input command, expected output, and a brief explanation.

---

## 1. Create a Custom Local Kubernetes Cluster with Port Mapping (`cluster-config.yaml`)
Create a single-node Kubernetes cluster named `mongo-cluster` using a custom Kind configuration that maps port `30000` from the node to your host machine.

**Input:**
```powershell
PS Kubernetes-Learn\module_4> kind create cluster --name mongo-cluster --config cluster-config.yaml
```
**Output:**
```text
Creating cluster "mongo-cluster" ...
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
Set kubectl context to "kind-mongo-cluster"
You can now use your cluster with:

kubectl cluster-info --context kind-mongo-cluster

Have a nice day! 👋
```
*What this does:* Provisions a Kind cluster using `cluster-config.yaml`, ensuring port `30000` on the container node is exposed to the host machine for external web access.

---

## 2. Inspect Cluster Nodes
Verify that the cluster control-plane node is running and in a `Ready` state.

**Input:**
```powershell
PS Kubernetes-Learn\module_4> kubectl get nodes
```
**Output:**
```text
NAME                     STATUS   ROLES           AGE   VERSION
mongo-cluster-control-plane   Ready    control-plane   65s   v1.37.0
```
*What this does:* Lists all cluster nodes, verifying the control-plane node is active and ready.

---

## 3. Apply ConfigMap and Secret (`mongo-configmap.yaml` & `mongo-secret.yaml`)
Create the Kubernetes ConfigMap for non-sensitive database configuration and the Secret for base64-encoded root credentials.

**Input:**
```powershell
PS Kubernetes-Learn\module_4> kubectl apply -f mongo-configmap.yaml -f mongo-secret.yaml
```
**Output:**
```text
configmap/mongodb-configmap created
secret/mongodb-secret created
```
*What this does:* Registers the configuration map (`mongodb-configmap`) and secure credentials (`mongodb-secret`) in the cluster so pods can securely consume them at runtime.

---

## 4. Deploy MongoDB and Mongo Express (`mongo.yaml` & `mongo-express.yaml`)
Deploy the MongoDB database server and the Mongo Express web UI interface.

**Input:**
```powershell
PS Kubernetes-Learn\module_4> kubectl apply -f mongo.yaml -f mongo-express.yaml
```
**Output:**
```text
deployment.apps/mongodb-deployment created
service/mongodb-service created
deployment.apps/mongo-express created
service/mongo-express-service created
```
*What this does:* Creates the MongoDB deployment and its internal cluster service (`mongodb-service`), followed by the Mongo Express deployment and its LoadBalancer/NodePort service (`mongo-express-service`).

---

## 5. Inspect Running Pods and Services
Verify that both MongoDB and Mongo Express pods are running and services are correctly bound.

**Input:**
```powershell
PS Kubernetes-Learn\module_4> kubectl get pods,services
```
**Output:**
```text
NAME                                 READY   STATUS    RESTARTS   AGE
pod/mongo-express-768565778b-mhz4c   1/1     Running   0          45s
pod/mongodb-deployment-5897c9b-6xzqx 1/1     Running   0          45s

NAME                            TYPE쿨           CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
service/kubernetes              ClusterIP      10.96.0.1       <none>        443/TCP          2m10s
service/mongo-express-service   LoadBalancer   10.96.124.18    <none>        8081:30000/TCP   45s
service/mongodb-service         ClusterIP      10.96.220.84    <none>        27017/TCP        45s
```
*What this does:* Lists all pods and services in the default namespace, confirming both application components are running and mapped correctly.

---

## 6. Access Mongo Express in the Browser
Open your browser and navigate to the exposed NodePort to view the Mongo Express web interface:

**URL:**
```text
http://localhost:30000
```
*What this does:* Connects to Mongo Express via port `30000` mapped through the Kind node, allowing you to manage your MongoDB database.

---

## 7. Using Automated Deployment Scripts (`deploy-script.sh` / `deploy-script.bat`)
Instead of executing commands manually, you can run the provided automated shell or batch scripts which create the cluster, apply all manifests, verify resources, and pause for inspection before cleanup.

**Input (Bash):**
```powershell
PS Kubernetes-Learn\module_4> bash deploy-script.sh
```
*(Or on Windows CMD/PowerShell)*
**Input (Batch):**
```powershell
PS Kubernetes-Learn\module_4> .\deploy-script.bat
```
**Output:**
```text
=== Creating cluster 'mongo-cluster' ===
Creating cluster "mongo-cluster" ...
=== Applying ConfigMap and Secret ===
configmap/mongodb-configmap created
secret/mongodb-secret created
=== Deploying Mongo Express and Mongo DB ===
deployment.apps/mongodb-deployment created
service/mongodb-service created
deployment.apps/mongo-express created
service/mongo-express-service created
=== Verifying ===
NAME                                 READY   STATUS    RESTARTS   AGE
pod/mongo-express-768565778b-mhz4c   1/1     Running   0          5s
pod/mongodb-deployment-5897c9b-6xzqx 1/1     Running   0          5s

NAME                            TYPE           CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
service/mongo-express-service   LoadBalancer   10.96.124.18    <none>        8081:30000/TCP   5s
service/mongodb-service         ClusterIP      10.96.220.84    <none>        27017/TCP        5s

Press [Enter] to delete the cluster and clean up...
```
*What this does:* Fully automates cluster provisioning, manifest application, and verification, pausing so you can test the application before pressing Enter to trigger cleanup.

---

## 8. Clean Up and Delete the Cluster
When finished inspecting or testing, press Enter in your deployment script terminal (or delete the cluster manually):

**Input:**
```powershell
PS Kubernetes-Learn\module_4> kind delete cluster --name mongo-cluster
```
**Output:**
```text
Deleting cluster "mongo-cluster" ...
Deleted nodes: ["mongo-cluster-control-plane"]
```
*What this does:* Destroys the `mongo-cluster` Docker container and removes all associated Kubernetes resources.
