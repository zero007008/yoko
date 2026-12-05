# Yoko SFTP Server

A small OpenSSH SFTP-only server designed for Railway or another Docker host.

## Features

- SFTP over SSH (one public TCP port)
- Password authentication configured through environment variables
- Chroot isolation: the account can access only its own upload folder
- Persistent files when `/data` is mounted to a persistent volume
- No shell access, SSH tunnelling, or root login

## Deploy

Deploy this repository as a Docker service.

Attach a persistent volume at:

```text
/data
```

Set these service variables:

| Variable | Example | Required |
| --- | --- | --- |
| `SFTP_USER` | `yoko` | No (defaults to `yoko`) |
| `SFTP_PASSWORD` | A unique long password | Yes |
| `SFTP_UID` | `1000` | No |
| `SFTP_GID` | `1000` | No |
| `DATA_DIR` | `/data` | No |

Expose TCP application port `22` using the host's TCP proxy feature.

## Connect

Use the public TCP proxy hostname and port shown by the hosting provider:

```bash
sftp -P PORT SFTP_USER@HOST
```

The initial directory is `/upload`. Use `put filename` to upload and `get filename` to download.

Example:

```text
sftp> pwd
sftp> ls
sftp> put photo.jpg
sftp> get photo.jpg
sftp> exit
```

On Android, Termux can use the OpenSSH client:

```bash
pkg install openssh
sftp -P PORT yoko@HOST
```

## Security notes

- Use a unique password that is not used anywhere else.
- Keep the repository free of passwords, private keys, and tokens.
- Verify the SSH host-key fingerprint on first connection.
- Anyone with valid credentials can access the account's upload folder.
