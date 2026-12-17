# VelaRun Releases

Official prebuilt native binary releases for **VelaRun by Sternnebel** (https://velarun.sternnebel.com).

Install via Homebrew:
```bash
brew install sternnebel/tap/velarun
```

Install via Nix (flakes; macOS arm64, Linux x86_64 / aarch64):
```bash
nix run github:sternnebel/velarun-releases -- --version
nix profile install github:sternnebel/velarun-releases
```

The Nix package is new and experimental. If it fails on your machine, please open an issue
with the output of `nix build github:sternnebel/velarun-releases -L`.
