{ pkgs, inputs, ... }:
let
  custom = inputs.ifiokjr-nixpkgs.packages.${pkgs.stdenv.hostPlatform.system};
  customMonochange = inputs.ifiokjr-nixpkgs-monochange.packages.${pkgs.stdenv.hostPlatform.system};
  kani = custom.kani.overrideAttrs (_: {
    # kani-compiler loads the driver from Kani's pinned rustup toolchain at
    # runtime, so it is intentionally absent while the bundle is packaged.
    autoPatchelfIgnoreMissingDeps = [ "librustc_driver-*.so" ];
  });

  # Locked nixpkgs aliases `pnpm` to `pnpm_12` 12.3.4, which is inside
  # CVE-2026-145650 (12.0.0 <= pnpm < 12.10.0). CI runs this package via
  # `devenv shell -- pnpm`. The version comes from package.json; the hashes
  # below are the official 12.26.0 release assets. Linux uses the static
  # musl builds so the executable does not need a Nix glibc.
  pnpmVersion = pkgs.lib.head (
    pkgs.lib.splitString "+" (
      pkgs.lib.removePrefix "pnpm@" (builtins.fromJSON (builtins.readFile ./package.json)).packageManager
    )
  );
  pnpmRelease =
    {
      x86_64-linux = {
        file = "pnpm-linux-x64-musl.tar.gz";
        hash = "sha256-aaKQvF8QV0usYQhrlpyQL3PZecah2BBwYAupVAjKu+g=";
      };
      aarch64-linux = {
        file = "pnpm-linux-arm64-musl.tar.gz";
        hash = "sha256-2Q61KH/nrcJ0Z9BjiOKq+jfjmC3i7E6qCM1xC5s0t7E=";
      };
      x86_64-darwin = {
        file = "pnpm-darwin-x64.tar.gz";
        hash = "sha256-jSJOtmmjIWKKFnpNwNysvyXTrqRGtnaD+DQKp4WOiAU=";
      };
      aarch64-darwin = {
        file = "pnpm-darwin-arm64.tar.gz";
        hash = "sha256-O3GooM8/G9uNZcLQa/VFdSAe5KYrfsVo6HSvXDECJ2A=";
      };
    }
    .${pkgs.stdenv.hostPlatform.system};
  pinnedPnpm = pkgs.stdenvNoCC.mkDerivation {
    pname = "pnpm";
    version = pnpmVersion;
    src = pkgs.fetchurl {
      url = "https://github.com/pnpm/pnpm/releases/download/v${pnpmVersion}/${pnpmRelease.file}";
      hash = pnpmRelease.hash;
    };

    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      tar -xzf "$src" pnpm
      install -Dm755 pnpm "$out/bin/pnpm"
      ln -s pnpm "$out/bin/pn"
      printf '%s\n' '#!/bin/sh' 'exec "$(dirname "$0")/pnpm" dlx "$@"' > "$out/bin/pnpx"
      chmod 755 "$out/bin/pnpx"
      ln -s pnpx "$out/bin/pnx"
      runHook postInstall
    '';

    meta = {
      mainProgram = "pnpm";
    };
  };
in
{
  packages = with pkgs; [
    cargo-audit
    cargo-deny
    cargo-llvm-cov
    curl
    # Agave 4.3+ moved cargo-build-sbf out of the release tarball in this
    # package set. Pina still drives it, and the 4.2 line keeps the
    # platform-tools v1.54 / Rust 1.89 toolchain the deployed artifact and
    # compute-unit baseline were built with.
    custom.agave-4_2
    kani
    customMonochange.monochange
    custom.pina
    custom.sbpf-linker
    custom.surfpool
    dart
    dprint
    git
    libiconv
    nodejs_24
    nixfmt
    perl
    # Not pkgs.pnpm (nixpkgs pnpm_12 12.3.4, CVE-2026-145650).
    pinnedPnpm
    rustup
    zlib
  ];

  env = {
    PINA_BPF_TOOLCHAIN = "nightly-2025-11-20";
    SBF_TOOLS_VERSION = "v1.54";
  };

  scripts = {
    "cargo-kani".exec = ''
      set -euo pipefail

      kani_bundle="${kani}"
      kani_toolchain="$(tr -d '\n' < "$kani_bundle/rust-toolchain-version")"
      if ! rustup run "$kani_toolchain" rustc --version >/dev/null 2>&1; then
        rustup toolchain install "$kani_toolchain"
      fi

      toolchain_cargo="$(rustup which --toolchain "$kani_toolchain" cargo)"
      toolchain_root="$(dirname "$(dirname "$toolchain_cargo")")"
      kani_runtime="$PWD/.devenv/$(basename "$kani_bundle")-$kani_toolchain"
      if [ ! -x "$kani_runtime/bin/kani-driver" ]; then
        mkdir -p "$PWD/.devenv"
        kani_runtime_tmp="$(mktemp -d "$PWD/.devenv/kani-runtime.XXXXXX")"
        trap 'rm -rf -- "$kani_runtime_tmp"' EXIT
        cp -R "$kani_bundle/." "$kani_runtime_tmp/"
        chmod -R u+w "$kani_runtime_tmp"
        ln -s "$toolchain_root" "$kani_runtime_tmp/toolchain"
        mv "$kani_runtime_tmp" "$kani_runtime"
        trap - EXIT
      fi

      loader_path_name="LD_LIBRARY_PATH"
      if [ "$(uname -s)" = "Darwin" ]; then
        loader_path_name="DYLD_FALLBACK_LIBRARY_PATH"
      fi
      loader_path="''${!loader_path_name:-}"
      filtered_loader_path=""
      if [ -n "$loader_path" ]; then
        while IFS= read -r path; do
          if [[ "$path" = */toolchains/*/lib ]]; then
            continue
          fi
          filtered_loader_path="''${filtered_loader_path:+$filtered_loader_path:}$path"
        done < <(printf '%s' "$loader_path" | tr ':' '\n')
      fi
      filtered_loader_path="$toolchain_root/lib''${filtered_loader_path:+:$filtered_loader_path}"
      export "$loader_path_name=$filtered_loader_path"

      export PATH="$toolchain_root/bin:$kani_runtime/bin:$PATH"
      export RUSTUP_TOOLCHAIN="$kani_toolchain"
      # Kani injects an unstable compiler feature into every crate. Cap the
      # workspace's unstable-features lint only for this verifier invocation.
      export RUSTFLAGS="''${RUSTFLAGS:+$RUSTFLAGS }--cap-lints=allow"
      exec "$kani_runtime/bin/kani-driver" "$@"
    '';
    kani.exec = ''
      set -euo pipefail
      cargo-kani "$@"
    '';
    "install:all".exec = ''
      set -euo pipefail
      pnpm install --frozen-lockfile
      (cd sdks/dart && dart pub get --enforce-lockfile)
      pnpm --dir apps/web exec playwright install chromium
    '';
    "fix:format".exec = ''
      set -euo pipefail
      dprint fmt
      dart format sdks/dart 2>/dev/null || true
      dart format clients/dart 2>/dev/null || true
      clean:generated
    '';
    "clean:generated".exec = ''
      set -euo pipefail
      node tools/normalize-generated.mjs
      dart format clients/dart >/dev/null
      find clients \
        -type f \
        \( -name '*.rs' -o -name '*.ts' -o -name '*.dart' -o -name '*.toml' -o -name '*.yaml' \) \
        -exec perl -0pi -e 's/[ \t]+(?=\r?$)//mg; s/(?:\r?\n)+\z/\n/' {} +
    '';
    "build:program".exec = ''
      set -euo pipefail
      sbf_target="$PWD/target/sbf"
      CARGO_TARGET_DIR="$sbf_target" RUST_LOG=error \
        pina build --project programs/lootbox_program
      mkdir -p target/deploy target/idl
      cp "$sbf_target/deploy/lootbox_program.so" target/deploy/
      cp "$sbf_target/idl/lootbox_program.json" target/idl/
    '';
    # Manual release step: never call from another script, hook, or CI job.
    # See docs/deploy.md for the runbook and SOL requirements.
    "deploy:program".exec = ''
      set -euo pipefail
      cluster="''${1:?usage: deploy:program <devnet|mainnet>}"
      case "$cluster" in
        devnet)
          url="''${LOOTBOX_DEVNET_RPC_URL:-https://api.devnet.solana.com}"
          genesis="EtWTRABZaYq6iMfeYKouRu166VU2xqa1wcaWoxPkrZBG"
          ;;
        mainnet)
          url="''${LOOTBOX_MAINNET_RPC_URL:?set LOOTBOX_MAINNET_RPC_URL}"
          genesis="5eykt4UsFv8P8NJdTREpY1vzqKqZKvdpKuc147dw2N9d"
          ;;
        *)
          echo "unknown cluster: $cluster" >&2
          exit 2
          ;;
      esac
      payer="''${LOOTBOX_DEPLOY_KEYPAIR:?set LOOTBOX_DEPLOY_KEYPAIR to the fee-payer keypair file}"
      program_keypair="''${LOOTBOX_PROGRAM_KEYPAIR:?set LOOTBOX_PROGRAM_KEYPAIR to the program-id keypair file}"
      upgrade_authority="''${LOOTBOX_UPGRADE_AUTHORITY:?set LOOTBOX_UPGRADE_AUTHORITY to the upgrade-authority keypair file}"
      declared_id="$(sed -nE 's/^declare_id!\("([^"]+)"\);$/\1/p' programs/lootbox_program/src/lib.rs)"
      if [ -z "$declared_id" ]; then
        echo "could not read declare_id! from programs/lootbox_program/src/lib.rs" >&2
        exit 1
      fi

      actual_genesis="$(curl -fsS -X POST -H 'Content-Type: application/json' \
        -d '{"jsonrpc":"2.0","id":1,"method":"getGenesisHash"}' "$url" \
        | sed -E 's/.*"result":"([^"]+)".*/\1/')"
      if [ "$actual_genesis" != "$genesis" ]; then
        echo "RPC $url is not $cluster (genesis $actual_genesis)" >&2
        exit 1
      fi

      program_id="$(solana-keygen pubkey "$program_keypair")"
      if [ "$program_id" != "$declared_id" ]; then
        echo "program keypair $program_id does not match declare_id $declared_id" >&2
        exit 1
      fi

      build:program
      so_path="$PWD/target/deploy/lootbox_program.so"
      so_size="$(wc -c < "$so_path" | tr -d ' ')"
      payer_address="$(solana-keygen pubkey "$payer")"
      authority_address="$(solana-keygen pubkey "$upgrade_authority")"
      echo "cluster            $cluster ($url)"
      echo "program id         $program_id"
      echo "fee payer          $payer_address ($(solana balance --url "$url" "$payer_address"))"
      echo "upgrade authority  $authority_address"
      echo "program size       $so_size bytes"
      echo "programdata rent   $(solana rent --url "$url" "$((so_size + 45))" | head -1)"
      echo "buffer (refunded)  $(solana rent --url "$url" "$((so_size + 37))" | head -1)"

      if [ "$cluster" = "mainnet" ]; then
        if [ ! -t 0 ]; then
          echo "mainnet deploys require an interactive terminal" >&2
          exit 1
        fi
        printf 'Type "deploy %s to mainnet" to continue: ' "$program_id"
        read -r answer
        if [ "$answer" != "deploy $program_id to mainnet" ]; then
          echo "aborted" >&2
          exit 1
        fi
      fi

      solana program deploy "$so_path" \
        --url "$url" \
        --keypair "$payer" \
        --program-id "$program_keypair" \
        --upgrade-authority "$upgrade_authority" \
        ''${LOOTBOX_DEPLOY_COMPUTE_UNIT_PRICE:+--with-compute-unit-price "$LOOTBOX_DEPLOY_COMPUTE_UNIT_PRICE"}
    '';
    "deploy:devnet".exec = ''
      set -euo pipefail
      deploy:program devnet
    '';
    "deploy:mainnet".exec = ''
      set -euo pipefail
      deploy:program mainnet
    '';
    "build:test-programs".exec = ''
      set -euo pipefail
      sbf_target="$PWD/target/sbf"
      CARGO_TARGET_DIR="$sbf_target" RUST_LOG=error \
        pina build --project tests/fixtures/mock_switchboard
      CARGO_TARGET_DIR="$sbf_target" RUST_LOG=error \
        pina build --project tests/fixtures/mock_bubblegum
      mkdir -p target/deploy target/idl
      cp "$sbf_target/deploy/mock_switchboard.so" target/deploy/
      cp "$sbf_target/idl/mock_switchboard.json" target/idl/
      cp "$sbf_target/deploy/mock_bubblegum.so" target/deploy/
      cp "$sbf_target/idl/mock_bubblegum.json" target/idl/
    '';
    # Real Metaplex programs for the Exclusive NFT Surfpool journey, pinned by
    # hash. Images are dumped from mainnet unless the pin names a release URL; an
    # upstream upgrade fails here until the new release is reviewed and re-pinned.
    "fetch:metaplex-programs".exec = ''
      set -euo pipefail
      pins="$PWD/tests/fixtures/metaplex-programs.sha256"
      directory="$PWD/target/deploy/metaplex"
      rpc="''${LOOTBOX_METAPLEX_RPC_URL:-https://api.mainnet-beta.solana.com}"
      mkdir -p "$directory"
      grep -v '^#' "$pins" | while read -r expected file url; do
        [ -n "$expected" ] || continue
        path="$directory/$file"
        if [ -f "$path" ] && [ "$(sha256sum "$path" | cut -d' ' -f1)" = "$expected" ]; then
          continue
        fi
        if [ -n "$url" ]; then
          source="$url"
          curl --fail --silent --show-error --location --output "$path.download" "$url"
        else
          source="$rpc"
          solana program dump --url "$rpc" "''${file%.so}" "$path.download" >/dev/null
        fi
        actual="$(sha256sum "$path.download" | cut -d' ' -f1)"
        if [ "$actual" != "$expected" ]; then
          rm -f "$path.download"
          echo "''${file%.so} from $source hashes to $actual, not the pinned $expected." >&2
          echo "Review the upstream release against docs/exclusive-nfts.md, then re-pin $pins." >&2
          exit 1
        fi
        mv "$path.download" "$path"
      done
    '';
    "generate:clients".exec = ''
      set -euo pipefail
      generated_client_modules="$PWD/clients/typescript/lootbox_program/node_modules"
      rm -rf -- "$generated_client_modules"
      pina generate --project programs/lootbox_program --output clients --npx node
      clean:generated
      pnpm install --frozen-lockfile
    '';
    "test:unit".exec = ''
      set -euo pipefail
      node --test tools/normalize-generated.test.mjs
      node --test tools/workflow-security.test.ts
      cargo test --workspace --all-features
      pnpm --dir sdks/typescript test:coverage
      pnpm --dir apps/platform test
      (cd sdks/dart && dart test)
    '';
    "test:coverage".exec = ''
      set -euo pipefail
      cargo llvm-cov test -p lootbox_cli --all-features --locked \
        --fail-under-lines 96 \
        --ignore-filename-regex 'lootbox-cli/src/main\.rs$'
    '';
    "test:kani".exec = ''
      set -euo pipefail
      cargo kani --package lootbox_program --lib --jobs --output-format terse
    '';
    # Compute-unit benchmark journeys from the `performance` workflow. Each
    # journey measures one instruction family on deterministic fixtures and
    # writes target/perf/cu/<family>.json for tools/perf/compare.mjs.
    "bench:compute-units".exec = ''
      set -euo pipefail
      build:program
      build:test-programs
      fetch:metaplex-programs
      LOOTBOX_CU_REPORT_DIR="''${LOOTBOX_CU_REPORT_DIR:-$PWD/target/perf/cu}" \
        PINA_SBF_ARTIFACT="$PWD/target/deploy/lootbox_program.so" \
        MOCK_SWITCHBOARD_SBF_ARTIFACT="$PWD/target/deploy/mock_switchboard.so" \
        MOCK_BUBBLEGUM_SBF_ARTIFACT="$PWD/target/deploy/mock_bubblegum.so" \
        METAPLEX_PROGRAMS_DIR="$PWD/target/deploy/metaplex" \
        cargo test \
          --manifest-path programs/lootbox_program/tests/surfpool/Cargo.toml \
          --locked \
          compute_units -- --ignored --test-threads=1 --nocapture
    '';

    "test:surfpool".exec = ''
      set -euo pipefail
      build:program
      build:test-programs
      fetch:metaplex-programs
      PINA_SBF_ARTIFACT="$PWD/target/deploy/lootbox_program.so" \
        MOCK_SWITCHBOARD_SBF_ARTIFACT="$PWD/target/deploy/mock_switchboard.so" \
        MOCK_BUBBLEGUM_SBF_ARTIFACT="$PWD/target/deploy/mock_bubblegum.so" \
        METAPLEX_PROGRAMS_DIR="$PWD/target/deploy/metaplex" \
        cargo test \
          --manifest-path programs/lootbox_program/tests/surfpool/Cargo.toml \
          --locked \
          -- \
          --ignored \
          --nocapture
      node --test tools/playground.test.mjs
    '';
    "test:web".exec = ''
      set -euo pipefail
      pnpm --dir apps/web test
      pnpm --dir apps/web test:e2e
    '';
    # lootbox.pina.rs end to end: a production Worker build in Miniflare against
    # local Surfpool with the pinned Metaplex programs (Exclusive Lootbox NFTs).
    "test:platform".exec = ''
      set -euo pipefail
      build:program
      build:test-programs
      fetch:metaplex-programs
      pnpm --dir apps/platform test:e2e
    '';
    # Migrates D1 and deploys lootbox.pina.rs. Needs CLOUDFLARE_API_TOKEN and
    # CLOUDFLARE_ACCOUNT_ID; the platform workflow runs it on every push to main.
    "deploy:platform".exec = ''
      set -euo pipefail
      if grep -q '"database_id": "00000000-0000-0000-0000-000000000000"' apps/platform/wrangler.jsonc; then
        echo "apps/platform/wrangler.jsonc still has the placeholder D1 database_id; see apps/platform/README.md" >&2
        exit 1
      fi
      pnpm --dir apps/platform exec wrangler d1 migrations apply lootbox --remote
      # `run` is required: `pnpm deploy` is a built-in that shadows the script.
      pnpm --dir apps/platform run deploy
    '';
    "lint:all".exec = ''
      set -euo pipefail
      pina migrations check --project programs/lootbox_program
      if [ "$(uname -s)-$(uname -m)" = "Darwin-x86_64" ]; then
        echo "Skipping Pina security lints: Pina 0.18 does not publish an Intel macOS lint driver."
      else
        # The lint driver is built per compiler revision, so make sure the
        # toolchain rust-toolchain.toml pins is installed before pina lint
        # probes the active nightly for a matching driver.
        rustup toolchain install --profile minimal
        if [ "$(uname -s)" = "Darwin" ]; then
          # Pina's lint driver puts the rustup toolchain's libLLVM on the dyld
          # path, which the Nix clang linker then loads and aborts on. Link
          # host build scripts with the system linker for this call only.
          CARGO_TARGET_AARCH64_APPLE_DARWIN_LINKER=/usr/bin/cc \
            pina lint --project programs/lootbox_program
        else
          pina lint --project programs/lootbox_program
        fi
      fi
      cargo clippy --workspace --all-features --all-targets --locked -- -D warnings
      cargo clippy \
        --manifest-path programs/lootbox_program/tests/surfpool/Cargo.toml \
        --all-features \
        --all-targets \
        --locked \
        -- \
        -D warnings
      cargo clippy \
        --manifest-path tests/fixtures/mock_switchboard/Cargo.toml \
        --all-features \
        --all-targets \
        --locked \
        -- \
        -D warnings
      cargo clippy \
        --manifest-path tests/fixtures/mock_bubblegum/Cargo.toml \
        --all-features \
        --all-targets \
        --locked \
        -- \
        -D warnings
      RUSTDOCFLAGS="-D warnings" \
        cargo doc --workspace --all-features --no-deps --locked
      dprint check
      pnpm --dir sdks/typescript check
      pnpm --dir apps/web lint
      pnpm --dir apps/platform check
      (cd sdks/dart && dart analyze --fatal-infos --fatal-warnings)
      ${customMonochange.monochange}/bin/monochange check
    '';
    "security:audit".exec = ''
      set -euo pipefail
      # bincode 1.3.3 ships inside the solana 4.x client train the CLI links;
      # Agave must migrate before the ignore can go. The October 2026 zstd
      # advisory wave is unfixed on the zstd 0.13 / zstd-safe 7.x line that
      # solana-account-decoder pins; the CLI only decompresses trusted RPC
      # responses. Re-evaluate every zstd ID on a solana-client bump.
      # curve25519-dalek 4.1.3 (RUSTSEC-2026-0620) is an AVX-512 scalar-mult
      # bug. solana-address 2.9.0 requires ^4.1.3, so the patched 5.1.0 line
      # cannot be selected. The SBF target has no AVX-512 backend. Host
      # tooling is nightly, so an AVX-512 CPU can still select that backend
      # until Solana moves. Re-evaluate on a Solana or Pina bump.
      cargo audit --deny warnings --ignore RUSTSEC-2025-0141 \
        --ignore RUSTSEC-2026-0386 \
        --ignore RUSTSEC-2026-0387 \
        --ignore RUSTSEC-2026-0391 \
        --ignore RUSTSEC-2026-0395 \
        --ignore RUSTSEC-2026-0396 \
        --ignore RUSTSEC-2026-0397 \
        --ignore RUSTSEC-2026-0398 \
        --ignore RUSTSEC-2026-0399 \
        --ignore RUSTSEC-2026-0400 \
        --ignore RUSTSEC-2026-0401 \
        --ignore RUSTSEC-2026-0402 \
        --ignore RUSTSEC-2026-0403 \
        --ignore RUSTSEC-2026-0404 \
        --ignore RUSTSEC-2026-0405 \
        --ignore RUSTSEC-2026-0406 \
        --ignore RUSTSEC-2026-0410 \
        --ignore RUSTSEC-2026-0620
      cargo audit --deny warnings --ignore RUSTSEC-2025-0141 --file tests/fixtures/mock_switchboard/Cargo.lock \
        --ignore RUSTSEC-2026-0386 \
        --ignore RUSTSEC-2026-0387 \
        --ignore RUSTSEC-2026-0391 \
        --ignore RUSTSEC-2026-0395 \
        --ignore RUSTSEC-2026-0396 \
        --ignore RUSTSEC-2026-0397 \
        --ignore RUSTSEC-2026-0398 \
        --ignore RUSTSEC-2026-0399 \
        --ignore RUSTSEC-2026-0400 \
        --ignore RUSTSEC-2026-0401 \
        --ignore RUSTSEC-2026-0402 \
        --ignore RUSTSEC-2026-0403 \
        --ignore RUSTSEC-2026-0404 \
        --ignore RUSTSEC-2026-0405 \
        --ignore RUSTSEC-2026-0406 \
        --ignore RUSTSEC-2026-0410 \
        --ignore RUSTSEC-2026-0620
      cargo audit --deny warnings --ignore RUSTSEC-2025-0141 --file tests/fixtures/mock_bubblegum/Cargo.lock \
        --ignore RUSTSEC-2026-0386 \
        --ignore RUSTSEC-2026-0387 \
        --ignore RUSTSEC-2026-0391 \
        --ignore RUSTSEC-2026-0395 \
        --ignore RUSTSEC-2026-0396 \
        --ignore RUSTSEC-2026-0397 \
        --ignore RUSTSEC-2026-0398 \
        --ignore RUSTSEC-2026-0399 \
        --ignore RUSTSEC-2026-0400 \
        --ignore RUSTSEC-2026-0401 \
        --ignore RUSTSEC-2026-0402 \
        --ignore RUSTSEC-2026-0403 \
        --ignore RUSTSEC-2026-0404 \
        --ignore RUSTSEC-2026-0405 \
        --ignore RUSTSEC-2026-0406 \
        --ignore RUSTSEC-2026-0410 \
        --ignore RUSTSEC-2026-0620
      # Every ignored advisory below roots in the Surfpool harness's bundled
      # legacy stack (surfpool-core: reqwest 0.11, dalek 1/3, webpki 0.101,
      # plus unmaintained transitive leaves). All are host-only test
      # dependencies; the deployed program and shipped SDKs pull none of them.
      # Each entry is a deliberate hold until Surfpool or Agave ships the
      # fixed line - re-evaluate every ID on a surfpool-sdk bump.
      # RUSTSEC-2026-0592 here covers only url 1.7.2 (reachable only from this
      # Surfpool test harness via surfpool-types and jsonrpc-client-transports,
      # and not linked into lootbox_program.so); url 2.x is updated to 2.5.9
      # in both the workspace and Surfpool lockfiles.
      # RUSTSEC-2026-0620 is curve25519-dalek 3.2.0 and 4.1.3 in this harness.
      # Both are below 5.1.0, and Surfpool/Agave still require the 4.1 line.
      cargo audit \
        --deny warnings \
        --file programs/lootbox_program/tests/surfpool/Cargo.lock \
        --ignore RUSTSEC-2020-0016 \
        --ignore RUSTSEC-2021-0139 \
        --ignore RUSTSEC-2021-0145 \
        --ignore RUSTSEC-2022-0093 \
        --ignore RUSTSEC-2024-0344 \
        --ignore RUSTSEC-2024-0375 \
        --ignore RUSTSEC-2024-0384 \
        --ignore RUSTSEC-2024-0388 \
        --ignore RUSTSEC-2024-0421 \
        --ignore RUSTSEC-2024-0436 \
        --ignore RUSTSEC-2026-0386 \
        --ignore RUSTSEC-2026-0387 \
        --ignore RUSTSEC-2026-0391 \
        --ignore RUSTSEC-2026-0395 \
        --ignore RUSTSEC-2026-0396 \
        --ignore RUSTSEC-2026-0397 \
        --ignore RUSTSEC-2026-0398 \
        --ignore RUSTSEC-2026-0399 \
        --ignore RUSTSEC-2026-0400 \
        --ignore RUSTSEC-2026-0401 \
        --ignore RUSTSEC-2026-0402 \
        --ignore RUSTSEC-2026-0403 \
        --ignore RUSTSEC-2026-0404 \
        --ignore RUSTSEC-2026-0405 \
        --ignore RUSTSEC-2026-0406 \
        --ignore RUSTSEC-2026-0410 \
        --ignore RUSTSEC-2025-0134 \
        --ignore RUSTSEC-2025-0141 --ignore RUSTSEC-2024-0449 \
        --ignore RUSTSEC-2025-0161 \
        --ignore RUSTSEC-2025-0167 \
        --ignore RUSTSEC-2026-0097 \
        --ignore RUSTSEC-2026-0098 \
        --ignore RUSTSEC-2026-0099 \
        --ignore RUSTSEC-2026-0104 \
        --ignore RUSTSEC-2026-0173 \
        --ignore RUSTSEC-2026-0186 \
        --ignore RUSTSEC-2026-0247 \
        --ignore RUSTSEC-2026-0258 \
        --ignore RUSTSEC-2026-0346 \
        --ignore RUSTSEC-2026-0349 \
        --ignore RUSTSEC-2026-0381 \
        --ignore RUSTSEC-2026-0382 \
        --ignore RUSTSEC-2026-0543 \
        --ignore RUSTSEC-2026-0592 \
        --ignore RUSTSEC-2026-0620
      cargo deny check -D warnings advisories bans sources
      cargo deny \
        --manifest-path programs/lootbox_program/tests/surfpool/Cargo.toml \
        --config programs/lootbox_program/tests/surfpool/deny.toml \
        check \
        -D warnings \
        advisories bans sources
      # picomatch <=4.0.7 (GHSA-fc5q-39xc-vjpf) is a ReDoS with no patched
      # release. vitest and vite pull it for globbing. Drop the ignore when a
      # fixed picomatch ships.
      pnpm audit --audit-level high --ignore GHSA-fc5q-39xc-vjpf
    '';
    "verify:all".exec = ''
      set -euo pipefail
      lint:all
      security:audit
      test:unit
      test:kani
      test:coverage
      test:surfpool
      pnpm --dir apps/web build
      test:web
    '';
  };

  enterShell = ''
    export PATH="$PWD/node_modules/.bin:$PATH"
  '';
}
