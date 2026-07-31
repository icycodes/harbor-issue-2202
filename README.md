# Test Harbor: task.toml environment variables not loaded with `--extra-docker-compose`

**UPDATE**: This issue has been resolved in v0.19.0.

---

This repository contains a minimal task that reproduces an issue where environment variables defined in `task.toml` are not loaded when using the `--extra-docker-compose` flag.

Issue Link: https://github.com/harbor-framework/harbor/issues/2202

## Files

- `tasks/hello_world` — minimal task. `solution/solve.sh` contains a single line: `env | grep MY_ENV > /app/env.txt`.
- `docker-compose.yaml` — an empty Docker Compose file.
- `run.sh` — runs the example task using the default Docker environment and the default oracle agent (which runs `solution/solve.sh`).
- `run-with-extra-compose.sh` — runs the same task with the `--extra-docker-compose` flag.
- `jobs/` — contains pre-run results using Harbor v0.17.1 for `run.sh` and `run-with-extra-compose.sh`. The output shows `MY_ENV=test` in `jobs/2026-07-06__01-32-32/hello_world__Y8kCQjw/artifacts/app/env.txt`, but not in `jobs/2026-07-06__01-33-51/hello_world__HN6bASe/artifacts/app/env.txt`.

## Reproduce

Install Harbor and run `run.sh` and `run-with-extra-compose.sh`.

## Issue

When using `--extra-docker-compose`, task-scoped environment variables declared in `task.toml` are not loaded into the container.
Tested with Harbor v0.17.1, v0.16.1 and v0.13.2 — the behavior is identical.

## Details

1. In [`environment/base.py#L274`](https://github.com/harbor-framework/harbor/blob/1d6c38512b2154168a5a4db75a48957ae0fbd807/src/harbor/environments/base.py#L274), when `_uses_compose` is true, the logic that resolves `_persistent_env` is skipped.
2. In [`environments/docker/docker.py#L253`](https://github.com/harbor-framework/harbor/blob/1d6c38512b2154168a5a4db75a48957ae0fbd807/src/harbor/environments/docker/docker.py#L253), when `_uses_compose` is true, `_compose_task_env` is set but later included as the `env` argument to `asyncio.create_subprocess_exec` inside `_run_docker_compose_command`. It is not formatted as `-e` flags and therefore is not passed to the Docker Compose command as environment variables.
