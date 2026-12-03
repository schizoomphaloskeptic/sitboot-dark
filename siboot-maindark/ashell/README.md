# siboot-dark for a-Shell

Dark-themed fork of **siboot** for a-Shell.

SideInstaller, from a terminal. `siboot` installs SideInstaller, SideStore, LiveContainer + SideStore, Madeira, AltStore or any IPA onto the iPhone it runs on, signed with your own Apple Account, from **a-Shell** or **a-Shell mini** (free, App Store): no computer, no certificate, no other app to pair with. It also has SideInstaller's tools: sideloaded apps and their refresh, certificates, pairing, JIT, entitlements and sources.

It's a Python program that a-Shell's own Python runs, on BariStore's engine for a-Shell (below), and it shows its app in a dark theme as a page in a-Shell's own browser.

## Running it

Needs iOS 27 or later, Wi-Fi, and, from the App Store, **a-Shell** (or **a-Shell mini**, much smaller) and **LocalDevVPN**. Before the first run:

1. **Developer Mode:** On (`Settings › Privacy & Security › Developer Mode`, then Restart). Not listed? It shows once `siboot` is waiting to pair, so turn it on then; the iPhone restarts, and the next run keeps the pairing.
2. **LocalDevVPN:** on Wi-Fi, open it and tap **Connect**.
3. **Local Network:** tap **Allow** when a-Shell asks. `siboot` asks before the first pairing; turned down, it's under `Settings › Privacy & Security › Local Network › a-Shell`.

Then paste this line into a-Shell and press Return:

```sh
curl -fsSL [https://raw.githubusercontent.com/schizoomphaloskeptic/siboot-dark/main/install.sh](https://raw.githubusercontent.com/schizoomphaloskeptic/siboot-dark/main/install.sh) | sh
