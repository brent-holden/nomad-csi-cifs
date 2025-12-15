# Nomad CSI CIFS/SMB Plugin

Nomad job definitions and volume configurations for the SMB/CIFS CSI driver.

## Overview

This repository provides ready-to-use Nomad job files for deploying the Kubernetes SIG Storage SMB CSI driver to HashiCorp Nomad, along with example volume configurations.

**Recommended image:** `registry.k8s.io/sig-storage/smbplugin:v1.19.1`

## Prerequisites

- [Nomad](https://developer.hashicorp.com/nomad/install) 1.5+ (CSI support)
- [Podman](https://podman.io/) or Docker runtime
- SMB/CIFS server with configured shares
- Network access from Nomad clients to the SMB server

## Quick Start

### 1. Deploy the CSI Plugin

```bash
# Clone this repository
git clone https://github.com/brent-holden/nomad-csi-cifs.git
cd nomad-csi-cifs

# Deploy the controller (runs on one node)
nomad job run jobs/csi-controller.nomad

# Deploy the node plugin (runs on all clients)
nomad job run jobs/csi-node.nomad

# Verify the plugin is healthy
nomad plugin status cifs
```

Expected output:
```
ID                   = cifs
Provider             = smb.csi.k8s.io
Version              = v1.19.1
Controllers Healthy  = 1
Controllers Expected = 1
Nodes Healthy        = 1
Nodes Expected       = 1
```

### 2. Register a Volume

```bash
# Copy and customize the example volume
cp volumes/example-volume.hcl volumes/my-data.hcl

# Edit with your SMB server details
# - Update secrets.username and secrets.password
# - Update context.source with your UNC path (//server/share)

# Register the volume with Nomad
nomad volume register volumes/my-data.hcl

# Verify the volume is available
nomad volume status
```

### 3. Use in a Job

```hcl
job "my-app" {
  # ...

  group "app" {
    volume "data" {
      type            = "csi"
      source          = "my-data"
      access_mode     = "multi-node-multi-writer"
      attachment_mode = "file-system"
    }

    task "app" {
      # ...

      volume_mount {
        volume      = "data"
        destination = "/data"
      }
    }
  }
}
```

## Directory Structure

```
nomad-csi-cifs/
├── jobs/
│   ├── csi-controller.nomad    # CSI controller plugin job
│   └── csi-node.nomad          # CSI node plugin job (system job)
├── volumes/
│   ├── example-volume.hcl      # Annotated example with all options
│   ├── media-volume.hcl        # Example for media libraries
│   └── backup-volume.hcl       # Example for backup storage (rsync-compatible)
└── README.md
```

## Volume Configuration

### Access Modes

| Mode | Description |
|------|-------------|
| `single-node-reader-only` | Read-only access from a single node |
| `single-node-writer` | Read-write access from a single node |
| `multi-node-reader-only` | Read-only access from multiple nodes |
| `multi-node-single-writer` | One writer, multiple readers across nodes |
| `multi-node-multi-writer` | Multiple writers across nodes |

### Mount Options

Common mount flags for CIFS:

| Flag | Description |
|------|-------------|
| `uid=N` | Set owner UID for all files |
| `gid=N` | Set owner GID for all files |
| `file_mode=0644` | Permission mode for files |
| `dir_mode=0755` | Permission mode for directories |
| `vers=3.0` | SMB protocol version |
| `cache=none` | Disable caching (recommended for rsync) |
| `nobrl` | Disable byte-range locks (recommended for rsync) |

## Plugin Configuration

### Customizing the Plugin

The job files use sensible defaults. To customize:

| Setting | Default | Description |
|---------|---------|-------------|
| `datacenters` | `["dc1"]` | Nomad datacenters to deploy to |
| `image` | `registry.k8s.io/sig-storage/smbplugin:v1.19.1` | CSI driver image |
| `--v=5` | 5 | Log verbosity (0-10) |
| `plugin_id` | `cifs` | CSI plugin ID (referenced by volumes) |

### Using Docker Instead of Podman

Change `driver = "podman"` to `driver = "docker"` in both job files.

## Troubleshooting

### Check Plugin Status

```bash
nomad plugin status cifs
```

### View Controller Logs

```bash
nomad alloc logs -job cifs-csi-controller
```

### View Node Plugin Logs

```bash
nomad alloc logs -job cifs-csi-node
```

### Volume Mount Issues

1. Verify the SMB share is accessible:
   ```bash
   smbclient -L //<server-ip> -U <username>
   ```

2. Check mount options are correct for your SMB server version

3. Ensure the Nomad client has the `cifs-utils` package installed

## Related Projects

- [nomad-mediaserver-infra](https://github.com/brent-holden/nomad-mediaserver-infra) - Ansible playbooks for complete media server infrastructure
- [nomad-mediaserver-packs](https://github.com/brent-holden/nomad-mediaserver-packs) - Nomad Pack templates for Plex and Jellyfin
- [Kubernetes SIG Storage SMB CSI Driver](https://github.com/kubernetes-sigs/csi-driver-smb) - Upstream driver project

## License

MIT
