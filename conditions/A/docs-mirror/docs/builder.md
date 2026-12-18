# Get started with Zeabur Builder

> Push your code to GitHub and it is built and deployed. Use Zeabur Builder through Zeabur OSS, or on its own to build images from Git with BuildKit.

Zeabur Builder turns a Git repository into an image that can run. It finds the language your code is in with [Railpack](https://railpack.com) (Node.js, Python, Go, PHP, Ruby, Java, Rust, Elixir, Deno, .NET, Gleam, C++, Zig, static sites and shell scripts), builds your Dockerfile, or has a model write one with the [AI builder](https://oss.zeabur.com/docs/builder/builds/ai-builder), and builds again when the branch changes.

For a small server, [build on GitHub Actions](https://oss.zeabur.com/docs/builder/github-actions/quickstart) and deploy the resulting image. You can skip the cluster installation.

## I use Zeabur OSS

To build from Git on your own server, install the Builder component in Zeabur OSS.

- Zeabur Builder is a component from the Zeabur Catalog. If your cluster doesn't have it, open **Cluster** → **Components**, find Zeabur Builder and click **Install**. See [View and install cluster components](https://oss.zeabur.com/docs/zeabur/cluster/components).
- To deploy from Git, open a project and select **Add** → **Deploy from Git**. See [Build and deploy a service from Git](https://oss.zeabur.com/docs/zeabur/deploy/git).

The rest of Zeabur OSS, from installing it on a server to running your services, is in the [Zeabur OSS documentation](https://oss.zeabur.com/docs/zeabur).

## I use Zeabur Builder on its own

Zeabur Builder is a Kubernetes operator. You create a `Build` that points to a Git repository. Zeabur Builder builds an image for each new commit, pushes the image to a registry, and writes `<repository>:<tag>@<digest>` to `status.latestImage` for your rollout tool.

Zeabur Builder only builds images. Your pipeline, deployment tool, and log collector handle testing, deployment, and log storage.

> The API is `v1alpha1`. Read the [changelog](https://github.com/zeabur-oss/builder/blob/v0.3.8/CHANGELOG.md) before you upgrade.

### Get started

Install the controller with the Helm chart, then create your first `Build`. Each step ends with a command that checks it worked.

- [Install](https://oss.zeabur.com/docs/builder/get-started/install)
- [Create your first Build](https://oss.zeabur.com/docs/builder/get-started/first-build)

### Manage Builds

- [Trigger builds](https://oss.zeabur.com/docs/builder/builds/triggers): Polling, push webhooks, and manual rebuilds.
- [Private repositories](https://oss.zeabur.com/docs/builder/builds/private-repos): Use `credentialsRef` or a GitHub App.
- [Build from an uploaded folder](https://oss.zeabur.com/docs/builder/builds/archive-source): Build without Git.
- [Deploy built images](https://oss.zeabur.com/docs/builder/builds/rollout): Tags and Keel notifications.
- [Push to external registries](https://oss.zeabur.com/docs/builder/builds/external-registries)
- [Run builds on a build node](https://oss.zeabur.com/docs/builder/builds/build-nodes)
- [Build with the AI builder](https://oss.zeabur.com/docs/builder/builds/ai-builder): When there is no Dockerfile and Railpack can't build it, a model writes one, and later runs reuse it.

### Operate the cluster

- [Registry tokens](https://oss.zeabur.com/docs/builder/operations/registry-tokens): Tokens, uploads, cleanup, and key rotation.
- [Controller permissions](https://oss.zeabur.com/docs/builder/operations/controller-permissions): Treat the controller as a cluster administrator.
- [Release artifacts and verification](https://oss.zeabur.com/docs/builder/operations/releases)

### Understand how it works

- [How it works](https://oss.zeabur.com/docs/builder/reference/how-it-works)
- [Security and trust model](https://oss.zeabur.com/docs/builder/reference/security): buildkitd runs with broad capabilities; read this before you let people you don't trust build.
- [Run the AI builder outside a cluster](https://oss.zeabur.com/docs/builder/reference/ai-dockerfile): Run the agent yourself and read what it reports.
