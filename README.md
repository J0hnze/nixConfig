## NixOS Config

This is my attempt at creating a replicatable build for testing that has _hopefully_ everything you need to go from live CD to up and running in less than an hour - current testing is _around_ 25 mins :)

## Getting Started

### 1. Initial Setup

After a fresh NixOS install, add these packages to `/etc/nixos/configuration.nix` so you can clone and build:

```nix
environment.systemPackages = with pkgs; [
  git
  vscode
];
```

Then run:

```bash
sudo nixos-rebuild switch
```

### 2. Clone the Repo

```bash
git clone <your-repo-url>
cd nixConfig
```

### 3. Run the Setup Script

This script prompts for **two** distinct values — hostname and username — then updates all `example` references across the config files:

```bash
./scripts/setup-host.sh
```

You can also run it non-interactively with both values:

```bash
./scripts/setup-host.sh my-hostname my-username
```

> **Hostname rules:** lowercase alphanumeric with hyphens, no leading or trailing hyphens (e.g. `pentest-kali`).
> **Username rules:** lowercase alphanumeric, no spaces or special characters (e.g. `johnze`).

### 4. Copy Hardware Configuration

Pull the current machine's hardware config so Nix knows what you're running on:

```bash
./scripts/copy-hw-config.sh
```

Or manually:

```bash
sudo cat /etc/nixos/hardware-configuration.nix > ./hosts/default/hardware-configuration.nix
```

> The hardware-configuration file needs to be tracked by Git, which is why we overwrite it here.

### 5. Apply the Configuration

```bash
sudo nixos-rebuild switch --flake .#<hostname>
```

Replace `<hostname>` with the name you provided in step 3. On first run this will take some time as packages are downloaded and built.

## Nessus

If the Docker image doesn't pull automatically, use:

```bash
sudo docker pull tenable/nessus:latest-ubuntu
```

## Files Modified by `setup-host.sh`

| File | What Changes |
|---|---|
| `flake.nix` | Flake output key (`example` → hostname) |
| `hosts/default/configuration.nix` | `hostName` (hostname), `userName` (username), `AllowUsers` (username) |
| `hosts/default/home.nix` | `home.username` (username), `home.homeDirectory` |
| `modules/nixos/tester.nix` | Default `userName` option value (username) |

## Clanker LLM Backend Switching

The `clanker-llm` Nix module in `modules/nixos/` manages three LLM backends:

| Backend | Port | Description |
|---|---|---|
| `ollama` | 11434 | OpenAI-compatible API (default, active) |
| `strata` | 8080 | Anthropic-compatible API server |
| `ik_llama.cpp` | 8081 | Lightweight C++ inference server |

To switch backends, edit `clanker-llm.nix` and change the `activeBackend` value. Only the active backend's service and firewall rules are enabled; the others remain commented out.

```nix
clanker-llm = {
  enable = true;
  activeBackend = "ollama";  # switch to "strata" or "ik_llama.cpp"
};
```

Then rebuild:

```bash
sudo nixos-rebuild switch --flake .#<hostname>
```
