Rust All-in-One Pterodactyl Egg 4.2.0 with Ferrite Support

Optional: [Oxide.Ext.FerritePort](https://github.com/scalbox/Oxide.Ext.FerritePort) converts plugins and extensions written for Unity-based Rust to Ferrite automatically while the server loads them, on Oxide and on Carbon. The egg does not need it: add the extension to the server whenever you want this conversion done for you.

Ferrite (new-engine) servers run Vanilla, Oxide or Carbon, with the same automatic installation, updates and repairs for both frameworks.

Highlights
- Oxide and Carbon on Ferrite: the egg downloads the framework, checks the package, installs it and keeps it up to date on every start.
- Carbon starts through its RustCarbonDedicated launcher with the same arguments as RustDedicated. Carbon never changes the game files in bin/, and it is active from the first launch.
- Extensions managed by the egg on Ferrite: Chaos, Chaos NPC, Discord, RustEdit and Carbon Aliases (Oxide), each with its own switch.
- Plugin development guide for Oxide and Carbon: assemblies to reference, a ready-made IDE project and a local Ferrite server.
- New guide for hosts that only offer the standard Rust egg: running Ferrite with Oxide or Carbon on the games:rust image, in English and Italian (HTML and PDF in docs/).
- Documentation in English (README.md) and Italian (README.it.md).
