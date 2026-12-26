# NixOS Config

This repository provides a fully reproducible NixOS setup designed to get you from a fresh install to a fully working pentesting environment in under an hour.

Current test builds average ~25 minutes from live CD to fully configured system.

The configuration is structured for:

- Multiple team members
- Different hardware
- Different usernames
- Different hostnames
- Zero config conflicts

## Repository Structure

```
hosts/
 ├── <hostname>/
 │    ├── custom.nix
 │    ├── configuration.nix
 │    ├── hardware-configuration.nix
 │    └── home.nix
 └── common/
      └── base.nix

modules/
scripts/
flake.nix
```

Each team member has their own isolated host folder.

No conflicts.
No shared usernames.
No hardcoded values.

## Getting Started From Fresh Install

### 1. Install Git

Open the base system configuration:

`sudo nano /etc/nixos/configuration.nix`

Add the following inside:

```nix
environment.systemPackages = with pkgs; [
  git
];
```

Then run:

```bash
sudo nixos-rebuild switch
```

### 2. Clone The Repo

```bash
git clone <repo-url>
cd nixConfig
```

### 3. Generate Your Host

Run the host generator:

```bash
./scripts/new-host.sh
```

This will:

- Ask for hostname
- Ask for username
- Detect your architecture
- Create `hosts/<hostname>/`
- Generate: `custom.nix`, `configuration.nix`, `home.nix`
- Optionally set the system hostname for you

### 4. Copy Hardware Configuration

After generating the host, copy your hardware config:

```bash
sudo cp /etc/nixos/hardware-configuration.nix ./hosts/<hostname>/
```

Replace `<hostname>` with your actual hostname.

### 5. Build The System

Run:

```bash
sudo nixos-rebuild switch --flake .#$(hostname)
```

Or manually:

```bash
sudo nixos-rebuild switch --flake .#<hostname>
```

The flake automatically detects all hosts inside `hosts/`.

No manual edits to `flake.nix` are required.

## Rebuilding After Changes

Any time you update the repo:

```bash
sudo nixos-rebuild switch --flake .#$(hostname)
```

## Nessus

If the Docker image doesn't pull automatically:

```bash
sudo docker pull tenable/nessus:latest-ubuntu
```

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

## Team Usage Model

Each team member:

1. Clones the repo
2. Runs `./scripts/new-host.sh`
3. Copies hardware config
4. Builds using their hostname

The flake automatically builds only their configuration.
