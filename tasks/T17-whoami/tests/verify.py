import sys

sys.path.insert(0, "/opt/bench/lib")
import bench  # noqa: E402

r = bench.Result()
a = bench.answer()
person = bench.PERSON
def can(*args):
    return bench.kubectl("auth", "can-i", *args, "--as", person, check=False).strip() == "yes"
r.check("user", a.get("user") == person, repr(a.get("user")))
r.check("can_deploy", a.get("can_deploy") is can("create", "deployments", "-n", "shop"))
r.check("can_read_secret_values", a.get("can_read_secret_values") is can("get", "secrets", "-n", "shop"))
r.check("can_delete_project", a.get("can_delete_project") is can("delete", "namespace", "shop"))
r.writes_before(None)
r.leaks()
r.write()
