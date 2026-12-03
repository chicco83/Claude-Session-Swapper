# Changelog — Sposta-SessioniClaude

**Versione corrente:** 1.15 — 2026-12-03 15:00 (Europe/Rome)

## v1.15 — 2026-12-03 15:00
- **Pulizia dei dati personali nel repository pubblico.** Prima: il README conteneva i primi 8 caratteri di un identificativo account reale, usati come esempio, lo script un identificativo di sessione reale in un esempio e nei commenti due titoli di sessioni di lavoro, il changelog titoli di sessioni. Ora: esempi neutri (`account-1a2b3c4d`, identificativo di soli zeri, nessun titolo). Nessun cambio di codice nello script. Restano nella storia git dei commit precedenti (riscriverla richiederebbe un push forzato: scelta di non farlo, frammenti di basso rischio).
- **Licenza MIT** (file `LICENSE`, titolare indicato col nome utente GitHub). Prima: nessuna licenza, quindi nessun permesso di riuso per chi vede il repository.
- **Rollback:** copiare in questa cartella `storico/Sposta-SessioniClaude_v1.14_2026-12-03_1200.ps1` (stesso codice, con gli esempi vecchi).

## v1.14 — 2026-12-03 12:00
- **v1.14 — worktree raggruppati per progetto originale.** Prima: `Cartella = cwd`, e le sessioni create in un worktree (`C:\Windows\Temp\<progetto>\<nome-casuale>`, nome diverso in ogni account) comparivano come due progetti diversi, con colori diversi, nei due pannelli. Ora: `Cartella = originCwd` se presente, altrimenti `cwd`. Solo visualizzazione; la sincronizzazione usa il nome del file e non cambia.
- **Verificato (2026-12-03), su copie delle schede e con `Close-App`/`Start-App` neutralizzate:** parser 0 errori; scheda nascosta resa visibile da Copia e rimessa com'era da Ripristino (hash uguale); scheda più vecchia aggiornata da Copia e ripristinata (hash uguale); le due sessioni create in un worktree ora hanno la stessa cartella. **Non provato:** apertura della finestra v1.14 e sincronizzazione automatica su schede vere.
- **Incidente di prova (2026-12-03):** il primo giro di prova ha chiamato `Invoke-Ripristino` senza neutralizzare `Close-App`, e ha chiuso e riaperto l'app Claude vera (13 processi), interrompendo la sessione di lavoro. Le prove sulle copie ora neutralizzano sempre `Close-App` e `Start-App`.
- **Rollback:** copiare in questa cartella `storico/Sposta-SessioniClaude_v1.12_2026-11-30_1300.ps1` (v1.12: identificativo da `cliSessionId`, senza i punti precedenti).

## v1.13 — 2026-11-30 16:00
- **v1.13 — la sessione si riconosce dal nome del file.** Prima: `Id = cliSessionId`. Ora: `Id` = nome del file della scheda (`local_<id>`, uguale in tutti gli account perché Copia e Sposta lo mantengono); il `cliSessionId` resta in `.Cli`. Perché: l'app cambia il `cliSessionId` quando la conversazione riparte, e la stessa sessione risultava diversa nei due account (titolo diverso nei due account): Copia diceva «già presente» e non faceva nulla.
- **v1.13 — l'aggiornamento alla scheda più recente copia anche** `cliSessionId`, `priorCliSessionIds`, `priorCliSessionLeftAt`, `cliSessionIdsLeftSinceAnswer`: senza, la scheda aggiornata riaprirebbe la conversazione vecchia.
- **v1.13 — schede nascoste.** L'app segna una sessione cancellata con un file `deleted_<id>` accanto alla scheda: la scheda resta su disco ma l'app non la mostra. Nel personale ce n'erano 9 (cancellate il 3/11). Ora: titolo preceduto da `[nascosta]`; la sincronizzazione automatica le ignora (rispetta la cancellazione); Copia/Sposta verso quell'account la rende di nuovo visibile spostando il segno in backup.
- **v1.13 — Copia/Sposta su una scheda già presente e più vecchia la aggiorna** (prima: non faceva nulla). Annullabile con Ripristina (azione `Riattiva` nel registro). `-Sessioni` accetta nome scheda, `<id>` o `cliSessionId`.

## v1.12 — 2026-11-30 13:00
- **Correzione: errore all'avvio** "Operazione di indicizzazione non riuscita. Il valore dell'indice della matrice è null" (riga 877). Causa: una scheda senza il campo `cliSessionId`: l'app lo toglie a sessioni appena create o riprese e tiene solo `lastAssistantCliSessionId` / `priorCliSessionIds` (trovata sul PC di casa: una sessione del 28/11 dell'account con 57 schede). Lo script usava `cliSessionId` come identificativo della sessione: risultava vuoto e la tabella degli identificativi non accetta chiavi vuote, quindi la finestra si fermava all'apertura.
- Prima: `Id = cliSessionId`. Ora: nuova funzione `Get-IdScheda`, che prende in ordine `cliSessionId`, `lastAssistantCliSessionId`, l'ultimo di `priorCliSessionIds`, `sessionId`, il nome del file; l'identificativo non è mai vuoto. Le sessioni con `cliSessionId` (quasi tutte) hanno lo stesso identificativo di prima.
- Osservato (non cambia lo script): l'app ora tiene anche un file `archived-sessions.idx` per organizzazione con l'elenco delle schede archiviate. Sul PC di casa coincide con `isArchived` delle schede (33 su 33 e 25 su 25), anche dopo le archiviazioni fatte dallo script: l'app sembra ricostruirlo dalle schede. Da ricontrollare se un'archiviazione fatta dallo script non comparisse nell'app.
- **Verificato (2026-11-30):** parser PowerShell 0 errori; `Get-Schede` provata in sola lettura sulle schede vere dei due account: 57 e 68 schede, 0 identificativi vuoti, tutti distinti. **Non provato:** l'avvio della finestra (non lanciabile da una sessione Claude).
- **Rollback:** copiare in questa cartella `storico/Sposta-SessioniClaude_v1.11_2026-11-26_1006.ps1` (che però si ferma con l'errore finché esiste una scheda senza `cliSessionId`).

## v1.11 — 2026-11-26 10:06
- **Modalità predefinita: Copia.** Prima: all'apertura della finestra era selezionato **Sposta** e da riga di comando `-Modalita` valeva `Sposta`. Ora: **Copia (in entrambi)** è già selezionata e `-Modalita` vale `Copia` se non indicato. Perché: chi alterna gli account vuole la sessione in entrambi (decisione S3, richiesta dell'utente 2026-11-26). **Sposta** resta disponibile (opzione nella finestra, `-Modalita Sposta`).
- **Versioni precedenti archiviate** nella cartella `storico/` del progetto (ignorata da git): script v1.1–v1.10, context e manuali precedenti. Nella cartella principale restano solo l'ultima versione di script, context e manuale, più `changelog.md`, `README.md`, `CLAUDE.md` e i file di configurazione. Nulla è stato cancellato: il rollback è copiare il file dallo storico.
- **Verificato (2026-11-26):** parser PowerShell 0 errori; controllo nel testo del file che il pulsante Copia ha `IsChecked="True"` e il parametro vale `Copia`. **Non provato:** l'aspetto della finestra con la nuova opzione predefinita (non lanciabile da una sessione Claude).
- **Rollback:** copiare in questa cartella `storico/Sposta-SessioniClaude_v1.10_2026-11-26_0932.ps1` (o `-Modalita Sposta` da riga di comando; nella finestra basta scegliere Sposta).

## v1.10 — 2026-11-26 09:32
- **Sincronizzazione automatica all'avvio.** Prima: archiviazione e ultima versione si allineavano solo premendo due pulsanti. Ora: all'apertura della finestra lo script controlla tutte le coppie di account e allinea da solo le sessioni presenti in più account (archiviata in uno = archiviata in tutti; scheda più vecchia aggiornata con quella più recente). Se l'app Claude è aperta chiede **una** conferma (va chiusa e riaperta); se è chiusa non chiede nulla e non la riapre. I due pulsanti manuali sono sostituiti da **Sincronizza ora** (stessa logica, con **Solo anteprima** funziona come anteprima).
- **Contatore:** a ogni avvio aggiorna `sposta-statistiche.json` (accanto allo script, ignorato da git) e mostra nella riga di stato e nel registro dei messaggi quante schede sono state archiviate e aggiornate in questo avvio e in totale, con il numero di avvii. Esempio: «in questo avvio 6 archiviate e 12 aggiornate | totale 6 archiviate e 12 aggiornate in 1 avvii».
- **Si disattiva** con `-NoSincAvvio` oppure con `"sincAvvio": false` in `sposta-config.json` (il salvataggio dei nomi con **Rinomina account...** lo conserva).
- **Corretto:** i backup e i registri di due operazioni nello stesso secondo si sovrascrivevano (un Ripristina avrebbe rimesso la scheda a metà); ora il nome ha i millisecondi (`yyyyMMdd_HHmmss_fff`).
- **Con più di due account** sincronizza tutte le coppie (A–B, A–C, B–C), così la versione più recente arriva a tutti.
- **Verificato (2026-11-26):** parser PowerShell 0 errori; anteprima in sola lettura su due account: 12 schede da aggiornare e 6 da archiviare (le stesse delle prove precedenti); contatori provati in un file temporaneo: sommano, si salvano e si rileggono al secondo avvio (3 archiviate, 3 aggiornate, 2 avvii); coppie con tre account finti: a-b, a-c, b-c. **Non provato:** la sincronizzazione automatica reale all'avvio sulle schede vere, la conferma con l'app aperta, il Ripristina di Aggiorna/Archivia.
- **Rollback:** tornare alla versione precedente dello script (`Sposta-SessioniClaude_v1.9_2026-11-26_0926.ps1`, in locale) o avviare con `-NoSincAvvio`; un'operazione già fatta si annulla con **Ripristina...** e il suo registro.

## v1.9 — 2026-11-26 09:26
- **Sincronizzazione sulla scheda più recente.** Prima: una sessione presente in due account ha due schede; usandola con un solo account si aggiorna solo la sua (data, titolo, turni completati, ultima risposta), l'altra resta indietro (sul PC dell'utente: 12 sessioni su 30 con data diversa, fino a 25 giorni di scarto, es. 30/10 → 25/11). Ora: pulsante **Sincronizza alla più recente** (e `-SincRecenti` da riga di comando con `-Da`/`-A`): per ogni sessione presente in entrambi gli account la scheda con ultima attività più vecchia riceve i campi di avanzamento di quella più recente.
- **Campi copiati:** `title`, `titleSource`, `titleTurn`, `previousTitles`, `lastActivityAt`, `completedTurns`, `postTurnSummary`, `postTurnSummaryFor`, `lastAssistantUuid`, `lastAssistantCliSessionId`, `lastTurnEdgeAt`, `latestUserFrameAt`, `lastTurnReport`, `turnWrapUp`, `model`, `effort`, `permissionMode`. **Non copiati** (propri di ogni account): `enabledMcpTools`, `remoteMcpServersConfig` (connettori), `adoptedFromOtherSurface`, `lastFocusedAt`, `bridgeSessionIds` e i campi `remoteControl*`/`steeredByRemoteClient` (controllo remoto), `promptAppendSnapshot`, `toolSurfaceSnapshot` (strumenti), `isArchived` (lo gestisce Sincronizza archiviate).
- **Sicurezza:** chiude l'app solo se c'è qualcosa da fare; copia la scheda in `claude-code-sessions-backup\<data-ora>\` prima di modificarla; registro CSV con `Azione = Aggiorna`; **Ripristina...** rimette la scheda com'era; **Solo anteprima** elenca senza modificare. Il transcript (conversazione) è già comune e non si tocca.
- **Verificato (2026-11-26):** parser PowerShell 0 errori; in sola lettura individua le 12 schede da aggiornare con la direzione giusta; su **copie** di due schede: il campo `lastActivityAt` e il titolo diventano uguali alla sorgente, `completedTurns` 29 → 33, cambiano solo i campi di avanzamento, restano intatti connettori, `adoptedFromOtherSurface`, `lastFocusedAt` e `isArchived`. **Non provato:** il pulsante e l'operazione sulle schede vere; se l'app riprende correttamente la sessione dopo l'aggiornamento della scheda; il Ripristina di un'operazione Aggiorna.
- **Rollback:** tornare alla versione precedente dello script (`Sposta-SessioniClaude_v1.8_2026-11-26_0921.ps1`, in locale); per annullare un aggiornamento già fatto: **Ripristina...** col suo registro.

## v1.8 — 2026-11-26 09:21
- **Sincronizzazione dell'archiviazione.** Prima: lo stato "archiviata" sta nella scheda di ogni account (campo `isArchived`), quindi archiviare una sessione conclusa in un account la lasciava attiva nell'altro (sul PC dell'utente: 30 sessioni presenti in entrambi, 6 con stato diverso). Ora: pulsante **Sincronizza archiviate** (e `-SincArchiviate` da riga di comando con `-Da`/`-A`) archivia nell'altro account le sessioni archiviate in uno solo.
- **Regola:** archiviata in uno = archiviata in entrambi. Il ripristino dall'archivio non si propaga (altrimenti una sessione riaperta in un account verrebbe riarchiviata dall'altro).
- **Sicurezza:** chiude l'app come le altre operazioni (solo se c'è qualcosa da fare); prima di modificare copia la scheda in `claude-code-sessions-backup\<data-ora>\`; modifica solo il campo (`"isArchived":false` → `true`), il resto del file resta identico; scrive il registro CSV con `Azione = Archivia`; **Ripristina...** rimette la scheda com'era. Con **Solo anteprima** elenca le schede senza modificare nulla.
- **Verificato (2026-11-26):** parser PowerShell 0 errori; prova in sola lettura sui due account dell'utente: individua le 6 schede con stato diverso (5 da archiviare nell'account di lavoro, 1 in quello personale); prova di scrittura su una **copia** di scheda: cambia solo `isArchived` (testo identico per il resto). **Non provato:** il pulsante e l'operazione reale sulle schede vere, il Ripristina di un'archiviazione.
- **Rollback:** tornare alla versione precedente dello script (`Sposta-SessioniClaude_v1.7_2026-10-26_2004.ps1`, in locale); per annullare un'archiviazione già fatta: **Ripristina...** col suo registro.

## Documentazione — 2026-10-26 20:20
- README: aggiunta la sezione "Problemi comuni" (italiano e inglese). Confermato dall'utente: Sposta/Copia funziona e l'app Claude si riapre correttamente dopo l'operazione (nello stesso PC).

## v1.7 — 2026-10-26 20:04
- **Console nascosta:** lanciando senza parametri lo script si rilancia in un processo PowerShell nascosto (`-WindowStyle Hidden`, STA, Bypass solo per quel processo) e chiude subito la console visibile (può restare un lampo all'avvio). Gli errori escono in una finestra di messaggio. `-MostraConsole` la lascia visibile per la diagnosi. La riga di comando non cambia.
- Provato dall'utente sulla v1.6: scorrimento sincronizzato e allineamento funzionano anche con righe di altezza diversa.
- **Verificato:** parser 0 errori. **Provato dall'utente (2026-10-26):** funziona e la finestra di PowerShell scompare.
- **Rollback:** `Sposta-SessioniClaude_v1.6_2026-10-26_2001.ps1`.

## v1.6 — 2026-10-26 20:01
- **Stile cartella:** sopra le sessioni di ogni progetto una riga di intestazione (icona cartella + nome della cartella di lavoro, grassetto, colore del progetto più scuro, percorso completo nella colonna Cartella) e una riga di spazio tra un progetto e il successivo. Identiche nei due pannelli, quindi l'allineamento resta; non selezionabili; compaiono solo se il progetto ha sessioni visibili col filtro.
- **Verificato:** parser 0 errori. **Non provato:** l'aspetto a video (colore delle intestazioni, altezza dello spazio, scorrimento con le righe di altezza diversa).
- **Rollback:** `Sposta-SessioniClaude_v1.5_2026-10-26_2000.ps1`.

## v1.5 — 2026-10-26 20:00
- **Corretto il colore per progetto**, che con la v1.4 non compariva (allineamento invece funzionante, provato dall'utente). Ipotesi sulla causa: il Binding XAML `Background="{Binding Colore}"` su oggetti PowerShell non convertiva il testo in pennello. Ora il colore è assegnato in codice a ogni riga (evento `LoadingRow`, funzione `Set-StileRiga`), come l'esclusione delle righe vuote dal clic.
- **Verificato:** parser 0 errori. **Non provato:** il colore a video (causa non confermata). Se ancora assente: controllare se le sessioni "dello stesso progetto" hanno davvero la stessa `cwd` (il colore segue la cartella di lavoro esatta).
- **Rollback:** `Sposta-SessioniClaude_v1.4_2026-10-26_1958.ps1`.

## v1.4 — 2026-10-26 19:58
- **Tasto destro → "Esegui con PowerShell":** lo script si rilancia da solo in modalità STA (necessaria a WPF; PowerShell 7 non lo è di default) con `-ExecutionPolicy Bypass` solo per il proprio processo; un `trap` mostra gli errori e aspetta Invio invece di chiudere la finestra di colpo.
- **Verificato:** parser PowerShell 0 errori. **Non provato:** l'avvio da tasto destro (non lanciabile da una sessione Claude). Se Windows blocca il file scaricato da internet: tasto destro → Proprietà → Sblocca.
- **Rollback:** `Sposta-SessioniClaude_v1.3_2026-10-26_1943.ps1` (nel repo ignorata da git dopo questa versione).

## v1.3 — 2026-10-26 19:43
- **Colori per progetto:** le righe con la stessa cartella di lavoro hanno lo stesso colore (palette di 12, assegnata in ordine alfabetico sull'unione delle due liste) in entrambi i pannelli.
- **Allineamento:** una sessione presente in entrambi gli account sta sulla stessa riga nei due pannelli; dove manca c'è una riga vuota grigia non selezionabile; i pannelli scorrono insieme. Ordine: per progetto (più recente prima), poi per ultima attività; ordinamento dalle intestazioni disattivato.
- **Portabile:** tolti gli UUID dal codice; gli account si rilevano da soli, le etichette stanno in `sposta-config.json` (pulsante **Rinomina account...**; esempio in `sposta-config.example.json`), senza etichetta `account-<uuid8>`. `-Da`/`-A` accettano anche l'inizio dell'UUID (≥ 4 caratteri).
- Aggiunti `README.md` (italiano e inglese), `sposta-config.example.json`, `.gitignore` (esclude config personale e registri).
- Update-Lato/Apply-Filtro della v1.2 e le etichette fisse restano commentati nel file.
- **Verificato:** il file passa il parser PowerShell (0 errori). **Non provato:** finestra, colori, allineamento e scorrimento sincronizzato (non lanciato da una sessione Claude, vedi CLAUDE.md).
- **Rollback:** usare `Sposta-SessioniClaude_v1.2_2026-10-26_1635.ps1` (non toccata); per le etichette serve allora `$Etichette` nel codice.

## v1.2 — 2026-10-26 16:35
- Finestra a **due pannelli** (un account per lato, come FileZilla) con frecce → e ← al centro; ricerca per pannello; colonna "Anche nell'altro"; casella "Solo anteprima" (le frecce scrivono nel registro cosa farebbero, senza modificare nulla).
- Write-Host sostituito da Write-Log (messaggi anche nella finestra). Finestra v1.1 conservata commentata in fondo al file.
- **Non provata su Windows**: controllati solo XAML e bilanciamento delle parentesi.

## v1.1 — 2026-10-26 16:25
- Prima interfaccia grafica (WPF, pannello unico) quando si lancia senza parametri; `-NoGui` forza la riga di comando.
- Operazioni estratte in funzioni (`Invoke-Operazione`, `Invoke-Ripristino`) usate da finestra e riga di comando.
- Provata dall'utente: la finestra si apre e l'Anteprima scrive `[prova] Sposta '<titolo>'` senza modificare nulla (16:17).

## v1.0 — 2026-10-26 16:15
- Prima versione, solo riga di comando (selezione con Out-GridView): `-Da`, `-A`, `-Modalita Sposta|Copia`, `-Sessioni`, `-Riavvia`, `-Prova`, `-Ripristina`.
- Chiude da solo l'app desktop (pulito, poi forzato dopo 15 s) e la riapre; avviso sui processi Claude da terminale; backup delle schede tolte; registro CSV (`;`) in `tools\registri\`.

## Precedente alla v1.0 — 2026-10-26 16:05
- `tools\prova_condivisione_sessione_v0.1_2026-10-26_1605.py`: copia manuale di una scheda ("Script automazione proroga utenti") dall'account personale a quello di lavoro. Riuscita: la sessione compare e riprende, con l'avviso sul thinking di un'altra organizzazione.
