# Rust All-in-One Pterodactyl Egg 4.2.0 with Ferrite Support

[English](README.md) | **Italiano**

> **Plugin ed estensioni per Unity su Ferrite (facoltativo):** [Oxide.Ext.FerritePort](https://github.com/scalbox/Oxide.Ext.FerritePort) è un'estensione, dello stesso autore di questo egg, che adatta a Ferrite i plugin (`.cs`) e le estensioni (`Oxide.Ext.*.dll`) scritti per il Rust basato su Unity, mentre il server li carica. Applica le correzioni di [rust-ferrite-port](https://github.com/scalbox/rust-ferrite-port), non richiede conversioni a mano e registra in un report ogni file modificato. Funziona allo stesso modo con Oxide e con Carbon. L'egg non la richiede: aggiungila al server quando vuoi questa conversione automatica.

Un unico egg Pterodactyl per eseguire server dedicati Rust sia sul motore classico sia su **Ferrite**, il nuovo motore di Rust pubblicato sul branch Steam `new-engine`. Supporta Vanilla, Oxide e Carbon su entrambi i motori e include un'immagine Docker dedicata per Ferrite.

> **Stato:** Ferrite riceve aggiornamenti frequenti, e molti plugin ed estensioni scritti per il server classico vanno adattati prima di funzionare su Ferrite. Prova le modifiche su un server separato prima di usarle in produzione.

## Punti principali

- **Supporto a Rust Ferrite con Oxide e Carbon.** L'egg installa, aggiorna e ripara automaticamente entrambi i framework, con le stesse variabili e lo stesso flusso di lavoro, accanto al server Rust classico dell'egg All-in-One originale.
- **Gestione integrata delle estensioni Chaos NPC e Carbon Aliases.** Su Ferrite l'egg scarica, aggiorna e collega per te `Oxide.Ext.ChaosNPC.dll` e `Oxide.Ext.CarbonAliases.dll`, ognuna con il proprio interruttore nella scheda **Startup**. L'egg All-in-One originale non offre queste due estensioni, e non serve nessun plugin downloader. I server Rust classici ignorano questi due interruttori (vedi [Rust classico e Ferrite](#rust-classico-e-ferrite)).
- **Chaos, Discord e RustEdit** sono gestite allo stesso modo, quindi su Ferrite tutte e cinque le estensioni restano aggiornate senza caricamenti manuali finché **Framework Update** è attivo (vedi [Estensioni](#estensioni)).
- **Aggiornamenti e riparazioni automatici** di Rust e del framework scelto a ogni avvio di Ferrite.
- **Guida allo sviluppo di plugin per Oxide e Carbon**, con gli assembly da referenziare, un unico progetto IDE per entrambi i framework e un server Ferrite locale per i test (vedi [Sviluppo di plugin](#sviluppo-di-plugin)).
- **Guida per gli hosting che offrono solo l'egg Rust standard**: Ferrite con Oxide o Carbon sull'immagine `games:rust`, senza questo egg, in inglese e in italiano (vedi la [guida in PDF](docs/Guida-Rust-Ferrite-Oxide-Carbon-Pterodactyl.pdf)).

## Indice

- [Punti principali](#punti-principali)
- [Panoramica](#panoramica)
- [Progetto di base e crediti](#progetto-di-base-e-crediti)
- [Come funziona l'egg](#come-funziona-legg)
- [Ciclo di vita del server Ferrite](#ciclo-di-vita-del-server-ferrite)
  - [Struttura delle cartelle](#struttura-delle-cartelle)
  - [Installazione e reinstallazione](#installazione-e-reinstallazione)
  - [Avvio](#avvio)
  - [Console, comandi e arresto](#console-comandi-e-arresto)
- [Framework di modding](#framework-di-modding)
  - [Oxide e Carbon su Ferrite](#oxide-e-carbon-su-ferrite)
- [Estensioni](#estensioni)
  - [Rust classico e Ferrite](#rust-classico-e-ferrite)
  - [Come le gestisce l'egg su Ferrite](#come-le-gestisce-legg-su-ferrite)
  - [Aggiungere una propria estensione](#aggiungere-una-propria-estensione)
  - [Compatibilità su Ferrite](#compatibilità-su-ferrite)
- [Usare l'egg in Pterodactyl](#usare-legg-in-pterodactyl)
  - [Requisiti](#requisiti)
  - [1. Scaricare l'egg](#1-scaricare-legg)
  - [2. Importare l'egg](#2-importare-legg)
  - [3. Creare un server Ferrite](#3-creare-un-server-ferrite)
  - [4. Passare a Ferrite un server esistente](#4-passare-a-ferrite-un-server-esistente)
  - [5. Aggiornare l'egg](#5-aggiornare-legg)
- [Variabili](#variabili)
- [Backup](#backup)
- [Sviluppo di plugin](#sviluppo-di-plugin)
  - [Requisiti di sviluppo](#requisiti-di-sviluppo)
  - [Assembly del server](#assembly-del-server)
  - [Progetto per l'IDE](#progetto-per-lide)
  - [Eseguire un server Ferrite in locale](#eseguire-un-server-ferrite-in-locale)
    - [Windows](#windows)
    - [Linux](#linux)
    - [Lavorare con il server locale](#lavorare-con-il-server-locale)
- [Risoluzione dei problemi](#risoluzione-dei-problemi)
- [Supporto](#supporto)
- [Contenuto del repository](#contenuto-del-repository)
- [Licenza](#licenza)

## Panoramica

| Caratteristica | Rust classico | Rust Ferrite (`new-engine`) |
|---|---|---|
| Branch Steam | `public`, `release`, `staging`, `aux01-staging`, `aux02` | `new-engine` |
| Immagine Docker | `ghcr.io/sturdystubs/aioegg` (production, staging, beta) | `Ferrite - Debian 13 GHCR` |
| Framework | Vanilla, Oxide, Carbon, Carbon Minimal | Vanilla, Oxide, Carbon, Carbon Minimal (build per Ferrite) |
| Metodo di download | SteamCMD o DepotDownloader | SteamCMD o DepotDownloader |
| Estensioni | Chaos, Discord, RustEdit | Chaos, Chaos NPC, Discord, RustEdit, Carbon Aliases (DLL ufficiali) |
| Console | Console standard di Pterodactyl | Log del server mostrato in console, comandi inviati via WebRCON |

Lo stesso server può passare da un motore all'altro: seleziona la **Version** e l'immagine Docker corrispondenti nella scheda **Startup**, poi reinstalla.

## Progetto di base e crediti

La versione 4.2.0 di questo egg estende l'egg **Rust All-in-One** di SturdyStubs (versione 4.0.1). Il percorso Rust classico, le sue variabili e le sue tre immagini Docker sono quelli del progetto originale. Il percorso Ferrite, l'immagine Docker per Ferrite e la relativa logica di installazione sono stati aggiunti sopra.

- [Rust All-in-One Pterodactyl Egg (Oxide/Carbon) su Codefling](https://codefling.com/tools/rust-all-in-one-pterodactyl-egg-oxidecarbon)
- [SturdyStubs/AIO.Egg su GitHub](https://github.com/SturdyStubs/AIO.Egg)

L'AIO.Egg originale riporta la nota `Copyright (c) 2024 SturdyStubs` ed è distribuito con licenza MIT.

## Come funziona l'egg

L'egg sceglie uno di due percorsi in base alla variabile **Version**.

**Rust classico** (qualsiasi versione diversa da `new-engine`) funziona esattamente come nell'egg All-in-One originale. Lo script di installazione scarica il server con SteamCMD o DepotDownloader, e le immagini SturdyStubs gestiscono aggiornamenti, framework ed estensioni all'avvio.

**Rust Ferrite** (`new-engine`) usa una propria logica di installazione e di avvio:

- Lo script di installazione gira in `ghcr.io/ptero-eggs/installers:debian`. Installa SteamCMD e scrive uno script di controllo, `ferrite-server/control.sh`, che poi esegue la prima installazione.
- L'immagine `Ferrite - Debian 13 GHCR` avvia quello script di controllo a ogni avvio del server. L'immagine è basata su Debian 13 e include il runtime .NET 11, Node.js, `tini` e gli strumenti `curl`, `wget`, `htop`, `unzip`, `screen` e `ncdu`. Gira con l'utente `container` su nodi Linux x86-64.

Ogni percorso si protegge dall'immagine sbagliata. Un'immagine classica rifiuta di avviare un server `new-engine`, e l'immagine Ferrite rifiuta di avviare qualsiasi altra versione, con un messaggio che indica l'immagine da selezionare.

## Ciclo di vita del server Ferrite

### Struttura delle cartelle

Tutto ciò che riguarda Ferrite si trova in `/home/container/ferrite-server`:

| Percorso | Contenuto |
|---|---|
| `RustDedicated`, `bin/` | File del server Ferrite scaricati da Steam |
| `RustCarbonDedicated` | Launcher di Carbon, che avvia il server con Carbon |
| `control.sh` | Script di controllo scritto dall'installazione |
| `.aio-ferrite/` | Stato dell'egg: revisione installata, pacchetto del framework ed estensioni in cache |
| `oxide/` o `carbon/` | Cartella del framework con plugin, configurazioni, dati ed estensioni |
| `HarmonyMods/` | Mod Harmony |
| `server/<identity>/` | Mappa, salvataggi e configurazione del server |
| `logs/` | File di log del server (posizione predefinita di **Log File Location**) |
| `steamcmd/`, `steamapps/`, `DepotDownloader/` | Strumenti di download e metadati Steam |

### Installazione e reinstallazione

Tutto ciò che è descritto in questa sezione è automatico. Creare il server, oppure fare clic su **Reinstall Server** in **Settings**, è l'unica azione richiesta. Pterodactyl esegue allora lo script di installazione dell'egg, che:

- scarica SteamCMD e le librerie del client Steam;
- scrive un nuovo `control.sh`;
- scarica e verifica il branch `new-engine` di Rust;
- scarica il pacchetto del framework scelto e lo installa;
- scarica le estensioni attive.

L'avanzamento compare nella console durante l'installazione.

Una reinstallazione conserva i file esistenti, come plugin, configurazioni, dati e salvataggi. Reinstallare è anche il modo in cui una nuova versione dell'egg arriva a un server esistente, perché lo script di installazione scrive il nuovo `control.sh`.

### Avvio

A ogni avvio del server, l'egg esegue automaticamente questi controlli prima di lanciare Rust. Le variabili del pannello decidono quali vengono eseguiti.

| Controllo | Quando viene eseguito | Cosa fa |
|---|---|---|
| Riparazione | Sono cambiati il framework o il metodo di download, è cambiata la build di Rust, oppure un avvio precedente si è interrotto | Verifica i file di gioco e reinstalla il framework |
| Aggiornamento di Rust | **Auto Update** è `1` | Aggiorna Rust. Con **Validate Game Files** a `1` verifica anche i file e reinstalla il framework. Se arriva una nuova build di Rust, il pacchetto del framework viene riscaricato e reinstallato |
| Aggiornamento del framework | **Framework Update** è `1` | Scarica il pacchetto attuale del framework e lo installa solo se è cambiato o se manca il suo file di bootstrap o il launcher |
| Estensioni | È selezionato un framework | Scarica, collega o rimuove le estensioni gestite dall'egg (vedi [Estensioni](#estensioni)) |
| Lancio | Sempre | Costruisce la riga di comando dalle variabili del pannello e avvia `RustDedicated` (Vanilla e Oxide) o `RustCarbonDedicated` (Carbon) con gli stessi argomenti |

Oxide e Carbon sono attivi fin dal primo avvio. Vedi [Oxide e Carbon su Ferrite](#oxide-e-carbon-su-ferrite) per come viene installato ciascun framework.

### Console, comandi e arresto

- La console mostra il file di log del server mentre Rust lo scrive. Le righe che contengono la riga di comando o la password RCON vengono filtrate.
- I comandi scritti nella console vengono inviati al server via WebRCON su `127.0.0.1`. Finché WebRCON non è pronto, la console risponde `WebRCON is not ready yet.`
- Pterodactyl segna il server come avviato quando Rust stampa `Server startup complete`.
- Il pulsante **Stop** invia `quit` via WebRCON, così Rust salva e si chiude correttamente. Se WebRCON non è raggiungibile, il processo riceve `SIGINT`.

## Framework di modding

La variabile **Modding Framework** sceglie il framework su entrambi i motori. Su Ferrite l'egg scarica le build specifiche per Ferrite:

| Framework | Pacchetto per Ferrite |
|---|---|
| `vanilla` | Nessuno |
| `oxide` | Build Ferrite di Oxide.Rust da `downloads.oxidemod.com` (`Oxide.Rust-linux.zip`) |
| `carbon` | Build Ferrite di Carbon dalle release GitHub di Carbon (`ferrite_new_engine_build`, `Carbon.Linux.Debug.Ferrite.tar.gz`) |
| `carbon-minimal` | Lo stesso pacchetto di `carbon`, perché Carbon non pubblica una build Minimal per Ferrite. La console lo segnala a ogni avvio |

L'egg controlla ogni pacchetto prima di applicarlo. Un pacchetto Oxide deve contenere il bootstrap per Ferrite (`bin/Oxide.Rust.Bootstrap.dll`), e un pacchetto Carbon deve contenere il launcher per Ferrite (`RustCarbonDedicated`) e `carbon/managed/Carbon.Ferrite.dll`.

**Modding Root Directory** decide dove il framework tiene i suoi file:

- `oxide` o `carbon` usa la cartella predefinita del framework dentro `ferrite-server`.
- Un valore personalizzato viene risolto dentro `ferrite-server` e deve restarci. Oxide lo riceve come `+oxide.directory`. Carbon lo riceve per le sue cartelle di configurazioni, plugin, dati, lingue, estensioni e log, mentre i suoi file gestiti restano in `carbon`.

### Oxide e Carbon su Ferrite

Entrambi i framework eseguono gli stessi plugin scritti per Oxide (`RustPlugin`), caricano le estensioni dalla propria cartella `extensions` e vengono tenuti aggiornati dall'egg allo stesso modo. Cambiano il modo in cui si avviano e le cartelle in cui tengono i file:

| | Oxide | Carbon |
|---|---|---|
| Avviato con | `RustDedicated` | `RustCarbonDedicated`, con gli stessi argomenti |
| File di gioco | Oxide sostituisce `bin/Assembly-CSharp.dll` e aggiunge `bin/Oxide.Rust.Bootstrap.dll`. Dopo una verifica dei file di gioco, l'egg reinstalla Oxide prima dell'avvio | Carbon lascia `bin/` invariata e scrive le sue copie modificate degli assembly di gioco in `carbon/ferrite/patched` prima di ogni avvio |
| Plugin | `oxide/plugins` | `carbon/plugins` |
| Configurazioni, dati, lingue | `oxide/config`, `oxide/data`, `oxide/lang` | `carbon/configs`, `carbon/data`, `carbon/lang` |
| Estensioni | `oxide/extensions` | `carbon/extensions` |
| Assembly del framework | `oxide/.oxide` | `carbon/managed` |
| Tipi di plugin | `RustPlugin` | `RustPlugin` e `CarbonPlugin` |

I server che usavano una build Carbon precedente, che partiva da una mod Harmony, vengono migrati al primo avvio: Carbon rimuove `HarmonyMods/Carbon.Ferrite.dll` e ripristina i file di gioco che aveva modificato. Anche l'egg rimuove quel file ogni volta che reinstalla il framework.

## Estensioni

L'egg può gestire cinque estensioni, ognuna con il proprio interruttore. **Chaos NPC** e **Carbon Aliases** non sono disponibili nell'egg All-in-One originale: questo egg le aggiunge per i **server Ferrite**, così lì puoi fare a meno dei loro plugin downloader.

| Variabile | Estensione | Origine | Framework |
|---|---|---|---|
| `CHAOS_EXT` | Chaos Code (`Oxide.Ext.Chaos.dll`) | `oxide.chaoscode.io` | Oxide, Carbon |
| `CHAOS_NPC_EXT` | Chaos NPC (`Oxide.Ext.ChaosNPC.dll`) | `oxide.chaoscode.io` | Oxide, Carbon |
| `DISCORD_EXT` | Discord Extension (`Oxide.Ext.Discord.dll`) | uMod | Oxide, Carbon |
| `RUSTEDIT_EXT` | RustEdit (`Oxide.Ext.RustEdit.dll`) | `k1lly0u/Oxide.Ext.RustEdit` su GitHub | Oxide, Carbon |
| `CARBON_ALIASES_EXT` | Carbon Aliases (`Oxide.Ext.CarbonAliases.dll`) | Il link di download dell'autore, usato anche dal suo plugin downloader | Solo Oxide |

Carbon Aliases permette a Oxide di eseguire plugin scritti per Carbon, quindi l'egg la collega solo quando il framework è Oxide.

### Rust classico e Ferrite

Chi gestisce ciascun interruttore dipende dal motore:

| Estensioni | Server Rust classici | Server Ferrite |
|---|---|---|
| Chaos, Discord, RustEdit | Installate dalle immagini All-in-One originali, come nell'egg originale | Scaricate, aggiornate e collegate da questo egg |
| Chaos NPC, Carbon Aliases | **Non gestite.** Gli interruttori vengono ignorati. Installa queste estensioni a mano o con il plugin downloader dell'autore (`ChaosNPCDownloader.cs`, `CarbonAliasesDownloader.cs`) | Scaricate, aggiornate e collegate da questo egg (Carbon Aliases solo con Oxide) |

Il percorso classico gira sulle immagini originali, la cui logica di avvio non fa parte di questo egg. Per questo Chaos NPC e Carbon Aliases sono implementate solo nel percorso Ferrite. Sui server classici i plugin downloader funzionano come previsto dai loro autori.

### Come le gestisce l'egg su Ferrite

La cartella delle estensioni è `<cartella del framework>/extensions`: `ferrite-server/oxide/extensions` con Oxide e `ferrite-server/carbon/extensions` con Carbon. Entrambi i framework caricano da lì le estensioni di terze parti. Con una **Modding Root Directory** personalizzata diventa `<Modding Root Directory>/extensions`.

- La DLL viene scaricata nella cache dell'egg, `ferrite-server/.aio-ferrite/extensions/`. Un download viene tenuto solo se è un assembly .NET (deve iniziare con l'intestazione `MZ`).
- La cartella delle estensioni riceve un **collegamento simbolico** al file in cache. Il collegamento indica all'egg quali file gestisce.
- Con **Framework Update** attivo, ogni avvio riscarica la DLL attuale. Se un download fallisce, resta in uso la copia precedente.
- Spegnendo un interruttore si rimuove il collegamento. La copia in cache resta disponibile per dopo.

### Aggiungere una propria estensione

Carica la DLL come file normale nella stessa cartella delle estensioni: `ferrite-server/oxide/extensions` con Oxide, `ferrite-server/carbon/extensions` con Carbon. L'egg non modifica, non aggiorna e non rimuove mai i file normali in quella cartella.

Per usare una tua build di un'estensione gestita dall'egg, elimina il collegamento dell'egg con lo stesso nome e carica il tuo file al suo posto. L'egg lo lascerà stare, e tenerlo aggiornato diventa compito tuo.

Non mettere estensioni in queste cartelle:

- `oxide/.oxide` e `carbon/managed` contengono gli assembly dei framework. Oxide carica comunque le estensioni di terze parti che trova in `oxide/.oxide`, ma registra un avviso che chiede di spostarle in `oxide/extensions`.
- `.aio-ferrite/extensions` è la cache dell'egg e viene sovrascritta dagli aggiornamenti.

### Compatibilità su Ferrite

Ferrite non è Unity, quindi le estensioni compilate per il server classico si caricano solo se Ferrite fornisce ciò che usano. Oxide e Carbon adattano questi assembly, dove possibile, quando li caricano. Controlla il log del server dopo aver attivato un'estensione, e usa una versione compatibile con Ferrite quando l'autore la pubblica.

Alcuni plugin downloader, come `ChaosExtensionDownloader.cs`, `ChaosNPCDownloader.cs` e `CarbonAliasesDownloader.cs`, salvano le estensioni in `Interface.Oxide.ExtensionDirectory`. Su Ferrite questa cartella è `oxide/.oxide` con Oxide e `carbon/extensions` con Carbon. Sui server Ferrite usa invece gli interruttori dell'egg:

1. Rimuovi i plugin downloader da `oxide/plugins` o `carbon/plugins`.
2. Elimina le copie che hanno lasciato: in `oxide/.oxide` con Oxide, oppure i file normali con lo stesso nome in `carbon/extensions` con Carbon. L'egg non sostituisce mai un file normale con il suo collegamento.
3. Attiva gli interruttori corrispondenti e riavvia il server.

Sui server classici continua a usare i plugin per Chaos NPC e Carbon Aliases.

## Usare l'egg in Pterodactyl

### Requisiti

- Pterodactyl Panel 1.x con Wings su nodi **Linux x86-64**. L'egg è provato sul Panel 1.12.
- Nodi in grado di scaricare immagini pubbliche da `ghcr.io` (GitHub Container Registry). Non servono credenziali per il registry.

### 1. Scaricare l'egg

| Origine | Riferimento all'immagine Ferrite | Consigliato per |
|---|---|---|
| [Ultima release](https://github.com/scalbox/rust-all-in-one-ferrite-pterodactyl-egg/releases/latest) → `egg-rust-all-in-one-4-2-0-plus-ferrite.json` | `:sha-<commit>`, fissato sull'immagine costruita per quella release | Server in produzione |
| [`egg-rust-all-in-one-4-2-0-plus-ferrite.json`](egg-rust-all-in-one-4-2-0-plus-ferrite.json) in questo repository | `:debian13`, che punta sempre alla build più recente | Test |

L'egg di una release usa sempre la stessa immagine, quindi puoi tornare a una versione precedente importando l'egg di quella release. Non importare `egg-rust-all-in-one-ferrite.template.json`: è il sorgente usato per generare gli egg pubblicati e fa riferimento a un'immagine che esiste solo durante la build.

### 2. Importare l'egg

- **Egg nuovo:** vai in **Admin → Nests**, scegli un nest (o creane uno per Rust) e fai clic su **Import Egg**. Carica il file JSON e seleziona il nest.
- **Egg esistente:** apri l'egg in **Admin → Nests**, seleziona il file JSON in **Egg File** in fondo alla scheda **Configuration** e fai clic su **Update Egg**. Script, immagini e variabili dell'egg vengono sostituiti; i server esistenti mantengono l'immagine Docker selezionata finché non la cambi.

Il container di installazione, il comando di avvio e le variabili arrivano dal file JSON. Non servono modifiche manuali nel pannello.

### 3. Creare un server Ferrite

1. In **Admin → Servers → Create New**, seleziona il nest e l'egg **Rust All-in-One Pterodactyl Egg 4.2.0 with Ferrite Support**.
2. Assegna l'**allocazione primaria** per la porta di gioco, più un'allocazione per ciascuna tra **Query Port**, **RCON Port** e **App Port** che deve essere raggiungibile dall'esterno, e inserisci quei numeri nelle variabili corrispondenti.\
   Gli utenti del server vedono queste tre variabili in sola lettura: solo un amministratore può cambiarle, qui o in seguito in **Admin → Servers → (server) → Startup**.
3. In **Docker Image**, seleziona **Ferrite - Debian 13 GHCR**.
4. Imposta le variabili di avvio:
   - **Modding Framework**: `vanilla`, `oxide`, `carbon` o `carbon-minimal`;
   - **Modding Root Directory**: `oxide` per Oxide, `carbon` per Carbon;
   - **Version**: `new-engine`;
   - **Download Method**: `SteamCMD` (predefinito) o `DepotDownloader`;
   - **RCON Password**: una password robusta, che la console usa anche per inviare i comandi.
5. Assegna risorse sufficienti. Un'installazione Ferrite richiede diversi gigabyte di spazio su disco, prima ancora di mappe, plugin e backup.
6. Crea il server e attendi la fine dell'installazione, poi avvialo.

Il server è pronto quando la console mostra `Server startup complete`.

### 4. Passare a Ferrite un server esistente

1. Ferma il server e fai un backup.
2. Assicurati che il server usi questo egg. Se usa ancora l'egg All-in-One originale, aggiorna quell'egg con questo file JSON come descritto in [Importare l'egg](#2-importare-legg), oppure apri **Admin → Servers → (server) → Startup** e cambia l'egg del server con questo.
3. Nella scheda **Startup** del server, seleziona **Ferrite - Debian 13 GHCR** in **Docker Image** e imposta **Version** su `new-engine`.
4. Controlla **Modding Framework** e **Modding Root Directory**.
5. In **Settings**, fai clic su **Reinstall Server**.

Ferrite si installa in `ferrite-server`, separato dai file classici. Copia i plugin, le configurazioni e i dati che vuoi tenere nelle cartelle corrispondenti dentro `ferrite-server`. I file classici restano dove sono e continuano a occupare spazio finché non li elimini. Per tornare a Rust classico, seleziona un'immagine SturdyStubs e una **Version** classica, poi reinstalla.

### 5. Aggiornare l'egg

1. Scarica l'egg dalla nuova release e caricalo con **Update Egg**.
2. Per ogni server Ferrite, vai in **Admin → Servers → (server) → Startup**, seleziona **Ferrite - Debian 13 GHCR** in **Docker Image** e salva. L'egg di ogni release fa riferimento alla propria immagine, e un server mantiene l'immagine che gli è stata assegnata finché un amministratore non la seleziona di nuovo. La scheda **Startup** del server non può farlo, perché l'immagine precedente non è più tra quelle dell'egg.
3. Fai clic su **Reinstall Server** in **Settings**, così viene scritto il nuovo `control.sh`.

Wings scarica l'immagine selezionata al prossimo avvio del server.

## Variabili

Tutte le variabili dell'egg All-in-One originale sono mantenute. Questa tabella elenca quelle più importanti su Ferrite.

| Variabile | Predefinito | Effetto su Ferrite |
|---|---|---|
| Modding Framework (`FRAMEWORK`) | `vanilla` | Sceglie il pacchetto Ferrite da installare |
| Modding Root Directory (`MODDING_ROOT`) | `oxide` | Cartella del framework dentro `ferrite-server`. Impostala su `carbon` per Carbon. Ignorata con `vanilla` |
| Version (`VERSION`) | `public` | Deve essere `new-engine` per Ferrite |
| Download Method (`DOWNLOAD_METHOD`) | `SteamCMD` | Strumento usato per scaricare e verificare Rust |
| Auto Update (`AUTO_UPDATE`) | `1` | Aggiorna Rust a ogni avvio |
| Validate Game Files (`VALIDATE`) | `1` | Con Auto Update, verifica i file a ogni avvio e riapplica il framework. Ignorata quando Auto Update è `0` |
| Framework Update (`FRAMEWORK_UPDATE`) | `1` | Controlla il pacchetto del framework e aggiorna le estensioni a ogni avvio |
| Chaos / Discord / RustEdit (`CHAOS_EXT`, `DISCORD_EXT`, `RUSTEDIT_EXT`) | `0` | Attiva l'estensione gestita dall'egg |
| Chaos NPC (`CHAOS_NPC_EXT`) | `0` | Attiva l'estensione Chaos NPC gestita dall'egg. Solo Ferrite: i server classici la ignorano |
| Carbon Aliases (`CARBON_ALIASES_EXT`) | `0` | Attiva l'estensione Carbon Aliases gestita dall'egg quando il framework è Oxide. Solo Ferrite: i server classici la ignorano |
| Log File Location (`LOG_FILE`) | `logs/<data e ora>.log` | File di log dentro `ferrite-server`, mostrato in console |
| Save Interval (`SAVEINTERVAL`) | `600` | Intervallo di salvataggio automatico in secondi |
| Additional Arguments (`ADDITIONAL_ARGS`) | vuoto | Argomenti aggiuntivi da riga di comando, con le virgolette come in una shell |
| Debug Mode (`EGG_DEBUG`) | `0` | Stampa all'avvio branch, framework, revisione e impostazioni di aggiornamento |
| Mono Logging (`MONO_LOGGING`) | `0` | Solo Rust classico |

Nome del server, descrizione, porte, mappa, dimensione del mondo, seed, tag e le altre impostazioni del server funzionano allo stesso modo su entrambi i motori.

## Backup

I backup di Pterodactyl includono l'intera cartella del server, compresa `ferrite-server`.

Le estensioni gestite dall'egg sono salvate come collegamenti simbolici nella cartella delle estensioni. Nell'archivio del backup compaiono come collegamenti, mentre le DLL vere e proprie sono in `ferrite-server/.aio-ferrite/extensions/`. Il ripristino di un backup da Pterodactyl ricrea i collegamenti. Alcuni programmi di archiviazione su Windows saltano i collegamenti simbolici, quindi una cartella delle estensioni che contiene solo collegamenti può sembrare vuota dopo l'estrazione. Per lavorare con queste DLL in locale, prendile da `.aio-ferrite/extensions/`.

## Sviluppo di plugin

Questa sezione riguarda i plugin Oxide e Carbon. Entrambi i framework compilano i plugin dal sorgente sul server, e i passaggi sono gli stessi tranne dove una tabella o una nota indica il framework.

### Requisiti di sviluppo

Gli assembly di Ferrite usano .NET 11, quindi sulla macchina di sviluppo serve l'**SDK .NET 11**. I server non ne hanno bisogno: l'immagine Docker di Ferrite include già il runtime .NET 11.

**Windows**

```powershell
winget install Microsoft.DotNet.SDK.11
```

In alternativa puoi usare l'installer dalla [pagina di download di .NET 11](https://dotnet.microsoft.com/download/dotnet/11.0).

**Linux**

Usa il pacchetto SDK .NET 11 della tua distribuzione, se disponibile (vedi [Installare .NET su Linux](https://learn.microsoft.com/dotnet/core/install/linux)), oppure installalo per il tuo utente con lo script di Microsoft:

```bash
curl -L https://dot.net/v1/dotnet-install.sh -o dotnet-install.sh
chmod +x ./dotnet-install.sh
./dotnet-install.sh --channel 11.0
```

Lo script installa in `~/.dotnet`. Aggiungilo al profilo della shell, per esempio `~/.bashrc`:

```bash
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$PATH:$DOTNET_ROOT:$DOTNET_ROOT/tools"
```

**Verificare l'installazione**

```bash
dotnet --list-sdks
```

L'elenco deve contenere un SDK `11.0`. Se Rider non lo trova, imposta il percorso di `dotnet` in **Settings → Build, Execution, Deployment → Toolset and Build → .NET CLI executable path**.

### Assembly del server

Per compilare plugin per Ferrite in un IDE come Rider o Visual Studio, fai riferimento agli assembly di un server Ferrite con installato il tuo framework. Prendi queste cartelle da `ferrite-server` in un backup o tramite il file manager del pannello, oppure dalla cartella di un [server locale](#eseguire-un-server-ferrite-in-locale):

| Cartella | Framework | Contenuto | Serve per |
|---|---|---|---|
| `bin/` | Entrambi | Assembly di gioco: `Assembly-CSharp.dll`, `Facepunch.*`, `Rust.*`, `Ferrite.*` e le altre librerie del server | Tipi di Rust come `BasePlayer` e `BaseEntity`, e l'API del motore Ferrite |
| `oxide/.oxide/` | Oxide | Assembly di Oxide: `Oxide.Core`, `Oxide.CSharp`, `Oxide.Rust`, `Oxide.Ferrite`, `Oxide.References` e le altre librerie di Oxide | `RustPlugin`, attributi dei plugin, hook e `Interface.Oxide` |
| `carbon/managed/` | Carbon | Assembly di Carbon: `Carbon`, `Carbon.Common`, `Carbon.SDK` e gli altri, più `packages/Carbon.Oxide.dll` | `CarbonPlugin`, `RustPlugin` tramite la compatibilità Oxide di Carbon, attributi dei plugin e hook |
| `.aio-ferrite/extensions/` | Entrambi | Le estensioni gestite dall'egg, come Chaos, Discord o Carbon Aliases | Solo per i plugin che usano queste estensioni |

Note:

- Da `bin/` servono solo le DLL che si trovano direttamente nella cartella. Il [progetto per l'IDE](#progetto-per-lide) non usa le sue sottocartelle, come `linux-x64`, quindi puoi tralasciarle.
- Ferrite gira su .NET 11, non su Unity. Fai riferimento agli assembly di `bin/`. La cartella `RustDedicated_Data/Managed` esiste solo nei server classici (Unity): in `ferrite-server` non c'è, e qui `RustDedicated` è soltanto un piccolo script di avvio. Il codice scritto per gli assembly classici può usare tipi Unity che Ferrite non ha, e allora non compila sul server.
- Non fare riferimento alle estensioni che i plugin downloader hanno salvato in `oxide/.oxide/`, come `Oxide.Ext.Chaos.dll` o `Oxide.Ext.CarbonAliases.dll`. Usa le copie in `.aio-ferrite/extensions/`. Il [progetto per l'IDE](#progetto-per-lide) qui sotto le esclude già.
- Riprendi gli assembly dopo un aggiornamento di Rust, Oxide o Carbon, così il progetto corrisponde al server.

### Progetto per l'IDE

Il framework compila i plugin dal sorgente sul server, quindi il progetto per l'IDE serve solo per il completamento del codice e i controlli di compilazione. Crea una cartella per i tuoi plugin e aggiungi questo file di progetto, per esempio `FerritePlugins.csproj`, accanto ai file `.cs`. Lo stesso progetto vale per entrambi i framework:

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

Imposta `FerriteServer` sulla cartella che contiene gli assembly: la cartella di un server locale, oppure la cartella `ferrite-server` copiata dal pannello. Imposta `ModdingFramework` su `oxide` o `carbon`. Se i tuoi plugin usano un'estensione gestita dall'egg, togli il commento al riferimento e copia `.aio-ferrite/extensions/` nella stessa cartella. Apri il progetto in Rider o Visual Studio, oppure controllalo da terminale con `dotnet build`. Per provare un plugin, copia il suo file `.cs` in `oxide/plugins` o `carbon/plugins` sul server; non pubblicare la DLL compilata dall'IDE.

Simboli del preprocessore che ciascun framework definisce quando compila i plugin su Ferrite:

| Simbolo | Oxide | Carbon |
|---|---|---|
| `FERRITE`, `RUST`, `OXIDE_PUBLICIZED` | Sì | Sì |
| `OXIDE`, `OXIDEMOD`, `RUST_FERRITE` | Sì | No |
| `CARBON` | No | Sì |

Oxide definisce anche simboli di versione come `RUST_2_0_8022`, e Carbon definisce `WIN` o `UNIX` per il sistema operativo.

Differenze rispetto al server classico:

- I tipi del motore come `Vector3` e `Transform` si trovano nello spazio dei nomi `Ferrite`. Usa `using Ferrite;` al posto di `using UnityEngine;`.
- Oxide e Carbon adattano parte del codice Unity quando compilano i plugin su Ferrite. Un plugin che usa tipi `UnityEngine` può quindi caricarsi sul server mentre l'IDE segnala errori. Aggiorna quel codice ai tipi di Ferrite.
- Sul server, Oxide e Carbon rendono accessibili ai plugin i membri non pubblici degli assembly di gioco (`OXIDE_PUBLICIZED`). L'IDE usa gli assembly originali, quindi segnala quei membri come inaccessibili.
- Usa `#if FERRITE` per il codice che deve compilare anche per un server classico, e `#if CARBON` o `#if OXIDE` per il codice che dipende dal framework.
- I plugin basati su `RustPlugin` funzionano su entrambi i framework. I plugin basati su `CarbonPlugin` funzionano su Carbon, e su Oxide richiedono l'estensione Carbon Aliases.

### Eseguire un server Ferrite in locale

Per provare velocemente i plugin puoi eseguire un server Ferrite con Oxide o Carbon sulla tua macchina, senza Pterodactyl. I passaggi qui sotto fanno a mano ciò che l'egg fa sul pannello. Servono circa 10 GB di spazio libero su disco. Il server include il proprio runtime .NET in `bin/win-x64` o `bin/linux-x64`.

Installa un solo framework per cartella del server. Oxide modifica `bin/Assembly-CSharp.dll`, mentre Carbon legge i file di gioco originali, quindi una cartella che aveva Oxide va verificata con SteamCMD prima di installarci Carbon.

#### Windows

Esegui questi comandi in PowerShell. L'esempio usa `C:\Ferrite`; va bene qualsiasi cartella fuori da quelle sincronizzate come Dropbox o OneDrive.

1. Installa SteamCMD e scarica il branch `new-engine` di Rust:

   ```powershell
   New-Item -ItemType Directory -Force C:\Ferrite\steamcmd, C:\Ferrite\server\logs | Out-Null
   Invoke-WebRequest https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip -OutFile C:\Ferrite\steamcmd.zip
   Expand-Archive C:\Ferrite\steamcmd.zip C:\Ferrite\steamcmd -Force
   C:\Ferrite\steamcmd\steamcmd.exe +force_install_dir C:\Ferrite\server +login anonymous +app_update 258550 -beta new-engine validate +quit
   ```

   Al primo avvio SteamCMD si aggiorna da solo e può chiudersi prima di scaricare Rust. Ripeti l'ultimo comando finché non riporta `Success! App '258550' fully installed.`

2. Installa il framework estraendo il suo pacchetto per Ferrite nella cartella del server.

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

3. Avvia il server. Con Oxide usa `RustDedicated.exe`:

   ```powershell
   cd C:\Ferrite\server
   .\RustDedicated.exe -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs\local.log
   ```

   Con Carbon usa `RustCarbonDedicated.exe` con gli stessi argomenti:

   ```powershell
   cd C:\Ferrite\server
   .\RustCarbonDedicated.exe -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs\local.log
   ```

   Microsoft Defender può mettere in quarantena `RustCarbonDedicated.exe` con un rilevamento basato su machine learning (`Trojan:Win32/Bearfoos.B!ml`), come è successo durante le prove di questa guida. In quel caso, verifica che l'archivio scaricato corrisponda a `SHA256SUMS.txt` della stessa release di Carbon, e invia il file a Microsoft per l'analisi prima di decidere se ripristinarlo.

#### Linux

Questi comandi seguono gli stessi passaggi dello script di controllo dell'egg. Installa prima i pacchetti che servono a SteamCMD (su Debian e Ubuntu, `lib32gcc-s1`); il [Dockerfile](Dockerfile) elenca tutti i pacchetti usati dall'immagine Ferrite.

1. Installa SteamCMD e scarica il branch `new-engine` di Rust:

   ```bash
   mkdir -p ~/ferrite/steamcmd ~/ferrite/server/logs && cd ~/ferrite
   curl -L https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz | tar -xz -C steamcmd
   ./steamcmd/steamcmd.sh +force_install_dir "$HOME/ferrite/server" +login anonymous +app_update 258550 -beta new-engine validate +quit
   mkdir -p ~/.steam/sdk32 ~/.steam/sdk64
   cp steamcmd/linux32/steamclient.so ~/.steam/sdk32/
   cp steamcmd/linux64/steamclient.so ~/.steam/sdk64/
   ```

2. Installa il framework estraendo il suo pacchetto per Ferrite nella cartella del server.

   Oxide:

   ```bash
   curl -L https://downloads.oxidemod.com/artifacts/Oxide.Rust/ferrite/Oxide.Rust-linux.zip -o Oxide.Rust-linux.zip
   unzip -o Oxide.Rust-linux.zip -d server
   ```

   Carbon:

   ```bash
   curl -L https://github.com/CarbonCommunity/Carbon/releases/download/ferrite_new_engine_build/Carbon.Linux.Debug.Ferrite.tar.gz | tar -xz -C server
   ```

3. Avvia il server. Con Oxide usa `RustDedicated`:

   ```bash
   cd ~/ferrite/server
   LD_LIBRARY_PATH="$PWD/bin:$PWD" ./RustDedicated -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs/local.log
   ```

   Con Carbon usa `RustCarbonDedicated` con gli stessi argomenti:

   ```bash
   cd ~/ferrite/server
   LD_LIBRARY_PATH="$PWD/bin:$PWD" ./RustCarbonDedicated -batchmode -nographics +server.ip 127.0.0.1 +server.port 28015 +server.queryport 28017 +server.identity local +server.hostname "Local Ferrite" +server.level "Procedural Map" +server.worldsize 1000 +server.seed 1 +server.maxplayers 10 +rcon.ip 127.0.0.1 +rcon.port 28016 +rcon.web 1 +rcon.password "ChangeThisPassword" +app.port -1 -logfile logs/local.log
   ```

#### Lavorare con il server locale

- Il server è pronto quando l'output mostra `Server startup complete`. Con una mappa da 1000 m ci vuole circa un minuto su una macchina moderna.
- Salva un plugin in `server/oxide/plugins` o `server/carbon/plugins`. Il framework lo compila e lo carica da solo, e lo ricarica ogni volta che salvi il file. Errori di compilazione e output dei plugin compaiono nell'output del server e in `logs/local.log`.
- `+server.ip 127.0.0.1` e `+rcon.ip 127.0.0.1` rendono il server raggiungibile solo dalla tua macchina.
- Per fermare il server, invia `quit` via WebRCON (`ws://127.0.0.1:28016/<password>`) con un qualsiasi client RCON per Rust. Rust salva il mondo e si chiude.
- Per aggiornare Rust, esegui di nuovo il comando di SteamCMD. Con Oxide, estrai poi di nuovo il pacchetto Oxide, perché un aggiornamento di Rust sostituisce `bin/Assembly-CSharp.dll` con la versione senza Oxide. Carbon lascia `bin/` invariata e prepara i nuovi file di gioco al prossimo avvio. Per aggiornare il framework stesso, scarica ed estrai di nuovo il suo pacchetto.
- Fai puntare l'IDE agli assembly di questo server locale, come descritto in [Assembly del server](#assembly-del-server), così il progetto corrisponde al server su cui fai i test.

## Risoluzione dei problemi

| Messaggio o sintomo | Causa e soluzione |
|---|---|
| `Select the Ferrite - Debian 13 image for new-engine.` | **Version** è `new-engine` ma è selezionata un'immagine classica. Seleziona **Ferrite - Debian 13 GHCR**. |
| `Select an original All In One image for this Rust version.` | È selezionata l'immagine Ferrite per una versione classica. Seleziona un'immagine SturdyStubs oppure imposta **Version** su `new-engine`. |
| `Ferrite: Modding Root Directory must be inside ferrite-server.` | La cartella personalizzata del framework punta fuori da `ferrite-server`. Usa un percorso relativo oppure `oxide` / `carbon`. |
| `Ferrite: Reinstall to retrieve the Ferrite files.` | Mancano i file di Ferrite. Fai clic su **Reinstall Server**. |
| `Ferrite: The download did not leave a complete Ferrite installation.` | SteamCMD o DepotDownloader non hanno completato il download. Controlla lo spazio libero su disco e avvia di nuovo il server. |
| `Ferrite: The Oxide archive is missing the Ferrite bootstrap.` o `The Carbon archive is missing the Ferrite launcher.` | Il pacchetto del framework pubblicato è incompleto. L'avvio si ferma prima di modificare il framework installato. Riprova più tardi, oppure imposta **Framework Update** su `0` per mantenere la versione attuale. |
| `Ferrite: Invalid quoting in Additional Arguments.` | Una virgoletta in **Additional Arguments** non è chiusa. Correggi le virgolette come faresti in una shell. |
| `Ferrite: could not attach the console to the log file ...` | Non è stato possibile seguire il file di log, quindi l'output del server non arriva in console. Controlla **Log File Location**. |
| `Ferrite: could not download <extension>.` | L'origine dell'estensione non era raggiungibile. Resta in uso la copia precedente, e il prossimo avvio riprova. |
| `WebRCON is not ready yet.` | Rust si sta ancora avviando. I comandi funzionano quando WebRCON è attivo. |
| Un'estensione è nella cartella ma non viene caricata | Non è ancora compatibile con Ferrite. Il log del server spiega il motivo. |
| Un interruttore è attivo ma l'egg non collega la sua estensione | In `oxide/extensions` o `carbon/extensions` c'è un file normale con lo stesso nome, per esempio lasciato da un plugin downloader. L'egg non sostituisce mai i file normali: eliminalo e riavvia il server. |
| Il server non parte dopo una modifica di **RCON Password** | Rust rifiuta le password deboli. Usa una password lunga con lettere, numeri, `.`, `_` o `-`. |

Imposta **Debug Mode** su `1` per stampare all'avvio la revisione di Rust rilevata e le impostazioni di aggiornamento.

## Supporto

Segnala problemi e suggerimenti nelle [Issues](https://github.com/scalbox/rust-all-in-one-ferrite-pterodactyl-egg/issues) del repository. Indica:

- la versione dell'egg (la release che hai importato, oppure `main`);
- **Version**, **Modding Framework** e **Download Method** del server;
- le righe rilevanti della console o del log del server, senza password e altri dati riservati.

I problemi di un plugin o di un'estensione riguardano il suo autore. I problemi di Oxide o Carbon su Ferrite riguardano quei progetti.

## Contenuto del repository

| File | Scopo |
|---|---|
| `egg-rust-all-in-one-4-2-0-plus-ferrite.json` | Egg pronto da importare, con l'immagine `:debian13` |
| `egg-rust-all-in-one-ferrite.template.json` | Sorgente degli egg pubblicati |
| `Dockerfile` | Immagine Docker per Ferrite |
| `README.md`, `README.it.md` | Questa documentazione in inglese e in italiano |
| `docs/` | Guida all'uso di Ferrite con Oxide o Carbon sull'egg Rust standard di Pterodactyl, in inglese (`guide-ferrite.html`, `Guide-Rust-Ferrite-Oxide-Carbon-Pterodactyl.pdf`) e in italiano (`guida-ferrite.html`, `Guida-Rust-Ferrite-Oxide-Carbon-Pterodactyl.pdf`) |
| `.github/workflows/publish-ferrite.yml` | Costruisce e pubblica l'immagine e gli egg delle release |
| `.github/changelog/<tag>.md` | Le novità di ogni release; seguite dalle release notes, sono anche il messaggio del suo tag |
| `.github/release-notes.md` | Testo aggiunto a ogni release dopo il suo changelog |
| `LICENSE` | Licenza MIT |

## Licenza

Questo progetto e l'AIO.Egg originale sono distribuiti con [licenza MIT](LICENSE).
