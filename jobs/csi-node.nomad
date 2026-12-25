# CSI SMB/CIFS Plugin Node
#
# This job runs the node service for the SMB CSI plugin.
# The node plugin is responsible for mounting volumes on each client node.
#
# Deploy with: nomad job run jobs/csi-node.nomad

job "cifs-csi-node" {
  datacenters = ["dc1"]
  type        = "system"

  group "nodes" {
    restart {
      attempts = 1
      interval = "10s"
      delay    = "10s"
      mode     = "delay"
    }
    task "plugin" {
      driver = "podman"

      config {
        image = "registry.k8s.io/sig-storage/smbplugin:v1.20.4"

        args = [
          "--v=5",
          "--nodeid=${node.unique.id}",
          "--endpoint=unix:///csi/csi.sock",
          "--drivername=smb.csi.k8s.io",
        ]

        privileged   = true
        network_mode = "host"
      }

      csi_plugin {
        id                     = "cifs"
        type                   = "node"
        mount_dir              = "/csi"
        stage_publish_base_dir = "/local/csi"
      }

      resources {
        cpu    = 256
        memory = 128
      }
    }
  }
}
