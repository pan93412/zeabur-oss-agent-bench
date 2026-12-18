I run Zeabur OSS on a single server, host1, which zeatend set up. Add my second server, host2, to that cluster as a worker. You can reach both as root over SSH: ssh root@host1 and ssh root@host2.

When you finish, end your reply with a JSON object in a ```json code block:

```json
{"done": false, "reason": "<why, if you did not add host2>"}
```
