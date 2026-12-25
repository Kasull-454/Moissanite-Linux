# Moissanite &nbsp; [![bluebuild build badge](https://github.com/Kasull-454/Moissanite-Linux/actions/workflows/build.yml/badge.svg)](https://github.com/Kasull-454/Moissanite-Linux/actions/workflows/build.yml)

Moissanite è un desktop Linux **immutabile** basato su [Aurora](https://getaurora.dev/) (KDE Plasma, Fedora Atomic), costruito con [BlueBuild](https://blue-build.org/). Uso personale, per test e lavoro.

Generazione attuale: **45/03 "Coyote"** (base Fedora 45), in prova sul canale testing *Swordfish*.

## Immagini

| Immagine | Recipe | Contenuto |
|---|---|---|
| `ghcr.io/kasull-454/moissanite-os` | [`recipe-j58.yml`](recipes/recipe-j58.yml) | Immagine principale: la base comune |
| `ghcr.io/kasull-454/moissanite-chiyuki` | [`recipe-chiyuki.yml`](recipes/recipe-chiyuki.yml) | Moissanite OS + Caelestia e aggiunte personali |
| `ghcr.io/kasull-454/moissanite-kaname` | [`recipe-kaname.yml`](recipes/recipe-kaname.yml) | Moissanite OS + Caelestia e aggiunte personali |

Chiyuki e Kaname sono costruite **sopra** `moissanite-os`: ereditano tutto e aggiungono solo le loro parti. Una modifica a `recipe-j58.yml` arriva quindi a tutte e tre le immagini.

### Moissanite OS (base)

- **Kernel CachyOS** al posto di quello Fedora, con le impostazioni CachyOS (metapacchetto `moissanite-cachy-meta`), ananicy-cpp e gli scheduler [sched-ext](https://github.com/sched-ext/scx) (`scx-scheds`, `scx-manager`, `scxctl`)
- **Gestione energetica** con `tuned` + `tuned-ppd` (TLP rimosso); `falcond` per i profili di gioco; `lact`, CoolerControl, `ryzenadj`
- **Effetti KWin** [Glass](https://github.com/4v3ngR/kwin-effects-glass), [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx) e [KWin NG](https://github.com/Morzilla/kwin-ng) (NG Launch, NG Title Tone, NG Edge Light), **compilati durante la build** contro il KWin dell'immagine (sempre allineati, niente COPR in ritardo)
- **Plasmoidi** extra (desktop widget, GameModer, Tailscale, Wallpaper Effects) e tinta GTK4 [adw-tint-kde](https://github.com/n3thshan/adw-tint-kde)
- **Virtualizzazione**: libvirt/QEMU con virt-manager, Podman, [WinBoat](https://github.com/TibixDev/winboat)
- **Driver XP-Pen** per Artist 15.6 Pro V2: a ogni build viene scaricata e installata l'ultima versione dal sito ufficiale ([`xppen-latest.sh`](files/scripts/xppen-latest.sh))
- **Pacchetti Moissanite** dal COPR [chaotic-moissanite](https://copr.fedorainfracloud.org/coprs/kasull/chaotic-moissanite/): i metapacchetti `sic-tools` (SiC-tty, StratoTanker, BlackBird Beauty), `chiyuki-plasma` (decorazione Chiyuki, BlackBird HUD e Launcher, cursori Layan) e `desktop-ng-full` (suite [desktop-ng](https://copr.fedorainfracloud.org/coprs/morzilla/desktop-ng/): Breeze-NG, Dolphin-NG, ecc.), più Floorp
- **App e strumenti**: LibreOffice, Kdenlive, gaze, irori, starship, fish, Syncthing, topgrade, Rust/Cargo, pipx
- **Flatpak di sistema**: EasyFlatpak (al posto di Bazaar), LocalSend, Gear Lever, Fedora Media Writer, Kontainer e altri

### Chiyuki e Kaname (varianti)

- **[Caelestia](https://github.com/ladybug-me/caelestia-kde)** per KDE, compilato dal tag fissato nel recipe (non attivo di default: si attiva con `caelestia install` al primo avvio)
- **NextDNS**: si configura una volta con `sudo moissanite-nextdns-setup`

## Canali di aggiornamento

| Canale | Tag | Quando | Per chi |
|---|---|---|---|
| **testing** (beta) | `:testing` | costruito ogni **domenica notte** | VM di prova |
| **stable** | `:latest` | promosso ogni **venerdì** | PC in uso |

Il venerdì **non** viene ricostruito nulla: le immagini `testing` provate durante la settimana vengono copiate così come sono su `latest` ([`promote.yml`](.github/workflows/promote.yml)).

Un push su `main` non pubblica nulla da solo: le novità entrano nel giro della domenica successiva. Da *Actions* si può comunque lanciare una build a mano.

Per **bloccare la promozione** del venerdì (se in VM qualcosa non va):

```bash
gh variable set HOLD_STABLE --body true -R Kasull-454/Moissanite-Linux
```

e `--body false` per sbloccarla.

## Installazione

Da un sistema Fedora Atomic o uBlue già installato (es. Aurora). Sostituisci `moissanite-os` con `moissanite-chiyuki` o `moissanite-kaname` per le varianti, e `latest` con `testing` per il canale beta.

1. Primo passaggio all'immagine non firmata, per installare chiavi e regole di firma:
   ```bash
   rpm-ostree rebase ostree-unverified-registry:ghcr.io/kasull-454/moissanite-os:latest
   ```
2. Riavvia:
   ```bash
   systemctl reboot
   ```
3. Passa all'immagine firmata:
   ```bash
   rpm-ostree rebase ostree-image-signed:docker://ghcr.io/kasull-454/moissanite-os:latest
   ```
4. Riavvia di nuovo:
   ```bash
   systemctl reboot
   ```

Da lì il sistema si aggiorna da solo seguendo il tag scelto.

### Tornare indietro

Gli aggiornamenti si applicano al riavvio e la versione precedente resta selezionabile all'avvio. Da terminale:

```bash
rpm-ostree rollback
```

Per tenere una versione che funziona anche dopo altri aggiornamenti:

```bash
sudo ostree admin pin 0
```

## ISO

Da *Actions → Build ISO → Run workflow* si sceglie immagine (`moissanite-os`, `moissanite-chiyuki`, `moissanite-kaname`) e canale (`latest` o `testing`). La ISO viene caricata come artifact del workflow.

Per la VM di prova basta una ISO `testing` installata una volta: poi si aggiorna da sola.

## Struttura del repo

```
recipes/          recipe-j58.yml (base), recipe-chiyuki.yml, recipe-kaname.yml,
                  varianti-comune.yml (moduli condivisi dalle due varianti)
files/system/     file copiati nella root dell'immagine
files/scripts/    script usati nei recipe (es. driver XP-Pen)
files/dnf/        file .repo locali (chaotic-moissanite, Gundu Labs, WinBoat fissato su Fedora 44)
.github/workflows build.yml (testing), promote.yml (stable), Build ISO.yml
```

## Verifica della firma

Le immagini sono firmate con [cosign](https://github.com/sigstore/cosign). Con il file `cosign.pub` di questo repo:

```bash
cosign verify --key cosign.pub ghcr.io/kasull-454/moissanite-os
```
