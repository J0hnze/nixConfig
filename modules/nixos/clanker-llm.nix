{ lib, config, pkgs, ... }:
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
    # Strata is a separate engine/API service.  Replace the
    # placeholder settings with your real Strata endpoint.
    # services.strata = {
    #   enable = cfg.activeBackend == "strata";
    #   port = 8765;
    #   endpoint = "http://localhost:8765";
    # };
    # networking.firewall.allowedTCPPorts =
    #   lib.mkIf (cfg.activeBackend == "strata") [ 8765 ];

    # --- ik_llama.cpp ------------------------------------------
    # ik_llama.cpp is a C++ inference engine.  Uncomment below
    # and adjust the port / model to match your setup.
    # services.ik-llama-cpp = {
    #   enable = cfg.activeBackend == "ik_llama.cpp";
    #   port = 9876;
    #   modelFile = pkgs.fetchurl {
    #     url    = "https://your-cdn.example.com/model.gguf";
    #     sha256 = "0000000000000000000000000000000000000000000000000000";
    #   };
    # };
    # networking.firewall.allowedTCPPorts =
    #   lib.mkIf (cfg.activeBackend == "ik_llama.cpp") [ 9876 ];

  };
}
