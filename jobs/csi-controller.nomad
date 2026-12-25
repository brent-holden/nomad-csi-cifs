# CSI SMB/CIFS Plugin Controller
#
# This job runs the controller service for the SMB CSI plugin.
# The controller is responsible for volume lifecycle management
# (create, delete, expand, snapshot).
#
# Deploy with: nomad job run jobs/csi-controller.nomad

job "cifs-csi-controller" {
  datacenters = ["dc1"]
  type        = "service"

  update {
    progress_deadline = "87600h"
  }

  group "controller" {
    restart {
      attempts = 0
      mode     = "fail"
    }

    reschedule {
      delay          = "10s"
      delay_function = "constant"
      unlimited      = true
    }
    count = 1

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
      }

      csi_plugin {
        id        = "cifs"
        type      = "controller"
        mount_dir = "/csi"
      }

      resources {
        cpu    = 256
        memory = 128
      }
    }
  }
}
