{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.clanker-llm;
in
{
  options.clanker-llm = {
    enable = lib.mkEnableOption "Enable Clanker LLM service";

    activeBackend = lib.mkOption {
      type = lib.types.enum [ "ollama" "strata" "ik_llama.cpp" ];
      default = "ollama";
      description = ''
        The active LLM backend. Only this backend's
        service/endpoint is enabled; the others are commented out.
      '';
    };
  };

  config = lib.mkIf cfg.enable {

    # ----------------------------------------------------------
    # Ollama (active by default)
    # ----------------------------------------------------------
    # Uncomment the backend you want to use and comment out the
    # others.  Only one should be active at a time.

    # --- ollama ------------------------------------------------
    # Ollama provides an OpenAI-compatible API at localhost:11434.
    services.ollama = {
      enable = cfg.activeBackend == "ollama";
      port = 11434;
      # model = "clanker-local:latest";
    };
    # networking.firewall.allowedTCPPorts =
    #   lib.mkIf (cfg.activeBackend == "ollama") [ 11434 ];

    # --- strata ------------------------------------------------
    # Strata is a separate engine/API server with an Anthropic-compatible
    # endpoint at localhost:8080.
    # systemd.services.strata = lib.mkIf (cfg.activeBackend == "strata") {
    #   enable = true;
    #   description = "Strata LLM server";
    #   wantedBy = [ "multi-user.target" ];
    #   after = [ "network-online.target" ];
    #   serviceConfig = {
    #     ExecStart = "${pkgs.strata}/bin/strata";
    #     Restart = "on-failure";
    #     EnvironmentFile = null;
    #   };
    # };
    # networking.firewall.allowedTCPPorts =
    #   lib.mkIf (cfg.activeBackend == "strata") [ 8080 ];

    # --- ik_llama.cpp -------------------------------------------
    # ik_llama.cpp is a lightweight C++ inference server.
    # See: https://github.com/ikawrakow/ik_llama.cpp
    #
    # systemd.services.ik-llama-cpp = lib.mkIf (cfg.activeBackend == "ik_llama.cpp") {
    #   enable = true;
    #   description = "ik_llama.cpp inference server";
    #   wantedBy = [ "multi-user.target" ];
    #   after = [ "network-online.target" ];
    #   serviceConfig = {
    #     ExecStart = "${pkgs.ik-llama-cpp}/bin/ik_llama_server";
    #     Restart = "on-failure";
    #   };
    # };
    # networking.firewall.allowedTCPPorts =
    #   lib.mkIf (cfg.activeBackend == "ik_llama.cpp") [ 8081 ];

  };
}
