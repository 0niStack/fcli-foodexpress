# fcli-foodexpress

Run **Fortify CLI (fcli)** in a container against
[Kheav-Kienghok/foodexpress-api](https://github.com/Kheav-Kienghok/foodexpress-api)
using **Docker Compose**, **Podman Compose**, or plain **`podman run`**.

## Layout
```
docker-compose.yml     fcli service + fcli_session volume
.env.example           copy to .env
Makefile               login / appversion / scan / upload / issues / report
scripts/fcli-podman.sh plain podman run wrapper
out/                   reports and packages (mounted at /out)
target/                cloned foodexpress-api (mounted read-only at /work)
```

## Setup
```bash
make init        # creates .env  -> edit SSC_URL, SSC_USER, SSC_PASS, SC_CLIENT_TOKEN
make clone       # clones foodexpress-api into ./target
make version     # sanity check
```

## Docker Compose
```bash
make login
make appversion
make issues
make report      # ./out/FoodExpressAPI-Report.pdf
make logout
```

## Podman
Plain podman (no compose needed):
```bash
make RUNTIME=podman login
make RUNTIME=podman appversion
# or directly:
./scripts/fcli-podman.sh ssc issue list --appversion "FoodExpressAPI:1.0"
```
Podman compose:
```bash
make COMPOSE="podman compose" login
```
Notes:
- Image is fully qualified (`docker.io/...`) so Podman needs no registry prompt.
- `:Z` on mounts handles SELinux (Fedora/RHEL/Alma). Harmless elsewhere.
- Rootless Podman: files written to `./out` are owned by your user.

## Scanning
fcli does **not** build scan packages itself.
- **ScanCentral SAST:** create a package with the ScanCentral client
  (`scancentral package -bt none -o out/package.zip` from `./target`), then
  `make scan PACKAGE=out/package.zip`.
- **Local FPR:** produce `results.fpr` elsewhere, put it in `./out`, then
  `make upload FPR=out/results.fpr`.

## Security
- `.env` is in `.gitignore`. Never commit credentials.
- Passwords appear in the process args of `make login`; use a CI secret store
  or a dedicated SSC user/token for shared machines.
- Session lives in the `fcli_session` volume; `make logout` then `make clean` removes it.
