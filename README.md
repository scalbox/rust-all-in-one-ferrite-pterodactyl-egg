# Rust All-in-One Pterodactyl Egg 4.2.0 with Ferrite Support

**English** | [Italiano](README.it.md)

> **Unity plugins and extensions on Ferrite (optional):** [Oxide.Ext.FerritePort](https://github.com/scalbox/Oxide.Ext.FerritePort) is an extension by the author of this egg that ports plugins (`.cs`) and extensions (`Oxide.Ext.*.dll`) written for Unity-based Rust to Ferrite while the server loads them. It applies the fixes of [rust-ferrite-port](https://github.com/scalbox/rust-ferrite-port), needs no manual conversion and records every file it changes in a report. It works the same way with Oxide and Carbon. The egg does not require it: add it to the server whenever you want this automatic conversion.

A single Pterodactyl egg for running Rust dedicated servers on both the classic engine and **Ferrite**, the new Rust engine published on the `new-engine` Steam branch. It supports Vanilla, Oxide and Carbon on both engines and comes with a dedicated Docker image for Ferrite.

> **Status:** Ferrite receives frequent updates, and many plugins and extensions written for the classic server need changes before they run on it. Test changes on a separate server before using them in production.

## Highlights

- **Rust Ferrite support with Oxide and Carbon.** The egg installs, updates and repairs either framework automatically, with the same variables and the same workflow, alongside the classic Rust server of the original All-in-One egg.
- **Built-in management of the Chaos NPC and Carbon Aliases extensions.** On Ferrite, the egg downloads, updates and links `Oxide.Ext.ChaosNPC.dll` and `Oxide.Ext.CarbonAliases.dll` for you, each with its own switch in the **Startup** tab. The original All-in-One egg does not offer these two extensions, and no downloader plugin is needed. Classic Rust servers ignore these two switches (see [Classic Rust and Ferrite](#classic-rust-and-ferrite)).
- **Chaos, Discord and RustEdit** are managed the same way, so on Ferrite all five extensions stay up to date without manual uploads while **Framework Update** is enabled (see [Extensions](#extensions)).
- **Automatic updates and repairs** of Rust and the selected framework on every Ferrite start.
- **Plugin development guide for Oxide and Carbon** with the assemblies to reference, one IDE project for both frameworks and a local Ferrite server for testing (see [Plugin development](#plugin-development)).
- **Guide for hosts that only offer the standard Rust egg**: running Ferrite with Oxide or Carbon on the `games:rust` image, without this egg, in English and Italian (see the [PDF guide](docs/Guide-Rust-Ferrite-Oxide-Carbon-Pterodactyl.pdf)).

## Contents

- [Highlights](#highlights)
- [Overview](#overview)
- [Base project and credits](#base-project-and-credits)
- [How the egg works](#how-the-egg-works)
- [Ferrite server lifecycle](#ferrite-server-lifecycle)
  - [Directory layout](#directory-layout)
  - [Installation and reinstallation](#installation-and-reinstallation)
  - [Startup](#startup)
  - [Console, commands and shutdown](#console-commands-and-shutdown)
- [Modding frameworks](#modding-frameworks)
  - [Oxide and Carbon on Ferrite](#oxide-and-carbon-on-ferrite)
- [Extensions](#extensions)
  - [Classic Rust and Ferrite](#classic-rust-and-ferrite)
  - [How the egg manages them on Ferrite](#how-the-egg-manages-them-on-ferrite)
  - [Adding your own extension](#adding-your-own-extension)
  - [Compatibility on Ferrite](#compatibility-on-ferrite)
- [Use the egg in Pterodactyl](#use-the-egg-in-pterodactyl)
  - [Requirements](#requirements)
  - [1. Download the egg](#1-download-the-egg)
  - [2. Import the egg](#2-import-the-egg)
  - [3. Create a Ferrite server](#3-create-a-ferrite-server)
  - [4. Switch an existing server to Ferrite](#4-switch-an-existing-server-to-ferrite)
  - [5. Update the egg](#5-update-the-egg)
- [Variables](#variables)
- [Backups](#backups)
- [Plugin development](#plugin-development)
  - [Development requirements](#development-requirements)
  - [Server assemblies](#server-assemblies)
  - [IDE project](#ide-project)
  - [Run a local Ferrite server](#run-a-local-ferrite-server)
    - [Windows](#windows)
    - [Linux](#linux)
    - [Working with the local server](#working-with-the-local-server)
- [Troubleshooting](#troubleshooting)
- [Support](#support)
- [Repository contents](#repository-contents)
- [License](#license)

## Overview

| Feature | Classic Rust | Rust Ferrite (`new-engine`) |
|---|---|---|
| Steam branches | `public`, `release`, `staging`, `aux01-staging`, `aux02` | `new-engine` |
| Docker image | `ghcr.io/sturdystubs/aioegg` (production, staging, beta) | `Ferrite - Debian 13 GHCR` |
| Frameworks | Vanilla, Oxide, Carbon, Carbon Minimal | Vanilla, Oxide, Carbon, Carbon Minimal (Ferrite builds) |
| Download method | SteamCMD or DepotDownloader | SteamCMD or DepotDownloader |
| Extensions | Chaos, Discord, RustEdit | Chaos, Chaos NPC, Discord, RustEdit, Carbon Aliases (upstream DLLs) |
| Console | Standard Pterodactyl console | Server log streamed to the console, commands sent over WebRCON |

The same server can move between the two engines: select the matching **Version** and Docker image in the **Startup** tab, then reinstall.

## Base project and credits

Version 4.2.0 of this egg extends the **Rust All-in-One** egg by SturdyStubs (version 4.0.1). The classic Rust path, its variables and its three Docker images are kept from the original project. The Ferrite path, the Ferrite Docker image and the related installation logic were added on top of it.

- [Rust All-in-One Pterodactyl Egg (Oxide/Carbon) on Codefling](https://codefling.com/tools/rust-all-in-one-pterodactyl-egg-oxidecarbon)
- [SturdyStubs/AIO.Egg on GitHub](https://github.com/SturdyStubs/AIO.Egg)

The original AIO.Egg carries the notice `Copyright (c) 2024 SturdyStubs` and is distributed under the MIT License.

## How the egg works

The egg chooses one of two paths based on the **Version** variable.

**Classic Rust** (any version other than `new-engine`) runs exactly as in the original All-in-One egg. The installation script downloads the server with SteamCMD or DepotDownloader, and the SturdyStubs images handle updates, frameworks and extensions at startup.

**Rust Ferrite** (`new-engine`) uses its own installation and startup logic:

- The installation script runs in `ghcr.io/ptero-eggs/installers:debian`. It installs SteamCMD and writes a control script, `ferrite-server/control.sh`, which then performs the first installation.
- The `Ferrite - Debian 13 GHCR` image starts that control script on every server start. The image is based on Debian 13 and includes the .NET 11 runtime, Node.js, `tini` and the tools `curl`, `wget`, `htop`, `unzip`, `screen` and `ncdu`. It runs as the `container` user on Linux x86-64 nodes.

Each path guards against the wrong image. A classic image refuses to start a `new-engine` server, and the Ferrite image refuses to start any other version, with a message that names the image to select.

## Ferrite server lifecycle

### Directory layout

Everything for Ferrite lives in `/home/container/ferrite-server`:

| Path | Content |
|---|---|
| `RustDedicated`, `bin/` | Ferrite server files from Steam |
| `RustCarbonDedicated` | Carbon's launcher, which starts the server with Carbon |
| `control.sh` | Control script written by the installation |
| `.aio-ferrite/` | Egg state: installed revision, cached framework package and cached extensions |
| `oxide/` or `carbon/` | Framework folder with plugins, configs, data and extensions |
| `HarmonyMods/` | Harmony mods |
| `server/<identity>/` | Map, saves and server configuration |
| `logs/` | Server log files (default location of **Log File Location**) |
| `steamcmd/`, `steamapps/`, `DepotDownloader/` | Download tools and Steam metadata |

### Installation and reinstallation

Everything in this section is automatic. Creating the server, or clicking **Reinstall Server** under **Settings**, is the only action required. Pterodactyl then runs the egg's installation script, which:

- downloads SteamCMD and the Steam client libraries;
- writes a fresh `control.sh`;
- downloads and validates the `new-engine` branch of Rust;
- downloads the selected framework package and installs it;
- downloads the enabled extensions.

The progress appears in the console while the installation runs.

A reinstall keeps your existing files, such as plugins, configs, data and saves. Reinstalling is also how a new version of the egg reaches an existing server, because the installation script writes the new `control.sh`.

### Startup

Every time the server starts, the egg performs these checks automatically before launching Rust. The panel variables decide which of them run.

| Check | When it runs | What it does |
|---|---|---|
| Repair | The framework or download method changed, the Rust build changed, or a previous start was interrupted | Validates the game files and reinstalls the framework |
| Rust update | **Auto Update** is `1` | Updates Rust. With **Validate Game Files** at `1`, also validates the files and reinstalls the framework. If a new Rust build arrives, the framework package is downloaded again and reinstalled |
| Framework update | **Framework Update** is `1` | Downloads the current framework package and installs it only if it changed or its bootstrap or launcher file is missing |
| Extensions | A framework is selected | Downloads, links or removes the egg-managed extensions (see [Extensions](#extensions)) |
| Launch | Always | Builds the command line from the panel variables and starts `RustDedicated` (Vanilla and Oxide) or `RustCarbonDedicated` (Carbon) with the same arguments |

Oxide and Carbon are active from the first launch. See [Oxide and Carbon on Ferrite](#oxide-and-carbon-on-ferrite) for how each framework is installed.

### Console, commands and shutdown

- The console shows the server log file as Rust writes it. Lines that contain the command line or the RCON password are filtered out.
- Commands typed in the console are sent to the server over WebRCON on `127.0.0.1`. Until WebRCON is ready, the console replies `WebRCON is not ready yet.`
- Pterodactyl marks the server as running when Rust prints `Server startup complete`.
- The **Stop** button sends `quit` over WebRCON so Rust saves and shuts down cleanly. If WebRCON is not reachable, the process receives `SIGINT`.

## Modding frameworks

The **Modding Framework** variable selects the framework on both engines. On Ferrite the egg downloads the Ferrite-specific builds:

| Framework | Ferrite package |
|---|---|
| `vanilla` | None |
| `oxide` | Oxide.Rust Ferrite build from `downloads.oxidemod.com` (`Oxide.Rust-linux.zip`) |
| `carbon` | Carbon Ferrite build from Carbon's GitHub releases (`ferrite_new_engine_build`, `Carbon.Linux.Debug.Ferrite.tar.gz`) |
| `carbon-minimal` | The same package as `carbon`, because Carbon publishes no Minimal build for Ferrite. The console says so on every start |

The egg checks each package before applying it. An Oxide package must contain the Ferrite bootstrap (`bin/Oxide.Rust.Bootstrap.dll`), and a Carbon package must contain the Ferrite launcher (`RustCarbonDedicated`) and `carbon/managed/Carbon.Ferrite.dll`.

**Modding Root Directory** controls where the framework keeps its files:

- `oxide` or `carbon` uses the framework's default folder inside `ferrite-server`.
- A custom value is resolved inside `ferrite-server` and must stay inside it. Oxide receives it as `+oxide.directory`. Carbon receives it for its config, plugins, data, lang, extensions and logs folders, while its managed files stay under `carbon`.

### Oxide and Carbon on Ferrite

Both frameworks run the same plugins written for Oxide (`RustPlugin`), load extensions from their own `extensions` folder and are kept up to date by the egg in the same way. They differ in how they start and where they keep their files:

| | Oxide | Carbon |
|---|---|---|
| Started with | `RustDedicated` | `RustCarbonDedicated`, with the same arguments |
| Game files | Oxide replaces `bin/Assembly-CSharp.dll` and adds `bin/Oxide.Rust.Bootstrap.dll`. After a validation of the game files, the egg installs Oxide again before the start | Carbon leaves `bin/` unchanged and writes its patched copies of the game assemblies to `carbon/ferrite/patched` before each start |
| Plugins | `oxide/plugins` | `carbon/plugins` |
| Configs, data, lang | `oxide/config`, `oxide/data`, `oxide/lang` | `carbon/configs`, `carbon/data`, `carbon/lang` |
| Extensions | `oxide/extensions` | `carbon/extensions` |
| Framework assemblies | `oxide/.oxide` | `carbon/managed` |
| Plugin types | `RustPlugin` | `RustPlugin` and `CarbonPlugin` |

Servers that ran an older Carbon build, which started from a Harmony mod, are migrated on the first start: Carbon removes `HarmonyMods/Carbon.Ferrite.dll` and restores the game files it had patched. The egg also removes that file whenever it reinstalls the framework.

## Extensions

The egg can manage five extensions, each with its own switch. **Chaos NPC** and **Carbon Aliases** are not available in the original All-in-One egg: this egg adds them for **Ferrite servers**, so you can drop their downloader plugins there.

| Variable | Extension | Source | Frameworks |
|---|---|---|---|
| `CHAOS_EXT` | Chaos Code (`Oxide.Ext.Chaos.dll`) | `oxide.chaoscode.io` | Oxide, Carbon |
| `CHAOS_NPC_EXT` | Chaos NPC (`Oxide.Ext.ChaosNPC.dll`) | `oxide.chaoscode.io` | Oxide, Carbon |
| `DISCORD_EXT` | Discord Extension (`Oxide.Ext.Discord.dll`) | uMod | Oxide, Carbon |
| `RUSTEDIT_EXT` | RustEdit (`Oxide.Ext.RustEdit.dll`) | `k1lly0u/Oxide.Ext.RustEdit` on GitHub | Oxide, Carbon |
| `CARBON_ALIASES_EXT` | Carbon Aliases (`Oxide.Ext.CarbonAliases.dll`) | The author's download link, also used by their downloader plugin | Oxide only |

Carbon Aliases lets Oxide run plugins written for Carbon, so the egg links it only when the framework is Oxide.

### Classic Rust and Ferrite

Who handles each switch depends on the engine:

| Extensions | Classic Rust servers | Ferrite servers |
|---|---|---|
| Chaos, Discord, RustEdit | Installed by the original All-in-One images, as in the original egg | Downloaded, updated and linked by this egg |
| Chaos NPC, Carbon Aliases | **Not handled.** The switches are ignored. Install these extensions manually or with the author's downloader plugin (`ChaosNPCDownloader.cs`, `CarbonAliasesDownloader.cs`) | Downloaded, updated and linked by this egg (Carbon Aliases with Oxide only) |

The classic path runs on the original images, whose startup logic is not part of this egg. Chaos NPC and Carbon Aliases are therefore implemented only in the Ferrite path. On classic servers the downloader plugins work as their authors intended.

### How the egg manages them on Ferrite

The extension folder is `<framework folder>/extensions`: `ferrite-server/oxide/extensions` with Oxide and `ferrite-server/carbon/extensions` with Carbon. Both frameworks load third-party extensions from there. With a custom **Modding Root Directory** it becomes `<Modding Root Directory>/extensions`.

- The DLL is downloaded into the egg's cache, `ferrite-server/.aio-ferrite/extensions/`. A download is kept only if it is a .NET assembly (it must start with the `MZ` header).
- The extension folder receives a **symbolic link** to the cached file. The link tells the egg which files it manages.
- With **Framework Update** enabled, each start downloads the current DLL again. If a download fails, the previous copy stays in use.
- Turning a switch off removes the link. The cached copy stays available for later.

### Adding your own extension

Upload the DLL as a regular file into the same extension folder: `ferrite-server/oxide/extensions` with Oxide, `ferrite-server/carbon/extensions` with Carbon. The egg never modifies, updates or removes regular files in that folder.

To use your own build of an egg-managed extension, delete the egg's link with the same name and upload your file in its place. The egg will leave it alone, and keeping it up to date becomes your responsibility.

Do not place extensions in these folders:

- `oxide/.oxide` and `carbon/managed` hold the frameworks' own assemblies. Oxide still loads third-party extensions found in `oxide/.oxide`, but logs a warning asking to move them to `oxide/extensions`.
- `.aio-ferrite/extensions` is the egg's cache and is overwritten on updates.

### Compatibility on Ferrite

Ferrite is not Unity, so extensions built for the classic server load only if Ferrite provides what they use. Oxide and Carbon both adapt such assemblies where they can when they load them. Check the server log after enabling an extension, and use a Ferrite-compatible release when the author publishes one.

Some downloader plugins, such as `ChaosExtensionDownloader.cs`, `ChaosNPCDownloader.cs` and `CarbonAliasesDownloader.cs`, save extensions into `Interface.Oxide.ExtensionDirectory`. On Ferrite this is `oxide/.oxide` with Oxide and `carbon/extensions` with Carbon. On Ferrite servers, use the egg's switches instead:

1. Remove the downloader plugins from `oxide/plugins` or `carbon/plugins`.
2. Delete the copies they left: in `oxide/.oxide` with Oxide, or the regular files with the same names in `carbon/extensions` with Carbon. The egg never replaces a regular file with its link.
3. Enable the matching switches and restart the server.

On classic servers, keep using the plugins for Chaos NPC and Carbon Aliases.

## Use the egg in Pterodactyl

### Requirements

- Pterodactyl Panel 1.x with Wings on **Linux x86-64** nodes. The egg is tested on Panel 1.12.
- Nodes able to pull public images from `ghcr.io` (GitHub Container Registry). No registry credentials are required.

### 1. Download the egg

| Source | Ferrite image reference | Recommended for |
|---|---|---|
| [Latest release](https://github.com/scalbox/rust-all-in-one-ferrite-pterodactyl-egg/releases/latest) → `egg-rust-all-in-one-4-2-0-plus-ferrite.json` | `:sha-<commit>`, fixed to the image built for that release | Production servers |
| [`egg-rust-all-in-one-4-2-0-plus-ferrite.json`](egg-rust-all-in-one-4-2-0-plus-ferrite.json) in this repository | `:debian13`, which always points to the most recent build | Testing |

A release egg always runs the same image, so you can return to an earlier version by importing that release's egg. Do not import `egg-rust-all-in-one-ferrite.template.json`: it is the source used to generate the published eggs and references an image that exists only during the build.

### 2. Import the egg

- **New egg:** go to **Admin → Nests**, choose a nest (or create one for Rust) and click **Import Egg**. Upload the JSON file and select the nest.
- **Existing egg:** open the egg under **Admin → Nests**, select the JSON file under **Egg File** at the bottom of the **Configuration** tab and click **Update Egg**. The egg's scripts, images and variables are replaced; existing servers keep their selected Docker image until you change it.

The installation container, startup command and variables come from the JSON file. No manual changes are needed in the panel.

### 3. Create a Ferrite server

1. Under **Admin → Servers → Create New**, select the nest and the **Rust All-in-One Pterodactyl Egg 4.2.0 with Ferrite Support** egg.
2. Assign the **primary allocation** for the game port, plus an allocation for each of **Query Port**, **RCON Port** and **App Port** that must be reachable from outside, and enter those numbers in the matching variables.\
   Server users see these three variables as read-only: only an administrator can change them, here or later under **Admin → Servers → (server) → Startup**.
3. Under **Docker Image**, select **Ferrite - Debian 13 GHCR**.
4. Set the startup variables:
   - **Modding Framework**: `vanilla`, `oxide`, `carbon` or `carbon-minimal`;
   - **Modding Root Directory**: `oxide` for Oxide, `carbon` for Carbon;
   - **Version**: `new-engine`;
   - **Download Method**: `SteamCMD` (default) or `DepotDownloader`;
   - **RCON Password**: a strong password, which the console also uses to send commands.
5. Allocate enough resources. A Ferrite installation needs several gigabytes of disk space before maps, plugins and backups.
6. Create the server and wait for the installation to finish, then start it.

The server is ready when the console shows `Server startup complete`.

### 4. Switch an existing server to Ferrite

1. Stop the server and take a backup.
2. Make sure the server uses this egg. If it still uses the original All-in-One egg, either update that egg with this JSON file as described in [Import the egg](#2-import-the-egg), or open **Admin → Servers → (server) → Startup** and change the server's egg to this one.
3. In the server's **Startup** tab, select **Ferrite - Debian 13 GHCR** under **Docker Image** and set **Version** to `new-engine`.
4. Check **Modding Framework** and **Modding Root Directory**.
5. Under **Settings**, click **Reinstall Server**.

Ferrite installs into `ferrite-server`, separately from the classic files. Copy the plugins, configs and data you want to keep into the matching folders under `ferrite-server`. The classic files stay where they are and keep using disk space until you delete them. To return to classic Rust, select a SturdyStubs image and a classic **Version**, then reinstall.

### 5. Update the egg

1. Download the egg from the new release and upload it with **Update Egg**.
2. For each Ferrite server, go to **Admin → Servers → (server) → Startup**, select **Ferrite - Debian 13 GHCR** under **Docker Image** and save. Each release egg references its own image, and a server keeps the image it was given until an administrator selects it again. The server's own **Startup** tab cannot do this, because the previous image is no longer one of the egg's images.
3. Click **Reinstall Server** under **Settings** so the new `control.sh` is written.

Wings pulls the selected image the next time the server starts.

## Variables

All variables of the original All-in-One egg are kept. This table lists the ones that matter most on Ferrite.

| Variable | Default | Effect on Ferrite |
|---|---|---|
| Modding Framework (`FRAMEWORK`) | `vanilla` | Selects the Ferrite package to install |
| Modding Root Directory (`MODDING_ROOT`) | `oxide` | Framework folder inside `ferrite-server`. Set it to `carbon` for Carbon. Ignored with `vanilla` |
| Version (`VERSION`) | `public` | Must be `new-engine` for Ferrite |
| Download Method (`DOWNLOAD_METHOD`) | `SteamCMD` | Tool used to download and validate Rust |
| Auto Update (`AUTO_UPDATE`) | `1` | Updates Rust on every start |
| Validate Game Files (`VALIDATE`) | `1` | With Auto Update, validates every start and reapplies the framework. Ignored when Auto Update is `0` |
| Framework Update (`FRAMEWORK_UPDATE`) | `1` | Checks the framework package and refreshes extensions on every start |
| Chaos / Discord / RustEdit (`CHAOS_EXT`, `DISCORD_EXT`, `RUSTEDIT_EXT`) | `0` | Enables the egg-managed extension |
| Chaos NPC (`CHAOS_NPC_EXT`) | `0` | Enables the egg-managed Chaos NPC extension. Ferrite only: classic servers ignore it |
| Carbon Aliases (`CARBON_ALIASES_EXT`) | `0` | Enables the egg-managed Carbon Aliases extension when the framework is Oxide. Ferrite only: classic servers ignore it |
| Log File Location (`LOG_FILE`) | `logs/<date and time>.log` | Log file inside `ferrite-server`, streamed to the console |
| Save Interval (`SAVEINTERVAL`) | `600` | Auto-save interval in seconds |
| Additional Arguments (`ADDITIONAL_ARGS`) | empty | Extra command-line arguments, quoted as in a shell |
| Debug Mode (`EGG_DEBUG`) | `0` | Prints the branch, framework, revision and update settings at start |
| Mono Logging (`MONO_LOGGING`) | `0` | Classic Rust only |

The server name, description, ports, map, world size, seed, tags and the other server settings work the same way on both engines.

## Backups

Pterodactyl backups include the whole server folder, `ferrite-server` included.

The egg-managed extensions are stored as symbolic links in the extension folder. In the backup archive they appear as links, while the DLLs themselves are in `ferrite-server/.aio-ferrite/extensions/`. Restoring a backup from Pterodactyl recreates the links. Some archive tools on Windows skip symbolic links, so an extension folder that contains only links may look missing after extraction. To work with these DLLs locally, take them from `.aio-ferrite/extensions/`.

## Plugin development

This section covers Oxide and Carbon plugins. Both frameworks compile plugins from source on the server, and the steps are the same except where a table or a note names the framework.

### Development requirements

Ferrite assemblies target .NET 11, so your development machine needs the **.NET 11 SDK**. Servers do not need it: the Ferrite Docker image already includes the .NET 11 runtime.

**Windows**

```powershell
winget install Microsoft.DotNet.SDK.11
```

You can also use the installer from the [.NET 11 download page](https://dotnet.microsoft.com/download/dotnet/11.0).

**Linux**

Use your distribution's .NET 11 SDK package where one is available (see [Install .NET on Linux](https://learn.microsoft.com/dotnet/core/install/linux)), or install it for your user with Microsoft's script:

```bash
curl -L https://dot.net/v1/dotnet-install.sh -o dotnet-install.sh
chmod +x ./dotnet-install.sh
./dotnet-install.sh --channel 11.0
```

The script installs into `~/.dotnet`. Add it to your shell profile, for example `~/.bashrc`:

```bash
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$PATH:$DOTNET_ROOT:$DOTNET_ROOT/tools"
```

**Check the installation**

```bash
dotnet --list-sdks
```

The list must contain an `11.0` SDK. If Rider does not find it, set the path to `dotnet` under **Settings → Build, Execution, Deployment → Toolset and Build → .NET CLI executable path**.

### Server assemblies

To build plugins for Ferrite in an IDE such as Rider or Visual Studio, reference the assemblies of a Ferrite server with your framework installed. Take these folders from `ferrite-server` in a backup or through the panel's file manager, or from the server folder of a [local server](#run-a-local-ferrite-server):

| Folder | Framework | Content | Used for |
|---|---|---|---|
| `bin/` | Both | Game assemblies: `Assembly-CSharp.dll`, `Facepunch.*`, `Rust.*`, `Ferrite.*` and the other server libraries | Rust types such as `BasePlayer` and `BaseEntity`, and the Ferrite engine API |
| `oxide/.oxide/` | Oxide | Oxide assemblies: `Oxide.Core`, `Oxide.CSharp`, `Oxide.Rust`, `Oxide.Ferrite`, `Oxide.References` and the other Oxide libraries | `RustPlugin`, plugin attributes, hooks and `Interface.Oxide` |
| `carbon/managed/` | Carbon | Carbon assemblies: `Carbon`, `Carbon.Common`, `Carbon.SDK` and the others, plus `packages/Carbon.Oxide.dll` | `CarbonPlugin`, `RustPlugin` through Carbon's Oxide compatibility, plugin attributes and hooks |
| `.aio-ferrite/extensions/` | Both | The egg-managed extensions, such as Chaos, Discord or Carbon Aliases | Only for plugins that use these extensions |

Notes:

- From `bin/`, only the DLLs directly in the folder are needed. The [IDE project](#ide-project) does not use its subfolders, such as `linux-x64`, so you can skip them.
- Ferrite runs on .NET 11, not on Unity. Reference the assemblies from `bin/`. The `RustDedicated_Data/Managed` folder exists only on classic (Unity) servers: `ferrite-server` does not have it, and here `RustDedicated` is only a small launcher script. Code written against the classic assemblies may use Unity types that Ferrite does not have, and then fails to compile on the server.
- Do not reference extensions that downloader plugins saved in `oxide/.oxide/`, such as `Oxide.Ext.Chaos.dll` or `Oxide.Ext.CarbonAliases.dll`. Use the copies in `.aio-ferrite/extensions/`. The [IDE project](#ide-project) below already skips them.
- Take the assemblies again after a Rust, Oxide or Carbon update, so that your project matches the server.

### IDE project

The framework compiles plugins from source on the server, so the IDE project only provides code completion and compile checks. Create a folder for your plugins and add this project file, for example `FerritePlugins.csproj`, next to your `.cs` files. The same project works for both frameworks:

```xml
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <TargetFramework>net11.0</TargetFramework>
    <LangVersion>latest</LangVersion>
    <Nullable>disable</Nullable>
    <ImplicitUsings>disable</ImplicitUsings>
    <!-- Folder of a Ferrite server: it contains bin/ and oxide/ or carbon/ -->
    <FerriteServer>C:\Ferrite\server</FerriteServer>
    <!-- oxide or carbon: the framework installed on that server -->
    <ModdingFramework>oxide</ModdingFramework>
  </PropertyGroup>

  <!-- Symbols the framework defines when it compiles plugins on Ferrite -->
  <PropertyGroup Condition="'$(ModdingFramework)' == 'oxide'">
    <DefineConstants>$(DefineConstants);OXIDE;OXIDEMOD;RUST;RUST_FERRITE;FERRITE</DefineConstants>
  </PropertyGroup>
  <PropertyGroup Condition="'$(ModdingFramework)' == 'carbon'">
    <DefineConstants>$(DefineConstants);CARBON;RUST;FERRITE</DefineConstants>
  </PropertyGroup>

  <ItemGroup>
    <Reference Include="$(FerriteServer)\bin\*.dll" Private="false" />
    <!-- Uncomment for plugins that use egg-managed extensions -->
    <!-- <Reference Include="$(FerriteServer)\.aio-ferrite\extensions\*.dll" Private="false" /> -->
  </ItemGroup>

  <!-- Oxide's own assemblies; extensions left here by downloader plugins are skipped -->
  <ItemGroup Condition="'$(ModdingFramework)' == 'oxide'">
    <Reference Include="$(FerriteServer)\oxide\.oxide\*.dll" Exclude="$(FerriteServer)\oxide\.oxide\Oxide.Ext.*.dll" Private="false" />
  </ItemGroup>

  <!-- Carbon's assemblies, including its Oxide compatibility package -->
  <ItemGroup Condition="'$(ModdingFramework)' == 'carbon'">
    <Reference Include="$(FerriteServer)\carbon\managed\Carbon*.dll" Exclude="$(FerriteServer)\carbon\managed\Carbon.CompilerPolyfills.Generator.dll" Private="false" />
    <Reference Include="$(FerriteServer)\carbon\managed\packages\*.dll" Private="false" />
  </ItemGroup>

</Project>
```

Set `FerriteServer` to the folder that holds the assemblies: the server folder of a local server, or the `ferrite-server` folder you copied from the panel. Set `ModdingFramework` to `oxide` or `carbon`. If your plugins use an egg-managed extension, uncomment the reference and copy `.aio-ferrite/extensions/` into the same folder. Open the project in Rider or Visual Studio, or check it from a terminal with `dotnet build`. To test a plugin, copy its `.cs` file into `oxide/plugins` or `carbon/plugins` on the server; do not deploy the DLL that the IDE builds.

Preprocessor symbols that each framework defines when it compiles plugins on Ferrite:

| Symbol | Oxide | Carbon |
|---|---|---|
| `FERRITE`, `RUST`, `OXIDE_PUBLICIZED` | Yes | Yes |
| `OXIDE`, `OXIDEMOD`, `RUST_FERRITE` | Yes | No |
| `CARBON` | No | Yes |

Oxide also defines version symbols such as `RUST_2_0_8022`, and Carbon defines `WIN` or `UNIX` for the operating system.

Things that differ from the classic server:

- Engine types such as `Vector3` and `Transform` are in the `Ferrite` namespace. Use `using Ferrite;` instead of `using UnityEngine;`.
- Oxide and Carbon adapt some Unity code when they compile plugins on Ferrite. A plugin that uses `UnityEngine` types can therefore load on the server while the IDE reports errors. Update such code to the Ferrite types.
- On the server, Oxide and Carbon make non-public members of the game assemblies accessible to plugins (`OXIDE_PUBLICIZED`). The IDE references the original assemblies, so it reports those members as inaccessible.
- Use `#if FERRITE` for code that must also compile for a classic server, and `#if CARBON` or `#if OXIDE` for code that depends on the framework.
- Plugins based on `RustPlugin` run on both frameworks. Plugins based on `CarbonPlugin` run on Carbon, and on Oxide they need the Carbon Aliases extension.

### Run a local Ferrite server

For quick plugin testing you can run a Ferrite server with Oxide or Carbon on your own machine, without Pterodactyl. The steps below do by hand what the egg does on the panel. You need about 10 GB of free disk space. The server includes its own .NET runtime in `bin/win-x64` or `bin/linux-x64`.

Install one framework per server folder. Oxide changes `bin/Assembly-CSharp.dll`, while Carbon reads the original game files, so a server folder that had Oxide needs a SteamCMD validation before you install Carbon in it.

#### Windows

Run these commands in PowerShell. The example uses `C:\Ferrite`; any folder outside synchronised folders such as Dropbox or OneDrive works.

1. Install SteamCMD and download the `new-engine` branch of Rust:

   ```powershell
   New-Item -ItemType Directory -Force C:\Ferrite\steamcmd, C:\Ferrite\server\logs | Out-Null
   Invoke-WebRequest https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip -OutFile C:\Ferrite\steamcmd.zip
   Expand-Archive C:\Ferrite\steamcmd.zip C:\Ferrite\steamcmd -Force
   C:\Ferrite\steamcmd\steamcmd.exe +force_install_dir C:\Ferrite\server +login anonymous +app_update 258550 -beta new-engine validate +quit
   ```

   On its first run SteamCMD updates itself and may exit before downloading Rust. Run the last command again until it reports `Success! App '258550' fully installed.`

2. Install the framework by extracting its Ferrite package into the server folder.

   Oxide:

   ```powershell
   Invoke-WebRequest https://downloads.oxidemod.com/artifacts/Oxide.Rust/ferrite/Oxide.Rust.zip -OutFile C:\Ferrite\Oxide.Rust.zip
   Expand-Archive C:\Ferrite\Oxide.Rust.zip C:\Ferrite\server -Force
   ```

   Carbon:

   ```powershell
   Invoke-WebRequest https://github.com/CarbonCommunity/Carbon/releases/download/ferrite_new_engine_build/Carbon.Windows.Debug.Ferrite.zip -OutFile C:\Ferrite\Carbon.Ferrite.zip
   Expand-Archive C:\Ferrite\Carbon.Ferrite.zip C:\Ferrite\server -Force
   ```

3. Start the server. With Oxide, use `RustDedicated.exe`:

   ```powershell
   cd C:\Ferrite\server
   .\RustDedicated.exe -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs\local.log
   ```

   With Carbon, use `RustCarbonDedicated.exe` with the same arguments:

   ```powershell
   cd C:\Ferrite\server
   .\RustCarbonDedicated.exe -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs\local.log
   ```

   Microsoft Defender may quarantine `RustCarbonDedicated.exe` with a machine-learning detection (`Trojan:Win32/Bearfoos.B!ml`), as it did while this guide was tested. If it does, check that the archive you downloaded matches `SHA256SUMS.txt` in the same Carbon release, and submit the file to Microsoft for analysis before you decide whether to restore it.

#### Linux

These commands follow the same steps as the egg's control script. Install the packages SteamCMD needs first (on Debian and Ubuntu, `lib32gcc-s1`); the [Dockerfile](Dockerfile) lists every package the Ferrite image uses.

1. Install SteamCMD and download the `new-engine` branch of Rust:

   ```bash
   mkdir -p ~/ferrite/steamcmd ~/ferrite/server/logs && cd ~/ferrite
   curl -L https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz | tar -xz -C steamcmd
   ./steamcmd/steamcmd.sh +force_install_dir "$HOME/ferrite/server" +login anonymous +app_update 258550 -beta new-engine validate +quit
   mkdir -p ~/.steam/sdk32 ~/.steam/sdk64
   cp steamcmd/linux32/steamclient.so ~/.steam/sdk32/
   cp steamcmd/linux64/steamclient.so ~/.steam/sdk64/
   ```

2. Install the framework by extracting its Ferrite package into the server folder.

   Oxide:

   ```bash
   curl -L https://downloads.oxidemod.com/artifacts/Oxide.Rust/ferrite/Oxide.Rust-linux.zip -o Oxide.Rust-linux.zip
   unzip -o Oxide.Rust-linux.zip -d server
   ```

   Carbon:

   ```bash
   curl -L https://github.com/CarbonCommunity/Carbon/releases/download/ferrite_new_engine_build/Carbon.Linux.Debug.Ferrite.tar.gz | tar -xz -C server
   ```

3. Start the server. With Oxide, use `RustDedicated`:

   ```bash
   cd ~/ferrite/server
   LD_LIBRARY_PATH="$PWD/bin:$PWD" ./RustDedicated -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs/local.log
   ```

   With Carbon, use `RustCarbonDedicated` with the same arguments:

   ```bash
   cd ~/ferrite/server
   LD_LIBRARY_PATH="$PWD/bin:$PWD" ./RustCarbonDedicated -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs/local.log
   ```

#### Working with the local server

- The server is ready when the output shows `Server startup complete`. With a 1000 m map this takes about a minute on a modern machine.
- Save a plugin into `server/oxide/plugins` or `server/carbon/plugins`. The framework compiles and loads it automatically, and reloads it each time you save the file. Compiler errors and plugin output appear in the server output and in `logs/local.log`.
- `+server.ip 127.0.0.1` and `+rcon.ip 127.0.0.1` keep the server reachable only from your own machine.
- To stop the server, send `quit` over WebRCON (`ws://127.0.0.1:28016/<password>`) with any Rust RCON client. Rust saves the world and exits.
- To update Rust, run the SteamCMD command again. With Oxide, extract the Oxide package again afterwards, because a Rust update replaces `bin/Assembly-CSharp.dll` with the version without Oxide. Carbon leaves `bin/` unchanged and prepares the new game files on the next start. To update the framework itself, download and extract its package again.
- Point your IDE at the assemblies of this local server, as described in [Server assemblies](#server-assemblies), so that your project matches the server you test on.

## Troubleshooting

| Message or symptom | Cause and solution |
|---|---|
| `Select the Ferrite - Debian 13 image for new-engine.` | **Version** is `new-engine` but a classic image is selected. Select **Ferrite - Debian 13 GHCR**. |
| `Select an original All In One image for this Rust version.` | The Ferrite image is selected for a classic version. Select a SturdyStubs image or set **Version** to `new-engine`. |
| `Ferrite: Modding Root Directory must be inside ferrite-server.` | The custom modding root points outside `ferrite-server`. Use a relative path or `oxide` / `carbon`. |
| `Ferrite: Reinstall to retrieve the Ferrite files.` | Ferrite files are missing. Click **Reinstall Server**. |
| `Ferrite: The download did not leave a complete Ferrite installation.` | SteamCMD or DepotDownloader did not finish the download. Check the free disk space and start the server again. |
| `Ferrite: The Oxide archive is missing the Ferrite bootstrap.` or `The Carbon archive is missing the Ferrite launcher.` | The framework package published upstream is incomplete. The start stops before the installed framework is changed. Try again later, or set **Framework Update** to `0` to keep the current version. |
| `Ferrite: Invalid quoting in Additional Arguments.` | A quote in **Additional Arguments** is not closed. Fix the quoting as you would in a shell. |
| `Ferrite: could not attach the console to the log file ...` | The log file could not be followed, so server output does not reach the console. Check **Log File Location**. |
| `Ferrite: could not download <extension>.` | The extension source was unreachable. The previous copy stays in use, and the next start tries again. |
| `WebRCON is not ready yet.` | Rust is still starting. Commands work once WebRCON is up. |
| An extension is in the folder but not loaded | It is not compatible with Ferrite yet. The server log explains why. |
| A switch is enabled but the egg does not link its extension | A regular file with the same name is in `oxide/extensions` or `carbon/extensions`, for example one left by a downloader plugin. The egg never replaces regular files: delete it and restart the server. |
| The server does not start after a change of **RCON Password** | Rust refuses weak passwords. Use a long password with letters, numbers, `.`, `_` or `-`. |

Set **Debug Mode** to `1` to print the detected Rust revision and the update settings at start.

## Support

Report problems and suggestions in the repository's [Issues](https://github.com/scalbox/rust-all-in-one-ferrite-pterodactyl-egg/issues). Include:

- the egg version (the release you imported, or `main`);
- the **Version**, **Modding Framework** and **Download Method** of the server;
- the relevant lines from the console or the server log, with passwords and other secrets removed.

Problems with a plugin or an extension itself belong to its author. Problems with Oxide or Carbon on Ferrite belong to those projects.

## Repository contents

| File | Purpose |
|---|---|
| `egg-rust-all-in-one-4-2-0-plus-ferrite.json` | Ready-to-import egg using the `:debian13` image |
| `egg-rust-all-in-one-ferrite.template.json` | Source of the published eggs |
| `Dockerfile` | Ferrite Docker image |
| `README.md`, `README.it.md` | This documentation in English and Italian |
| `docs/` | Guide to running Ferrite with Oxide or Carbon on the standard Pterodactyl Rust egg, in English (`guide-ferrite.html`, `Guide-Rust-Ferrite-Oxide-Carbon-Pterodactyl.pdf`) and Italian (`guida-ferrite.html`, `Guida-Rust-Ferrite-Oxide-Carbon-Pterodactyl.pdf`) |
| `.github/workflows/publish-ferrite.yml` | Builds and publishes the image and the release eggs |
| `.github/changelog/<tag>.md` | What is new in each release; with the release notes after it, also the message of its tag |
| `.github/release-notes.md` | Text added to every release after its changelog |
| `LICENSE` | MIT License |

## License

This project and the original AIO.Egg are distributed under the [MIT License](LICENSE).
