# Backup Volume Example
#
# A volume configuration optimized for backup storage.
# Includes mount options for rsync compatibility (cache=none, nobrl).
#
# Register with: nomad volume register volumes/backup-volume.hcl

id        = "backup-drive"
name      = "backup-drive"
type      = "csi"
plugin_id = "cifs"

capability {
  access_mode     = "multi-node-multi-writer"
  attachment_mode = "file-system"
}

mount_options {
  fs_type = "cifs"
  # cache=none and nobrl are recommended for rsync operations
  mount_flags = ["uid=1002", "gid=1001", "file_mode=0644", "dir_mode=0755", "vers=3.0", "cache=none", "nobrl"]
}

secrets {
  username = "<YOUR-USERNAME>"
  password = "<YOUR-PASSWORD>"
}

context {
  source = "//<YOUR-SERVER-IP>/backups"
}
