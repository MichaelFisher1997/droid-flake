# droid-flake

A Nix flake for the [Factory CLI (droid)](https://app.factory.ai).

This flake packages the `droid` binary, ensuring it runs correctly on NixOS and other Nix-enabled systems.

## Features

-   **Automatic Dependency Management**: Bundles `ripgrep` and other necessary libraries.
-   **FHS Environment (Linux)**: Uses `buildFHSEnv` to provide a compliant runtime environment for the precompiled binary.
-   **Binary Integrity**: Prevents stripping/fixup to preserve the Bun runtime signature.
-   **Configuration**: Automatically sets up the expected `~/.factory/bin/rg` path required by the tool.

## Usage

### Run directly

```bash
nix run github:MichaelFisher1997/droid-flake
# or with arguments
nix run github:MichaelFisher1997/droid-flake -- --help
```

### Install to profile

```bash
nix profile install github:MichaelFisher1997/droid-flake
```

### Use in development shell

```bash
nix shell github:MichaelFisher1997/droid-flake
```

### Add to your own flake

Add it to your `flake.nix` inputs:

```nix
{
  inputs = {
    droid.url = "github:MichaelFisher1997/droid-flake";
  };

  outputs = { self, droid, ... }: {
    # Use droid.packages.${system}.default
  };
}
```
