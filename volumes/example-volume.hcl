# Example CSI Volume Configuration
#
# This is a template for registering a CIFS/SMB volume with Nomad.
# Copy this file, customize the values, and register with:
#   nomad volume register volumes/my-volume.hcl
#
# Required changes:
#   - id/name: Unique identifier for this volume
#   - secrets.username: SMB/CIFS username
#   - secrets.password: SMB/CIFS password
#   - context.source: UNC path to the share (//server/share)
#
# Optional changes:
#   - mount_options.mount_flags: Adjust uid/gid for your environment
#   - capability.access_mode: See access modes below

id        = "my-volume"
name      = "my-volume"
type      = "csi"
plugin_id = "cifs"

capability {
  # Access modes:
  #   single-node-reader-only    - Read-only, single node
  #   single-node-writer         - Read-write, single node
  #   multi-node-reader-only     - Read-only, multiple nodes
  #   multi-node-single-writer   - One writer, multiple readers
  #   multi-node-multi-writer    - Multiple writers (use with caution)
  access_mode     = "multi-node-multi-writer"
  attachment_mode = "file-system"
}

mount_options {
  fs_type = "cifs"
  # Common mount flags:
  #   uid/gid       - Owner UID/GID for mounted files
  #   file_mode     - Permission mode for files
  #   dir_mode      - Permission mode for directories
  #   vers          - SMB protocol version (2.0, 2.1, 3.0, 3.1.1)
  #   cache=none    - Disable caching (useful for rsync)
  #   nobrl         - Disable byte-range locks (useful for rsync)
  mount_flags = ["uid=1000", "gid=1000", "file_mode=0644", "dir_mode=0755", "vers=3.0"]
}

secrets {
  username = "<YOUR-USERNAME>"
  password = "<YOUR-PASSWORD>"
}

context {
  # UNC path to the SMB share
  source = "//<YOUR-SERVER-IP>/<YOUR-SHARE-NAME>"
}
