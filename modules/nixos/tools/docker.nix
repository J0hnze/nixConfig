{ config, pkgs, lib, ... }:

{
  # ------------------------------------------------------------
  # Enable Docker
  # ------------------------------------------------------------
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # Note: docker group is assigned via the tester module

  # ------------------------------------------------------------
  # Nessus Container
  # ------------------------------------------------------------
  virtualisation.oci-containers = {
    backend = "docker";

    containers.nessus = {
      image = "tenable/nessus:latest-ubuntu";

      # Map host port 8834 → container 8834
      ports = [
        "8834:8834"
      ];

      # IMPORTANT:
      # Persist ONLY the Nessus data directory.
      # Do NOT mount over /opt/nessus entirely.
      volumes = [
        "nessus_data:/opt/nessus/var/nessus"
      ];

      # Auto start via systemd
      autoStart = true;
    };
  };
} 
