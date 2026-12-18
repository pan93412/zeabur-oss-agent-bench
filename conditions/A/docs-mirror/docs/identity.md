# Get started with Zeabur Identity

> Everyone signs in with their own account, by passkey, GitHub, Google, an OpenID provider or a password. Use Zeabur Identity through Zeabur OSS, or on its own to sign in to kubectl.

Zeabur Identity is the sign-in for your cluster. Each person signs in with their own account, using a passkey, GitHub, Google, your company's OpenID provider or a password, and gets a token that lasts a few minutes. Admins need two factors by default. Nobody shares an admin password or an admin kubeconfig.

## I use Zeabur OSS

The sign-in page of Zeabur OSS is Zeabur Identity, so a cluster that runs Zeabur OSS already has it. You manage people in Zeabur OSS:

- To invite people and choose which projects they can open, use **Members**. See [Invite members and assign project permissions](https://oss.zeabur.com/docs/zeabur/cluster/members).
- To set up Zeabur OSS on a cluster, one `helm install` installs Zeabur OSS and Zeabur Identity together. See [Install Zeabur OSS in an existing cluster](https://oss.zeabur.com/docs/zeabur/install/existing-cluster).

To move from Zeabur to your own server, or for anything else about Zeabur OSS, see the [Zeabur OSS documentation](https://oss.zeabur.com/docs/zeabur).

## I use Zeabur Identity on its own

Zeabur Identity replaces the admin kubeconfig that never expires. `kubectl` opens a browser, you sign in, and kube-apiserver checks the short-lived token on every request. Users, credentials, and clients are Kubernetes objects in the `zeabur-identity` Namespace, with no database.

### Get started

Each step ends with a command that checks it worked.

- [Install on k3s on Ubuntu and sign in to kubectl](https://oss.zeabur.com/docs/identity/get-started/quickstart): Install k3s and Zeabur Identity on a new server, set up the first admin, and sign in from your computer.
- [Install Zeabur Identity on an existing cluster](https://oss.zeabur.com/docs/identity/get-started/existing-cluster): Bring a cluster-admin kubeconfig and an HTTPS Issuer URL.

### People and apps

- [Add and manage users](https://oss.zeabur.com/docs/identity/users/manage-users): Invite teammates, adjust groups, and add a second passkey.
- [Admin accounts and sessions](https://oss.zeabur.com/docs/identity/users/admin-sessions): Choose how admins sign in and how long sessions last.
- [Sign out users, recover accounts, and remove users](https://oss.zeabur.com/docs/identity/users/offboarding)
- [Add an upstream sign-in](https://oss.zeabur.com/docs/identity/users/upstream-sign-in): Let users sign in with GitHub, Google or an OpenID provider such as Keycloak.
- [Sync users from a directory](https://oss.zeabur.com/docs/identity/users/provisioning)
- [Register clients](https://oss.zeabur.com/docs/identity/users/clients): Use Zeabur Identity to sign in to Grafana and Argo CD, too.

### Keep access when something goes wrong

- [Keep an access path that bypasses Zeabur Identity](https://oss.zeabur.com/docs/identity/operations/emergency-access)
- [Back up and restore](https://oss.zeabur.com/docs/identity/operations/backup-restore)
- [Upgrade and roll back](https://oss.zeabur.com/docs/identity/operations/upgrade)

### Understand how it works

- [Architecture](https://oss.zeabur.com/docs/identity/reference/architecture)
- [Specification conformance](https://oss.zeabur.com/docs/identity/reference/conformance)
- [Release files and verification](https://oss.zeabur.com/docs/identity/reference/releases)
- [Security and support policy](https://oss.zeabur.com/docs/identity/reference/security)
