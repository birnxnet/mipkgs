A curated collection of Nix packages, built for when the official nixpkgs process is too slow or cumbersome.

## Packages

- **_1password-cli** / **_1password-cli-beta** - 1Password command-line tool
- **_1password-gui** / **_1password-gui-beta** - 1Password desktop app
- **firecrawl-cli** - CLI and Agent Skill for Firecrawl: scrape, search, and browse from the terminal
- **kitty** - Fast, feature-rich, GPU based terminal emulator
- **todoist-electron** - Todoist desktop app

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

## Supported Systems

- x86_64-linux
- aarch64-linux
- x86_64-darwin
- aarch64-darwin

## License

MIT

---

Built out of necessity. The official channels move too slowly for my needs.
