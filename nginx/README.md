# Nginx config bundle for Nomad

This directory contains everything required to run nginx as a Nomad task without
relying on host-level `/etc/nginx` configuration or locally managed
certificates. The repo acts as the source of truth and can be mounted directly
into the container or allocation.

```
nginx/
├── nginx.conf            # entrypoint configuration passed via `-c`
├── conf.d/               # optional drop-in configs
├── sites-available/      # complete virtual host definitions (tracked)
├── sites-enabled/        # lightweight includes to enable specific sites
├── snippets/             # reusable config fragments
└── certs/                # mount real certificates here at runtime
```

## Running locally / in Nomad

Run nginx with this repo as the prefix so that all relative paths resolve:

```
nginx -p /path/to/repo/nginx -c nginx.conf
```

Inside Nomad you can use a `template` or `artifact` stanza to place the files
under `${NOMAD_TASK_DIR}/nginx` and start nginx with the same `-p` and `-c`
arguments. Mount real certificate material into the `certs/` subdirectories at
runtime (the `.gitignore` keeps secrets out of git).

## Certificates

Each site expects its certificate and private key under
`certs/<hostname>/{fullchain.pem,privkey.pem}`. Placeholders are not committed,
so either provide them through Nomad templates or mount a secret volume.
