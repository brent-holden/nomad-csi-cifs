# Media Volume Example
#
# A volume configuration optimized for media libraries (movies, TV, music).
# Uses multi-node-multi-writer to allow multiple services to access the media.
#
# Register with: nomad volume register volumes/media-volume.hcl

id        = "media-drive"
name      = "media-drive"
type      = "csi"
plugin_id = "cifs"

capability {
  access_mode     = "multi-node-multi-writer"
  attachment_mode = "file-system"
}

mount_options {
  fs_type = "cifs"
  mount_flags = ["uid=1002", "gid=1001", "file_mode=0644", "dir_mode=0755", "vers=3.0"]
}

secrets {
  username = "<YOUR-USERNAME>"
  password = "<YOUR-PASSWORD>"
}

context {
  source = "//<YOUR-SERVER-IP>/media"
}
