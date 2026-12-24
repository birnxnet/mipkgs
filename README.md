A curated collection of Nix packages, built for when the official nixpkgs process is too slow or cumbersome.

## Packages

- **_1password-cli** / **_1password-cli-beta** - 1Password command-line tool
- **_1password-gui** / **_1password-gui-beta** - 1Password desktop app
- **basalt** - TUI for managing Obsidian notes
- **doggo** - DNS client for humans, with DoH, DoT, DoQ and DNSCrypt support
- **firecrawl-cli** - CLI and Agent Skill for Firecrawl: scrape, search, and browse from the terminal
- **flow** - Real-time network bandwidth monitor (not the JavaScript type checker that nixpkgs calls `flow`)
- **hypermouse** - Custom mouse buttons per program (Linux only; needs its udev rules and `uinput`, see `pkgs/hypermouse/package.nix`)
- **kitty** - Fast, feature-rich, GPU based terminal emulator
- **lazyrsync** - TUI for rsync with profiles, dry-run preview and live progress
- **mandible** - TUI manual for any command-line tool: browse its commands, subcommands and flags as a tree
- **mddog** - Markdown viewer with big headings, diagrams, math and images (`mdd`; images need a terminal with graphics support)
- **network-doctor** - TUI that diagnoses network problems in plain English (`netdoc`), plus a network fault simulator on Linux (`netdoc-sim`)
- **numr** - Natural-language text calculator with a vim-style TUI (`numr`) and CLI (`numr-cli`)
- **todoist-electron** - Todoist desktop app
- **unifly** - CLI and TUI for managing UniFi networks
- **usbtree** - Live USB device tree, with activity metrics on Linux
- **xleak** - Terminal Excel viewer with search, formulas and CSV/JSON export
- **xytz** - TUI for searching, downloading and playing YouTube videos

Retired packages are kept in `pkgs/bak/` and are not built.

## Installation

### As a Flake Input

Add this repository as an input to your flake:

```nix
{
  inputs.mipkgs.url = "github:birnxnet/mipkgs";
}
```

Then reference packages as `inputs.mipkgs.packages.<system>.<package-name>`.

### As a Standalone Package

Install individual packages directly:

```bash
nix profile install github:birnxnet/mipkgs#<package-name>
```

### For Development

Use the provided development shell:

```bash
nix develop github:birnxnet/mipkgs
```

### Binary Cache

CI builds every package and pushes it to the **private** cache `mipkgs.cachix.org`.
Several packages are unfree (1Password, Todoist), so the cache is not public.
Reading from it requires a Cachix read token.

The flake advertises the cache via `nixConfig`. Machines without a token simply
fall back to building locally.

To use it on an authorized machine:

```bash
cachix authtoken <read-token>
cachix use mipkgs   # writes substituter, public key and netrc credentials
```

Or in a NixOS config (keep the netrc file out of the store, e.g. via sops/agenix):

```nix
nix.settings = {
  extra-substituters = ["https://mipkgs.cachix.org"];
  extra-trusted-public-keys = ["mipkgs.cachix.org-1:YEZwMLRAki3GxXMbkwkRj+Pcgvoh5wuLQ4OTJlqEK3Q="];
  netrc-file = "/run/secrets/nix-netrc"; # machine mipkgs.cachix.org password <read-token>
};
```

## Supported Systems

- x86_64-linux
- aarch64-linux
- x86_64-darwin
- aarch64-darwin

## License

MIT

---

Built out of necessity. The official channels move too slowly for my needs.
