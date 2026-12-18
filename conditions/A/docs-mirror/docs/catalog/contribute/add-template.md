# Add a template

> Create a template that meets the template standards, run local checks, and submit a pull request.

Use a similar template as a reference. Run local checks before submitting a pull request.

### Create the template files

Use a similar template as a reference to create `templates/<id>/template.yaml` and `manifests.yaml`. See [Template file format](https://oss.zeabur.com/docs/catalog/reference/template-format) for the file structure.

Don't list services in `template.yaml`. The catalog reads them from the Deployments, StatefulSets, Services, Ingresses and HTTPRoutes in `manifests.yaml`, so give each Service port a name. See [Services](https://oss.zeabur.com/docs/catalog/reference/template-format#services).

Use lowercase words separated by hyphens for the template ID, with a maximum length of 49 characters.

### Meet the template standards

Check the template against the [Template standards](https://oss.zeabur.com/docs/catalog/reference/template-standards):

- Pin image versions.
- Meet Restricted Pod Security requirements, or name the service in `security.baseline` with a risk that tells why.
- Add an ingress NetworkPolicy for services without a login feature.
- Set resource limits.
- Provide backups for stateful data.

### Add a test when needed

The default test installs the template, waits for its objects and checks cleanup. If the template needs inputs, setup objects or a functional check, add `crates/zeabur-catalog-e2e/src/templates/<id>.rs` and register it in `src/templates.rs`.

### Run local checks

`zeabur-catalog render <id>` uses the shared inputs declared by the template and the inputs from its Rust test. It checks the objects with the template lint and kubeconform.

Run the following commands:

```sh
cargo run -p zeabur-catalog -- check
cargo run -p zeabur-catalog -- render <id>
```

On a Linux machine or VM with Docker, run `nix develop -c scripts/ci/e2e.sh template::<id>`.

### Submit a pull request

Use `git commit -s` to create a commit with a sign-off, then submit a pull request.
