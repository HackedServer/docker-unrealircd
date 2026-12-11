# docker-unrealircd
Docker image for [UnrealIRCd 6](https://www.unrealircd.org/), automatically built and published to GHCR whenever a new stable release is available.

## Image

```
ghcr.io/hackedserver/docker-unrealircd:latest
```

## Usage

### docker run

```bash
docker run -d \
  -p 6667:6667 \
  -p 6697:6697 \
  -v ./unrealircd.conf:/home/ircd/unrealircd/conf/unrealircd.conf:ro \
  ghcr.io/hackedserver/docker-unrealircd:latest
```

### docker-compose

See [docker-compose.example.yml](docker-compose.example.yml).

### Build with optional modules

The published image does not include third-party modules. To add modules from
the [UnrealIRCd module catalog](https://modules.unrealircd.org/), build from this
repository with `UNREALIRCD_MODULES` set to a space-separated list of module
names. Set `UNREALIRCD_URL` to the source tarball URL for the
[UnrealIRCd release](https://www.unrealircd.org/downloads/) you want to build.

```bash
docker build -t unrealircd:filehost \
  --build-arg UNREALIRCD_URL="$UNREALIRCD_URL" \
  --build-arg UNREALIRCD_MODULES="third/filehost" .
```

For Compose, replace the default `image:` line with the commented local-build
example and run `docker compose -f docker-compose.example.yml up -d --build`
with `UNREALIRCD_URL` set. Omit `UNREALIRCD_MODULES` or leave it empty to build
without extra modules.

Installing a module does not enable it. Add its `loadmodule` directive and any
module settings to the `unrealircd.conf` you mount into the container. For example:

```conf
loadmodule "third/filehost";

filehosts {
    host "https://uploads.example.org/";
};
```

`third/filehost` advertises the URL to IRC clients; it does not host uploads.

### Running other commands

The entrypoint is `./unrealircd`, so you can pass any subcommand:

```bash
docker run --rm -it ghcr.io/hackedserver/docker-unrealircd:latest help
docker run --rm -it ghcr.io/hackedserver/docker-unrealircd:latest version
docker run --rm -it ghcr.io/hackedserver/docker-unrealircd:latest rehash
docker run --rm -it ghcr.io/hackedserver/docker-unrealircd:latest reloadtls
```

## Configuration

Mount your config file to `/home/ircd/unrealircd/conf/unrealircd.conf`.

For a starting point, see the [official example config](https://github.com/unrealircd/unrealircd/blob/unreal60_dev/doc/conf/examples/example.conf).
