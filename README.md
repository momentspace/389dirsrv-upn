# 389 Directory Server with UPN support Docker Image

This project provides a `Dockerfile` to build a container image of 389 Directory Server on Rocky Linux 9, with the `addn` plugin configured to allow User Principal Name (UPN) authentication (e.g., `user@example.com`).

## Files

- `Dockerfile`: The main file to build the Docker image.
- `setup.sh`: An entrypoint script that automates the entire setup process inside the container.
- `instance.inf`: The configuration file for creating the 389 DS instance. **You should change the `root_password` in this file.**
- `addn_plugin.ldif`: LDIF file to enable the `addn` plugin.
- `addn_mapping.ldif`: LDIF file that configures the UPN-to-DN mapping for `example.com`.

## How to Build

```bash
docker build -t 389ds-upn .
```

## How to Run

```bash
docker run --name my-ldap-server -p 389:389 -d 389ds-upn
```

The server will initialize and configure itself on the first start.
