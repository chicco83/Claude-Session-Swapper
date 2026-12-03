# =============================================================================
# Sposta-SessioniClaude_v1.15_2026-12-03_1500.ps1
# Versione: 1.15 - 2026-12-03 15:00 (Europe/Rome)
# v1.15: solo commenti: tolti dagli esempi nomi di sessioni e un identificativo reale (repository pubblico). Nessun cambio di codice.
# v1.14: le sessioni create in un worktree (cwd tipo C:\Windows\Temp\<progetto>\<nome-casuale>, con un nome diverso in ogni
#        account) si raggruppano e si colorano per il progetto ORIGINALE (campo originCwd della scheda), non per la cartella
#        temporanea: prima la stessa sessione compariva come due "progetti" diversi nei due pannelli. Solo visualizzazione;
#        la sincronizzazione usa il nome del file e non cambia.
# (v1.13 2026-11-30 16:00: sessioni riconosciute dal nome file, schede nascoste, Copia aggiorna la scheda presente)
# v1.13: (1) la sessione si riconosce dal NOME DEL FILE della scheda (local_<id>, uguale in tutti gli account perche' Copia e
#        Sposta lo mantengono) e non piu' dal cliSessionId: l'app cambia il cliSessionId quando la conversazione riparte
#        (/clear, ripresa), e la stessa sessione risultava "diversa" nei due account (es. una sessione con un titolo
#        nel personale e con un altro titolo nel lavoro). Il cliSessionId resta in .Cli.
#        (2) l'aggiornamento alla scheda piu' recente copia anche cliSessionId, priorCliSessionIds, priorCliSessionLeftAt,
#        cliSessionIdsLeftSinceAnswer: senza, la scheda aggiornata riaprirebbe la conversazione vecchia.
#        (3) se l'app ha segnato la sessione come cancellata in un account (file deleted_<id> accanto alla scheda) la scheda
#        resta su disco ma l'app non la mostra: nelle liste il titolo e' preceduto da [nascosta], la sincronizzazione
#        automatica la ignora (rispetta la cancellazione), e Copia/Sposta verso quell'account la rende di nuovo visibile
#        spostando il segno in backup. (4) Copia/Sposta su una scheda gia' presente e piu' vecchia la aggiorna (prima: non
#        faceva nulla). Annullabile con Ripristina (azione "Riattiva" nel registro).
# (v1.12 2026-11-30 13:00: identificativo mai vuoto per schede senza cliSessionId)
# v1.12: correzione dell'errore all'avvio "Operazione di indicizzazione non riuscita. Il valore dell'indice della matrice
#        e' null" (riga 877 della v1.11). Causa: una scheda senza il campo cliSessionId (succede a sessioni appena create
#        o riprese, l'app lo toglie e tiene solo lastAssistantCliSessionId / priorCliSessionIds): l'identificativo
#        risultava vuoto e la tabella degli identificativi non accetta chiavi vuote. Ora l'identificativo si ricava in
#        ordine da cliSessionId, lastAssistantCliSessionId, ultimo di priorCliSessionIds, sessionId, nome del file
#        (funzione Get-IdScheda): non e' mai vuoto.
# (v1.11 2026-11-26 10:06: modalita' predefinita Copia)
# v1.11: la modalita' predefinita e' ora COPIA (la sessione compare in entrambi gli account), sia nella finestra (opzione
#        "Copia (in entrambi)" gia' selezionata) sia da riga di comando (-Modalita vale "Copia" se non indicato).
#        "Sposta" resta disponibile: nella finestra scegliendola, da riga di comando con -Modalita Sposta.
# (v1.10 2026-11-26 09:32: sincronizzazione automatica all'avvio e contatore)
# v1.10: sincronizzazione AUTOMATICA all'avvio. All'apertura della finestra lo script controlla tutte le coppie di account e,
#        se ci sono sessioni presenti in piu' account con schede diverse, le allinea da solo: archiviate in uno =
#        archiviate in tutti (v1.8) e scheda piu' vecchia aggiornata con quella piu' recente (v1.9). Se l'app Claude e'
#        aperta chiede UNA conferma (va chiusa e riaperta); se e' chiusa non chiede nulla. I due pulsanti manuali sono
#        sostituiti da un solo "Sincronizza ora" (stessa logica, utile se si lavora mentre la finestra e' aperta).
#        Contatore: a ogni avvio aggiorna sposta-statistiche.json (accanto allo script) e mostra quante schede ha
#        archiviato e quante ha aggiornato in questo avvio e in totale. Si disattiva con -NoSincAvvio o con
#        "sincAvvio": false in sposta-config.json. Backup e registro per ogni modifica come prima (Ripristina...).
#        Corretto anche: nome di backup e di registro con i millisecondi (due operazioni nello stesso secondo non si
#        sovrascrivono piu').
# (v1.9 2026-11-26 09:26: sincronizzazione sulla scheda piu' recente, con pulsante)
# v1.9: sincronizzazione sulla scheda piu' recente. Una sessione presente in due account ha due schede; usandola con un
#       account solo la sua scheda si aggiorna (data, titolo, turni completati...), quella dell'altro account resta
#       indietro. Nuovo pulsante "Sincronizza alla piu' recente" (e -SincRecenti da riga di comando): per ogni sessione
#       presente in entrambi, la scheda con ultima attivita' piu' vecchia riceve i campi di avanzamento della piu'
#       recente. NON si copiano i campi legati all'account (connettori, controllo remoto, adozione, ultimo focus,
#       istantanee degli strumenti). Il transcript e' gia' comune e non si tocca. Backup della scheda modificata e
#       registro (Azione = Aggiorna): "Ripristina..." la rimette com'era.
# (v1.8 2026-11-26 09:21: sincronizzazione dell'archiviazione)
# v1.8: sincronizzazione dell'archiviazione. Lo stato "archiviata" sta nella scheda di ogni account (campo isArchived), quindi
#       archiviando una sessione in un account l'altra scheda restava attiva. Nuovo pulsante "Sincronizza archiviate" (e
#       -SincArchiviate da riga di comando): se una sessione presente in entrambi gli account e' archiviata in uno, viene
#       archiviata anche nell'altro. Regola: archiviata ovunque = archiviata in entrambi; il ripristino dall'archivio
#       non si propaga (altrimenti una sessione riaperta in un account verrebbe riarchiviata dall'altro).
#       La scheda modificata e' copiata prima in claude-code-sessions-backup e l'azione e' scritta nel registro CSV
#       (Azione = Archivia): "Ripristina..." rimette la scheda com'era.
# (v1.7 2026-10-26 20:04: console PowerShell nascosta dietro alla finestra)
# v1.7: la finestra di PowerShell resta nascosta dietro alla finestra grafica: lanciando senza parametri lo script si
#       rilancia da solo in un processo PowerShell nascosto (-WindowStyle Hidden) e chiude subito quello visibile.
#       Gli errori, non potendo piu' stare nella console, escono in una finestra di messaggio. Per vedere la console
#       (diagnosi): parametro -MostraConsole. La riga di comando (-Da, -A, ...) non cambia.
# (v1.6 2026-10-26 20:01: intestazioni stile cartella e spazio tra i progetti)
# v1.6: stile "cartella": sopra le sessioni di ogni progetto c'e' una riga di intestazione (icona cartella + nome della
#       cartella di lavoro, in grassetto, colore del progetto piu' scuro) e tra un progetto e il successivo una riga di
#       spazio. Intestazioni e spazi sono uguali nei due pannelli (l'allineamento resta) e non sono selezionabili.
# (v1.5 2026-10-26 20:00: colore delle righe assegnato in codice)
# v1.5: corretto il colore delle righe per progetto (con la v1.4 non compariva): il colore non passa piu' da un
#       Binding XAML (con gli oggetti PowerShell la conversione testo -> pennello falliva in silenzio) ma e' assegnato in
#       codice a ogni riga quando la griglia la crea (evento LoadingRow). Stessa cosa per le righe vuote non cliccabili.
# (v1.4 2026-10-26 19:58: avvio da tasto destro Esegui con PowerShell)
# v1.4: funziona con tasto destro -> "Esegui con PowerShell": si rilancia da solo in modalita' STA (serve a WPF) e con
#       criteri di esecuzione Bypass solo per il proprio processo; gli errori non fanno piu' chiudere la finestra di
#       PowerShell di colpo (messaggio + attesa di Invio). Funziona anche con PowerShell 7 su Windows.
# (v1.3 2026-10-26 19:43: colori per progetto, righe allineate, account portabili)
# v1.3: (a) righe colorate per progetto (stessa cartella = stesso colore in entrambi i pannelli); le sessioni presenti
#       in tutti e due gli account stanno sulla stessa riga nei due pannelli (riga vuota grigia dove manca), i pannelli
#       scorrono insieme; ordine: per progetto, poi per ultima attivita'; clic sulle intestazioni disattivato.
#       (b) PORTABILE: nessun UUID nel codice. Gli account si rilevano da soli; le etichette (es. personale/lavoro)
#       stanno in sposta-config.json accanto allo script, scrivibile dal pulsante "Rinomina account...".
#       Update-Lato/Apply-Filtro della v1.2 commentati in fondo.
# (v1.2 2026-10-26 16:35: due pannelli affiancati)
# v1.2: finestra a due pannelli affiancati (un account per lato, come FileZilla) con le frecce al centro;
#       colonna "Anche nell'altro"; anteprima con la casella "Solo anteprima". Finestra v1.1 commentata in fondo.
# (v1.1 2026-10-26 16:25: finestra a pannello unico)
# v1.1: interfaccia grafica (WPF) quando si lancia senza parametri; la riga di comando resta invariata (-NoGui per
#       forzarla). Il corpo principale della v1.0 e' in fondo al file, commentato.
# (v1.0 2026-10-26 16:15: prima versione, solo riga di comando + Out-GridView)
#
# Sposta (o copia) le sessioni Claude Code dell'app desktop da un account all'altro.
#
# Come funziona (osservato sui file, formato non documentato da Anthropic):
#   - il transcript di una sessione (~\.claude\projects\<cartella>\<id>.jsonl) e' del PC, comune a tutti gli
#     account: questo tool NON lo tocca mai;
#   - l'app desktop tiene per ogni account un elenco di "schede" in
#     %LOCALAPPDATA%\Claude-Data\claude_*\claude-code-sessions\<accountUuid>\<orgUuid>\local_<id>.json:
#     e' la scheda che decide in quale account la sessione compare nell'app;
#   - SPOSTA = copia la scheda nell'account di destinazione e toglie quella di origine (messa in backup, mai cancellata);
#     COPIA  = la sessione compare in entrambi gli account (prova del 2026-10-26: funziona).
#   - Nella scheda copiata: adoptedFromOtherSurface = true; tolti enabledMcpTools e remoteMcpServersConfig
#     (connettori legati all'account di origine).
#   - Riprendendo la sessione con l'altro account l'app avvisa "Claude can't use thinking from another
#     organization": e' normale, la prima risposta rilegge la sessione e consuma piu' token.
#
# Sicurezza:
#   - l'app desktop deve essere chiusa (altrimenti puo' riscrivere le schede): il tool la chiude da solo
#     (prima in modo pulito, poi forzato dopo 15 s) e, con -Riavvia, la riapre alla fine;
#   - avvisa se ci sono sessioni Claude Code aperte da terminale (stesso transcript scritto da due parti);
#   - ogni operazione e' scritta in un registro CSV (delimitatore ';'); -Ripristina <registro> la annulla.
#
# Uso (PowerShell, utente corrente, senza admin):
#   .\Sposta-SessioniClaude_v1.15_2026-12-03_1500.ps1                       # FINESTRA: due pannelli (account per lato), frecce per spostare/copiare
#   (oppure tasto destro sul file -> Esegui con PowerShell)
#   .\Sposta-SessioniClaude_v1.15_2026-12-03_1500.ps1 -Da personale -A lavoro
#   .\Sposta-SessioniClaude_v1.15_2026-12-03_1500.ps1 -Da lavoro -A personale -Modalita Copia -Riavvia
#   .\Sposta-SessioniClaude_v1.15_2026-12-03_1500.ps1 -Da personale -A lavoro -Sessioni 00000000-0000-0000-0000-000000000000
#   .\Sposta-SessioniClaude_v1.15_2026-12-03_1500.ps1 -Ripristina "<cartella tool>\registri\sposta_20261026_1620.csv"
#   -Prova  : mostra cosa farebbe senza modificare nulla
# =============================================================================
[CmdletBinding()]
param(
    [string]$Da = "",                                  # account di origine: etichetta (personale/lavoro) o UUID
    [string]$A = "",                                   # account di destinazione: etichetta o UUID
    # 2026-11-26 v1.10: [ValidateSet("Sposta", "Copia")][string]$Modalita = "Sposta",
    [ValidateSet("Sposta", "Copia")][string]$Modalita = "Copia",    # v1.11: predefinita Copia
    [string[]]$Sessioni = @(),                         # v1.13: nome scheda (local_<id>), <id> o cliSessionId (vuoto = scelta in finestra)
    [switch]$Riavvia,                                  # riapre l'app desktop alla fine
    [switch]$Prova,                                    # nessuna modifica, solo elenco delle azioni
    [string]$Ripristina = "",                          # registro CSV di un'esecuzione da annullare
    [switch]$NoGui,                                    # v1.1: riga di comando anche senza altri parametri
    [switch]$MostraConsole,                            # v1.7: non nascondere la finestra di PowerShell (diagnosi)
    [switch]$SincArchiviate,                           # v1.8: da riga di comando, allinea l'archiviazione tra -Da e -A
    [switch]$SincRecenti,                              # v1.9: da riga di comando, allinea le schede sulla piu' recente
    [switch]$NoSincAvvio                               # v1.10: non sincronizzare all'avvio della finestra
)

$ErrorActionPreference = 'Stop'

# --- v1.4/v1.7: avvio da tasto destro "Esegui con PowerShell" ------------------------------------------------
# 1) Errori: tutto lo script e' al livello principale, un errore bloccante arriva qui. Con la console visibile lo scrive
#    e aspetta Invio; con la console nascosta (v1.7) lo mostra in una finestra di messaggio.
trap {
    $msg = "$($_.Exception.Message)`n`n$($_.ScriptStackTrace)"
    if ($env:SPOSTA_NASCOSTA) {
        try { Add-Type -AssemblyName PresentationFramework; [void][Windows.MessageBox]::Show($msg, "Sposta sessioni Claude - errore") } catch {}
    } else {
        Write-Host ""
        Write-Host "ERRORE: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray
        Read-Host "Premere Invio per chiudere"
    }
    exit 1
}
# 2) Finestra grafica (nessun parametro operativo): lo script si rilancia in un processo PowerShell NASCOSTO, in modalita'
#    STA (richiesta da WPF) e con criteri Bypass limitati a quel processo (nessuna modifica permanente al PC), poi chiude
#    subito la console visibile. Con -MostraConsole il processo resta visibile.
#    2026-10-26 v1.4: rilancio solo se il thread non era STA, console sempre visibile.
if (-not ($Da -or $A -or $Sessioni.Count -or $Ripristina -or $NoGui -or $SincArchiviate -or $SincRecenti) -and -not $env:SPOSTA_FIGLIO) {
    $exe = (Get-Process -Id $PID).Path
    $argomenti = @('-STA', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"")
    if ($NoSincAvvio) { $argomenti += '-NoSincAvvio' }
    $env:SPOSTA_FIGLIO = '1'                            # ereditata dal figlio: evita il rilancio infinito
    if ($MostraConsole) {
        & $exe @argomenti -MostraConsole
        exit $LASTEXITCODE
    }
    $env:SPOSTA_NASCOSTA = '1'                          # il figlio sa di non avere console: errori in finestra di messaggio
    Start-Process -FilePath $exe -ArgumentList $argomenti -WindowStyle Hidden
    exit 0
}
# 2026-10-26 v1.0: $Version = "1.0"
# 2026-10-26 v1.1: $Version = "1.1"
# 2026-10-26 v1.2: $Version = "1.2"
# 2026-10-26 v1.3: $Version = "1.3"
# 2026-10-26 v1.4: $Version = "1.4"
# 2026-10-26 v1.5: $Version = "1.5"
# 2026-10-26 v1.6: $Version = "1.6"
# 2026-10-26 v1.7: $Version = "1.7"
# 2026-11-26 v1.8: $Version = "1.8"
# 2026-11-26 v1.9: $Version = "1.9"
# 2026-11-26 v1.10: $Version = "1.10"
# 2026-11-26 v1.11: $Version = "1.11"
# 2026-11-30 v1.12: $Version = "1.12"
# 2026-11-30 v1.13: $Version = "1.13"
# 2026-12-03 v1.14: $Version = "1.14"
$Version = "1.15"

# --- Configurazione (v1.3): UUID account -> etichetta, letta da sposta-config.json accanto allo script ---
# 2026-10-26 v1.2: etichette scritte nel codice ($Etichette = @{ '<uuid>' = 'personale'; '<uuid>' = 'lavoro' }); sostituite
#                  dal file di configurazione per poter passare lo script ad altre persone.
# Formato: { "etichette": { "<uuid account>": "personale", "<uuid account>": "lavoro" } }
# Senza file (o per un account non elencato) l'etichetta e' "account-<primi 8 caratteri dell'UUID>".
$ConfigFile = Join-Path $PSScriptRoot 'sposta-config.json'
$Etichette = @{}
if (Test-Path $ConfigFile) {
    try {
        $cfg = Get-Content $ConfigFile -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($p in $cfg.etichette.PSObject.Properties) { $Etichette[$p.Name.ToLower()] = [string]$p.Value }
    } catch { Write-Warning "sposta-config.json non leggibile, etichette ignorate: $($_.Exception.Message)" }
}
# v1.10: sincronizzazione all'avvio attiva di default; si spegne con "sincAvvio": false nel file di configurazione
$SincAvvio = $true
if ($cfg -and $cfg.PSObject.Properties['sincAvvio']) { $SincAvvio = [bool]$cfg.sincAvvio }
function Save-Etichette {
    $o = [ordered]@{ etichette = [ordered]@{} }
    if (-not $script:SincAvvio) { $o.sincAvvio = $false }                    # v1.10: non perdere l'impostazione
    foreach ($k in ($Etichette.Keys | Sort-Object)) { $o.etichette[$k] = $Etichette[$k] }
    ($o | ConvertTo-Json -Depth 4) | Set-Content $ConfigFile -Encoding UTF8
}
$Registri = Join-Path $PSScriptRoot 'registri'

# --- Cartella delle schede dell'app (MSIX: %LOCALAPPDATA%\Claude-Data\claude_*; installazione classica: %APPDATA%\Claude) ---
function Get-RadiceSchede {
    $c = @(Get-ChildItem "$env:LOCALAPPDATA\Claude-Data" -Directory -Filter 'claude_*' -ErrorAction SilentlyContinue |
           ForEach-Object { Join-Path $_.FullName 'claude-code-sessions' } | Where-Object { Test-Path $_ })
    $c += @("$env:APPDATA\Claude\claude-code-sessions" | Where-Object { Test-Path $_ })
    if ($c.Count -eq 0) { throw "Cartella claude-code-sessions dell'app desktop non trovata." }
    return $c[0]
}

function Get-NomeAccount([string]$uuid) {
    if ($Etichette.ContainsKey($uuid.ToLower())) { return $Etichette[$uuid.ToLower()] }
    return "account-$($uuid.Substring(0,8))"
}

# Etichetta o UUID -> cartella dell'account
function Resolve-Account([string]$radice, [string]$nome) {
    $acc = @(Get-ChildItem $radice -Directory | Where-Object { $_.Name -match '^[0-9a-f-]{36}$' })
    $n = $nome.ToLower()
    $hit = @($acc | Where-Object { $_.Name -eq $n -or (Get-NomeAccount $_.Name) -eq $nome -or ($n.Length -ge 4 -and $_.Name.StartsWith($n)) })
    if ($hit.Count -ne 1) { throw "Account '$nome' non trovato (presenti: $(($acc | ForEach-Object { "$(Get-NomeAccount $_.Name)=$($_.Name)" }) -join ' | '))" }
    return $hit[0]
}

# Organizzazione di destinazione: la cartella <orgUuid> dell'account che contiene gia' schede (la piu' piena)
function Get-OrgDestinazione($accDir) {
    $org = @(Get-ChildItem $accDir.FullName -Directory | Where-Object { $_.Name -match '^[0-9a-f-]{36}$' } |
             Sort-Object { @(Get-ChildItem $_.FullName -Filter 'local_*.json' -File).Count } -Descending)
    if ($org.Count -eq 0) { throw "L'account $($accDir.Name) non ha ancora una cartella organizzazione: aprire una volta l'app con quell'account." }
    return $org[0]
}

# v1.12: identificativo della sessione (transcript) anche quando la scheda non ha cliSessionId
function Get-IdScheda($j, $f) {
    if ($j.cliSessionId) { return [string]$j.cliSessionId }
    if ($j.lastAssistantCliSessionId) { return [string]$j.lastAssistantCliSessionId }
    $prior = @($j.priorCliSessionIds | Where-Object { $_ })
    if ($prior.Count) { return [string]$prior[-1] }
    if ($j.sessionId) { return [string]$j.sessionId }
    return [IO.Path]::GetFileNameWithoutExtension($f.Name)
}

function Get-Schede($accDir) {
    foreach ($f in @(Get-ChildItem $accDir.FullName -Recurse -Filter 'local_*.json' -File)) {
        try { $j = Get-Content $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json } catch { continue }
        $nasc = Test-Path (Join-Path $f.DirectoryName ('deleted_' + ($f.BaseName -replace '^local_', '')))   # v1.13
        $ult = $null
        if ($j.lastActivityAt) { $ult = [DateTimeOffset]::FromUnixTimeMilliseconds([int64]$j.lastActivityAt).LocalDateTime }
        [pscustomobject]@{
            # 2026-11-30 v1.12: Titolo        = $j.title
            Titolo        = $(if ($nasc) { "[nascosta] $($j.title)" } else { $j.title })
            UltimaAttivita = $ult
            # 2026-12-03 v1.13: Cartella      = $j.cwd
            Cartella      = $(if ($j.originCwd) { $j.originCwd } else { $j.cwd })   # v1.14: progetto originale (worktree -> cartella vera)
            Archiviata    = [bool]$j.isArchived
            # 2026-11-30 v1.11: Id            = $j.cliSessionId   (vuoto se la scheda non ha cliSessionId -> errore all'avvio)
            # 2026-11-30 v1.12: Id            = (Get-IdScheda $j $f)   (cambia quando l'app riparte con una conversazione nuova)
            Id            = $f.BaseName                     # v1.13: local_<id>, uguale in tutti gli account
            Cli           = (Get-IdScheda $j $f)            # v1.13: conversazione (transcript) attuale
            Nascosta      = $nasc                           # v1.13: l'app la considera cancellata in questo account
            File          = $f.FullName
        }
    }
}

# --- Chiusura / riapertura dell'app desktop -----------------------------------------------------------------
# Processo dell'app: "Claude" con eseguibile nel pacchetto MSIX (WindowsApps) o in AnthropicClaude (installazione classica).
function Get-ProcessiApp {
    @(Get-Process -Name 'Claude' -ErrorAction SilentlyContinue | Where-Object {
        $p = $null; try { $p = $_.Path } catch {}
        (-not $p) -or $p -match '\\WindowsApps\\|\\AnthropicClaude\\|\\Programs\\Claude\\'
    })
}
# Sessioni da terminale: claude.exe fuori dalla cartella dell'app, o node con claude-code nella riga di comando
function Get-ProcessiCli {
    @(Get-CimInstance Win32_Process -Filter "Name='claude.exe' OR Name='node.exe'" -ErrorAction SilentlyContinue | Where-Object {
        ($_.Name -eq 'claude.exe' -and $_.ExecutablePath -notmatch '\\WindowsApps\\|\\AnthropicClaude\\|Claude-Data|\\Programs\\Claude\\') -or
        ($_.Name -eq 'node.exe' -and $_.CommandLine -match 'claude-code')
    })
}
# v1.1: Write-Host -> Write-Log (messaggi anche nella finestra)
function Close-App {
    $pr = Get-ProcessiApp
    if ($pr.Count -eq 0) { Write-Log "App desktop gia' chiusa."; return $false }
    Write-Log "Chiudo l'app desktop ($($pr.Count) processi)..."
    foreach ($p in $pr) { if ($p.MainWindowHandle -ne 0) { [void]$p.CloseMainWindow() } }
    $t = 0
    while ((Get-ProcessiApp).Count -gt 0 -and $t -lt 15) { Start-Sleep -Seconds 1; $t++ }
    $rest = Get-ProcessiApp
    if ($rest.Count -gt 0) { Write-Log "Chiusura forzata di $($rest.Count) processi."; $rest | Stop-Process -Force; Start-Sleep -Seconds 2 }
    if ((Get-ProcessiApp).Count -gt 0) { throw "Impossibile chiudere l'app desktop." }
    return $true
}
function Start-App {
    $app = Get-StartApps | Where-Object { $_.Name -eq 'Claude' } | Select-Object -First 1
    if ($app) { Start-Process "shell:AppsFolder\$($app.AppID)"; Write-Log "App desktop riaperta." }
    else { Write-Log "App desktop non trovata nel menu Start: riaprirla a mano." }
}

# --- v1.13: scheda gia' presente nell'account di destinazione ---------------------------------------------------
# Stesso nome file = stessa sessione dell'app. Se nella destinazione e' piu' vecchia la si aggiorna (campi di avanzamento,
# vedi $CampiAvanzamento); se l'app l'ha segnata come cancellata (deleted_<id>) il segno va in backup e torna visibile.
# Restituisce Fatto/Testo/Scheda/Backup; la scheda com'era resta nel backup (Ripristina: azione "Riattiva").
function Update-SchedaEsistente($s, $accA, [string]$stamp) {
    $nome = [IO.Path]::GetFileName($s.File)
    $es = @(Get-ChildItem $accA.FullName -Recurse -Filter $nome -File)[0]
    $uuid = $es.BaseName -replace '^local_', ''
    $tomba = Join-Path $es.DirectoryName "deleted_$uuid"
    $nascosta = Test-Path $tomba
    $jd = Get-Content $es.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
    $js = Get-Content $s.File -Raw -Encoding UTF8 | ConvertFrom-Json
    $td = [int64]0; if ($jd.lastActivityAt) { $td = [int64]$jd.lastActivityAt }
    $ts = [int64]0; if ($js.lastActivityAt) { $ts = [int64]$js.lastActivityAt }
    $piuNuova = $ts -gt $td
    if (-not $nascosta -and -not $piuNuova) {
        return [pscustomobject]@{ Fatto = $false; Testo = "scheda gia' presente nella destinazione e non piu' vecchia: non riscritta"; Scheda = $es.FullName; Backup = '' }
    }
    $bk = Join-Path $backup ("$stamp" + $es.FullName.Substring($radice.Length).TrimStart('\'))
    New-Item -ItemType Directory -Force (Split-Path $bk -Parent) | Out-Null
    Copy-Item $es.FullName $bk                                                   # la scheda com'era
    if ($piuNuova) { Update-SchedaDa $s.File $es.FullName }
    if ($nascosta) { Move-Item $tomba (Join-Path (Split-Path $bk -Parent) "deleted_$uuid") }   # il segno va in backup, mai cancellato
    $t = @()
    if ($piuNuova) { $t += "aggiornata alla versione piu' recente" }
    if ($nascosta) { $t += "resa di nuovo visibile (l'app la segnava come cancellata)" }
    return [pscustomobject]@{ Fatto = $true; Testo = "scheda gia' presente: " + ($t -join ' e '); Scheda = $es.FullName; Backup = $bk }
}

# --- Scrittura della scheda nell'account di destinazione ----------------------------------------------------
function Write-Scheda([string]$sorgente, [string]$dest) {
    $j = Get-Content $sorgente -Raw -Encoding UTF8 | ConvertFrom-Json
    $j | Add-Member -NotePropertyName 'adoptedFromOtherSurface' -NotePropertyValue $true -Force
    foreach ($k in 'enabledMcpTools', 'remoteMcpServersConfig') { if ($j.PSObject.Properties[$k]) { $j.PSObject.Properties.Remove($k) } }
    $txt = $j | ConvertTo-Json -Depth 100 -Compress
    [void]($txt | ConvertFrom-Json)                                              # controllo: JSON valido
    [IO.File]::WriteAllText($dest, $txt, (New-Object Text.UTF8Encoding $false))  # UTF-8 senza BOM, come l'app
}

# =============================================================================================================
# Operazioni comuni a interfaccia grafica e riga di comando (v1.1: estratte dal corpo principale della v1.0)
# =============================================================================================================
$script:LogBox = $null
# Messaggi: nella casella della finestra se c'e', altrimenti in console
function Write-Log([string]$m) {
    if ($script:LogBox) {
        $script:LogBox.AppendText("$(Get-Date -Format 'HH:mm:ss')  $m`r`n"); $script:LogBox.ScrollToEnd()
        # aggiorna subito la finestra (le operazioni lunghe, es. chiusura dell'app, altrimenti la bloccano senza messaggi)
        [void]$script:LogBox.Dispatcher.Invoke([Action]{}, [Windows.Threading.DispatcherPriority]::Background)
    } else { Write-Host $m }
}

# Annulla un'esecuzione dal suo registro CSV
function Invoke-Ripristino([string]$registro, [bool]$prova, [bool]$riavvia) {
    $righe = @(Import-Csv $registro -Delimiter ';')
    $chiusa = $false
    if (-not $prova) { $chiusa = Close-App }
    foreach ($r in $righe) {
        if ($prova) { Write-Log "[prova] annullerei: $($r.Azione) $($r.Titolo)"; continue }
        if ($r.Destinazione -and (Test-Path $r.Destinazione)) { Remove-Item $r.Destinazione -Force }   # scheda creata dal tool
        if (($r.Azione -eq 'Archivia' -or $r.Azione -eq 'Aggiorna') -and $r.Backup -and (Test-Path $r.Backup)) {
            Copy-Item $r.Backup $r.Origine -Force                                                      # v1.8: scheda com'era prima dell'archiviazione
        }
        if ($r.Azione -eq 'Riattiva' -and $r.Backup -and (Test-Path $r.Backup)) {                  # v1.13
            Copy-Item $r.Backup $r.Origine -Force                                                      # scheda com'era
            $tb = Join-Path (Split-Path $r.Backup -Parent) ('deleted_' + ([IO.Path]::GetFileNameWithoutExtension($r.Origine) -replace '^local_', ''))
            if (Test-Path $tb) { Copy-Item $tb (Split-Path $r.Origine -Parent) -Force }                # segno di cancellazione dell'app
        }
        if ($r.Azione -eq 'Sposta' -and $r.Backup -and (Test-Path $r.Backup) -and -not (Test-Path $r.Origine)) {
            Move-Item $r.Backup $r.Origine                                                             # rimette la scheda originale
        }
        Write-Log "Annullato: $($r.Titolo)"
    }
    if (($riavvia -or $chiusa) -and -not $prova) { Start-App }
}

# Sposta/copia le schede scelte (l'app deve gia' essere chiusa); restituisce il percorso del registro
function Invoke-Operazione($accDa, $accA, $scelte, [string]$modalita, [bool]$prova) {
    $orgA = Get-OrgDestinazione $accA
    Write-Log "$modalita da $(Get-NomeAccount $accDa.Name) a $(Get-NomeAccount $accA.Name) (organizzazione $($orgA.Name)), $(@($scelte).Count) sessioni"
    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $log = @()
    foreach ($s in $scelte) {
        $nome = [IO.Path]::GetFileName($s.File)
        $dest = Join-Path $orgA.FullName $nome
        $esiste = @(Get-ChildItem $accA.FullName -Recurse -Filter $nome).Count -gt 0
        $bk = Join-Path $backup ("$stamp\" + $s.File.Substring($radice.Length).TrimStart('\'))
        if ($prova) { Write-Log "[prova] $modalita '$($s.Titolo)'$(if ($esiste) { ' (gia'' presente nella destinazione)' })"; continue }
        $creata = ""; $agg = $null
        if (-not $esiste) { Write-Scheda $s.File $dest; $creata = $dest }
        else { $agg = Update-SchedaEsistente $s $accA $stamp }                    # v1.13 (prima: nessuna azione)
        $bkFatto = ""
        if ($modalita -eq 'Sposta') {
            New-Item -ItemType Directory -Force (Split-Path $bk -Parent) | Out-Null
            Move-Item $s.File $bk                                                      # mai cancellata: va in backup
            $bkFatto = $bk
        }
        $log += [pscustomobject]@{ Data = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Azione = $modalita; Titolo = $s.Titolo; Id = $s.Id
                                   Da = (Get-NomeAccount $accDa.Name); A = (Get-NomeAccount $accA.Name)
                                   Origine = $s.File; Destinazione = $creata; Backup = $bkFatto }
        if ($agg -and $agg.Fatto) {                                               # v1.13: annullabile con Ripristina
            $log += [pscustomobject]@{ Data = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Azione = 'Riattiva'; Titolo = $s.Titolo; Id = $s.Id
                                       Da = (Get-NomeAccount $accDa.Name); A = (Get-NomeAccount $accA.Name)
                                       Origine = $agg.Scheda; Destinazione = ''; Backup = $agg.Backup }
        }
        # 2026-11-30 v1.12: Write-Log "$modalita fatto: $($s.Titolo)$(if ($esiste) { ' (scheda gia'' presente nella destinazione, non riscritta)' })"
        Write-Log "$modalita fatto: $($s.Titolo)$(if ($agg) { " ($($agg.Testo))" })"
    }
    if ($log.Count) {
        New-Item -ItemType Directory -Force $Registri | Out-Null
        $f = Join-Path $Registri "sposta_$stamp.csv"
        $log | Export-Csv $f -Delimiter ';' -NoTypeInformation -Encoding UTF8
        Write-Log "Registro: $f"
        return $f
    }
    return $null
}

# --- v1.8: sincronizzazione dell'archiviazione ---------------------------------------------------------------
# Elenco delle schede da archiviare: sessioni presenti in entrambi gli account, archiviate in uno solo (nell'altro: schede attive)
function Get-DaArchiviare($accA, $accB) {
    $ma = @{}; foreach ($x in @(Get-Schede $accA | Where-Object { -not $_.Nascosta })) { if (-not $ma.ContainsKey($x.Id)) { $ma[$x.Id] = @() }; $ma[$x.Id] += $x }
    $mb = @{}; foreach ($x in @(Get-Schede $accB | Where-Object { -not $_.Nascosta })) { if (-not $mb.ContainsKey($x.Id)) { $mb[$x.Id] = @() }; $mb[$x.Id] += $x }
    $out = @()
    foreach ($id in $ma.Keys) {
        if (-not $mb.ContainsKey($id)) { continue }
        $archA = @($ma[$id] | Where-Object { $_.Archiviata }).Count -gt 0
        $archB = @($mb[$id] | Where-Object { $_.Archiviata }).Count -gt 0
        if ($archA -and -not $archB) { foreach ($x in $mb[$id]) { $out += [pscustomobject]@{ Scheda = $x; Da = $accA; A = $accB } } }
        elseif ($archB -and -not $archA) { foreach ($x in $ma[$id]) { $out += [pscustomobject]@{ Scheda = $x; Da = $accB; A = $accA } } }
    }
    return $out
}
# Imposta isArchived = true nella scheda (cambio di testo mirato: il resto del file resta identico)
function Set-SchedaArchiviata([string]$file) {
    $t = [IO.File]::ReadAllText($file, [Text.Encoding]::UTF8)
    $n = [regex]::Replace($t, '("isArchived"\s*:\s*)false', '${1}true')
    if ($n -eq $t) {                                                           # campo assente: via oggetto
        $j = $t | ConvertFrom-Json
        $j | Add-Member -NotePropertyName 'isArchived' -NotePropertyValue $true -Force
        $n = $j | ConvertTo-Json -Depth 100 -Compress
    }
    [void]($n | ConvertFrom-Json)                                              # controllo: JSON valido
    [IO.File]::WriteAllText($file, $n, (New-Object Text.UTF8Encoding $false))  # UTF-8 senza BOM, come l'app
}
# L'app deve gia' essere chiusa (salvo $prova); restituisce il percorso del registro
function Invoke-SincArchiviate($accA, $accB, [bool]$prova) {
    $lista = @(Get-DaArchiviare $accA $accB)
    Write-Log "Sincronizza archiviate tra $(Get-NomeAccount $accA.Name) e $(Get-NomeAccount $accB.Name): $($lista.Count) schede da archiviare"
    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss_fff'                            # v1.10: millisecondi (2026-11-26 v1.8: 'yyyyMMdd_HHmmss')
    $log = @()
    foreach ($e in $lista) {
        $s = $e.Scheda
        if ($prova) { Write-Log "[prova] archivierei in $(Get-NomeAccount $e.A.Name): '$($s.Titolo)' (archiviata in $(Get-NomeAccount $e.Da.Name))"; continue }
        $bk = Join-Path $backup ("$stamp\" + $s.File.Substring($radice.Length).TrimStart('\'))
        New-Item -ItemType Directory -Force (Split-Path $bk -Parent) | Out-Null
        Copy-Item $s.File $bk                                                  # backup della scheda com'era
        Set-SchedaArchiviata $s.File
        $log += [pscustomobject]@{ Data = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Azione = 'Archivia'; Titolo = $s.Titolo; Id = $s.Id
                                   Da = (Get-NomeAccount $e.Da.Name); A = (Get-NomeAccount $e.A.Name)
                                   Origine = $s.File; Destinazione = ''; Backup = $bk }
        Write-Log "Archiviata in $(Get-NomeAccount $e.A.Name): $($s.Titolo)"
        Add-Stat 'Archiviate' 1
    }
    if ($log.Count) {
        New-Item -ItemType Directory -Force $Registri | Out-Null
        $f = Join-Path $Registri "sposta_$stamp.csv"
        $log | Export-Csv $f -Delimiter ';' -NoTypeInformation -Encoding UTF8
        Write-Log "Registro: $f"
        return $f
    }
    return $null
}

# --- v1.9: sincronizzazione sulla scheda piu' recente ---------------------------------------------------------
# Campi di avanzamento della sessione che si copiano dalla scheda piu' recente. Restano fuori (propri di ogni account):
# enabledMcpTools, remoteMcpServersConfig (connettori), adoptedFromOtherSurface, lastFocusedAt, bridgeSessionIds e i campi
# remoteControl*/steeredByRemoteClient (controllo remoto), promptAppendSnapshot e toolSurfaceSnapshot (strumenti), isArchived
# (lo gestisce Sincronizza archiviate).
$CampiAvanzamento = @('title', 'titleSource', 'titleTurn', 'previousTitles', 'lastActivityAt', 'completedTurns',
                      'postTurnSummary', 'postTurnSummaryFor', 'lastAssistantUuid', 'lastAssistantCliSessionId',
                      'lastTurnEdgeAt', 'latestUserFrameAt', 'lastTurnReport', 'turnWrapUp', 'model', 'effort', 'permissionMode',
                      # v1.13: conversazione attuale (senza, la scheda aggiornata riaprirebbe il transcript vecchio)
                      'cliSessionId', 'priorCliSessionIds', 'priorCliSessionLeftAt', 'cliSessionIdsLeftSinceAnswer')
function Get-DaAggiornare($accA, $accB) {
    $ma = @{}; foreach ($x in @(Get-Schede $accA | Where-Object { -not $_.Nascosta })) { if (-not $ma.ContainsKey($x.Id)) { $ma[$x.Id] = @() }; $ma[$x.Id] += $x }
    $mb = @{}; foreach ($x in @(Get-Schede $accB | Where-Object { -not $_.Nascosta })) { if (-not $mb.ContainsKey($x.Id)) { $mb[$x.Id] = @() }; $mb[$x.Id] += $x }
    $out = @()
    foreach ($id in $ma.Keys) {
        if (-not $mb.ContainsKey($id)) { continue }
        $ba = @($ma[$id] | Sort-Object UltimaAttivita -Descending)[0]
        $bb = @($mb[$id] | Sort-Object UltimaAttivita -Descending)[0]
        $ta = if ($ba.UltimaAttivita) { $ba.UltimaAttivita } else { [datetime]::MinValue }
        $tb = if ($bb.UltimaAttivita) { $bb.UltimaAttivita } else { [datetime]::MinValue }
        if ($ta -gt $tb) { $out += [pscustomobject]@{ Sorgente = $ba; Scheda = $bb; Da = $accA; A = $accB } }
        elseif ($tb -gt $ta) { $out += [pscustomobject]@{ Sorgente = $bb; Scheda = $ba; Da = $accB; A = $accA } }
    }
    return $out
}
# Copia i campi di avanzamento dalla scheda sorgente a quella di destinazione (l'app deve essere chiusa)
function Update-SchedaDa([string]$sorgente, [string]$dest) {
    $src = Get-Content $sorgente -Raw -Encoding UTF8 | ConvertFrom-Json
    $dst = Get-Content $dest -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($c in $CampiAvanzamento) {
        if ($src.PSObject.Properties[$c]) { $dst | Add-Member -NotePropertyName $c -NotePropertyValue $src.$c -Force }
        elseif ($dst.PSObject.Properties[$c]) { $dst.PSObject.Properties.Remove($c) }
    }
    $txt = $dst | ConvertTo-Json -Depth 100 -Compress
    [void]($txt | ConvertFrom-Json)                                              # controllo: JSON valido
    [IO.File]::WriteAllText($dest, $txt, (New-Object Text.UTF8Encoding $false))  # UTF-8 senza BOM, come l'app
}
# L'app deve gia' essere chiusa (salvo $prova); restituisce il percorso del registro
function Invoke-SincRecenti($accA, $accB, [bool]$prova) {
    $lista = @(Get-DaAggiornare $accA $accB)
    Write-Log "Sincronizza alla piu' recente tra $(Get-NomeAccount $accA.Name) e $(Get-NomeAccount $accB.Name): $($lista.Count) schede da aggiornare"
    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss_fff'                            # v1.10: millisecondi (2026-11-26 v1.9: 'yyyyMMdd_HHmmss')
    $log = @()
    foreach ($e in $lista) {
        $s = $e.Scheda; $f = $e.Sorgente
        $quando = "$($s.UltimaAttivita.ToString('dd/MM/yyyy HH:mm')) -> $($f.UltimaAttivita.ToString('dd/MM/yyyy HH:mm'))"
        if ($prova) { Write-Log "[prova] aggiornerei in $(Get-NomeAccount $e.A.Name): '$($f.Titolo)' ($quando, scheda piu' recente in $(Get-NomeAccount $e.Da.Name))"; continue }
        $bk = Join-Path $backup ("$stamp\" + $s.File.Substring($radice.Length).TrimStart('\'))
        New-Item -ItemType Directory -Force (Split-Path $bk -Parent) | Out-Null
        Copy-Item $s.File $bk                                                  # backup della scheda com'era
        Update-SchedaDa $f.File $s.File
        $log += [pscustomobject]@{ Data = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Azione = 'Aggiorna'; Titolo = $f.Titolo; Id = $s.Id
                                   Da = (Get-NomeAccount $e.Da.Name); A = (Get-NomeAccount $e.A.Name)
                                   Origine = $s.File; Destinazione = ''; Backup = $bk }
        Write-Log "Aggiornata in $(Get-NomeAccount $e.A.Name): $($f.Titolo) ($quando)"
        Add-Stat 'Aggiornate' 1
    }
    if ($log.Count) {
        New-Item -ItemType Directory -Force $Registri | Out-Null
        $r = Join-Path $Registri "sposta_$stamp.csv"
        $log | Export-Csv $r -Delimiter ';' -NoTypeInformation -Encoding UTF8
        Write-Log "Registro: $r"
        return $r
    }
    return $null
}

# --- v1.10: contatore delle sincronizzazioni e sincronizzazione automatica all'avvio -------------------------------
# sposta-statistiche.json (accanto allo script): quante schede sono state archiviate e aggiornate da sempre, e quanti avvii.
$StatFile = Join-Path $PSScriptRoot 'sposta-statistiche.json'
$Stat = [pscustomobject]@{ avvii = 0; archiviate = 0; aggiornate = 0; ultimoAvvio = '' }
if (Test-Path $StatFile) {
    try {
        $js = Get-Content $StatFile -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($p in 'avvii', 'archiviate', 'aggiornate') { if ($js.PSObject.Properties[$p]) { $Stat.$p = [int]$js.$p } }
    } catch { Write-Warning "sposta-statistiche.json non leggibile, contatori ripartiti da zero: $($_.Exception.Message)" }
}
$ContaAvvio = @{ Archiviate = 0; Aggiornate = 0 }                              # solo questo avvio
function Save-Stat {
    $o = [ordered]@{ avvii = $Stat.avvii; archiviate = $Stat.archiviate; aggiornate = $Stat.aggiornate; ultimoAvvio = $Stat.ultimoAvvio }
    try { ($o | ConvertTo-Json) | Set-Content $StatFile -Encoding UTF8 } catch { Write-Log "Contatori non salvati: $($_.Exception.Message)" }
}
function Add-Stat([string]$tipo, [int]$n) {
    $ContaAvvio[$tipo] += $n
    if ($tipo -eq 'Archiviate') { $Stat.archiviate += $n } else { $Stat.aggiornate += $n }
    Save-Stat
}
function Get-TestoStat {
    "Sincronizzazioni: in questo avvio $($ContaAvvio.Archiviate) archiviate e $($ContaAvvio.Aggiornate) aggiornate  |  totale $($Stat.archiviate) archiviate e $($Stat.aggiornate) aggiornate in $($Stat.avvii) avvii"
}
# Tutte le coppie di account (con due account: una sola)
function Get-Coppie {
    $c = @()
    for ($i = 0; $i -lt $accounts.Count; $i++) { for ($j = $i + 1; $j -lt $accounts.Count; $j++) { $c += [pscustomobject]@{ A = $accounts[$i]; B = $accounts[$j] } } }
    return $c
}
# Allinea archiviazione e ultima versione per tutte le coppie. $avvio = all'avvio (nessuna anteprima, una sola conferma se l'app e' aperta)
function Invoke-SincTutto([bool]$avvio) {
    if ($accounts.Count -lt 2) { return }
    $coppie = @(Get-Coppie)
    $prova = (-not $avvio) -and [bool]$ui.chProva.IsChecked
    $nArch = 0; $nRec = 0
    foreach ($c in $coppie) { $nArch += @(Get-DaArchiviare $c.A $c.B).Count; $nRec += @(Get-DaAggiornare $c.A $c.B).Count }
    if (($nArch + $nRec) -eq 0) { Write-Log "Sessioni gia' allineate tra gli account (archiviazione e ultima versione): nessuna sincronizzazione necessaria."; return }
    if ($prova) {
        foreach ($c in $coppie) { [void](Invoke-SincRecenti $c.A $c.B $true); [void](Invoke-SincArchiviate $c.A $c.B $true) }
        Write-Log "(anteprima: nessuna modifica; togliere 'Solo anteprima' per eseguire)"
        return
    }
    if ((Get-ProcessiApp).Count -gt 0) {
        $msg = "Per allineare le sessioni presenti in piu' account ($nRec da aggiornare all'ultima versione, $nArch da archiviare) l'app Claude va chiusa e poi riaperta.`n`nProcedere ora?"
        if ([Windows.MessageBox]::Show($msg, "Sposta sessioni", 'YesNo', 'Question') -ne 'Yes') {
            Write-Log "Sincronizzazione rimandata: $nRec da aggiornare, $nArch da archiviare ('Sincronizza ora' quando vuoi)."
            return
        }
    }
    $chiusa = Close-App
    foreach ($c in $coppie) { [void](Invoke-SincRecenti $c.A $c.B $false); [void](Invoke-SincArchiviate $c.A $c.B $false) }
    if ($chiusa -and $ui.chRiapri.IsChecked) { Start-App }                    # riapre solo se l'aveva chiusa lei
}

# =============================================================================================================
$radice = Get-RadiceSchede
$backup = Join-Path (Split-Path $radice -Parent) 'claude-code-sessions-backup'
$accounts = @(Get-ChildItem $radice -Directory | Where-Object { $_.Name -match '^[0-9a-f-]{36}$' })

# Riga di comando: si usa se e' indicato almeno un parametro operativo; altrimenti si apre la finestra
$daRigaDiComando = [bool]($Ripristina -or $Da -or $A -or $Sessioni.Count -or $NoGui -or $SincArchiviate -or $SincRecenti)

# --- RIGA DI COMANDO ----------------------------------------------------------------------------------------
if ($daRigaDiComando) {
    Write-Log "Sposta-SessioniClaude v$Version  |  schede: $radice`n$(Get-TestoStat)"
    if ($Ripristina) { Invoke-Ripristino $Ripristina ([bool]$Prova) ([bool]$Riavvia); return }
    if ($accounts.Count -lt 2) { throw "Sul PC c'e' un solo account nell'app desktop: niente da spostare." }
    if (-not $Da -or -not $A) { throw "Da riga di comando servono -Da e -A (oppure lanciare senza parametri per la finestra)." }
    $accDa = Resolve-Account $radice $Da
    $accA  = Resolve-Account $radice $A
    if ($accDa.Name -eq $accA.Name) { throw "Origine e destinazione coincidono." }
    if ($SincArchiviate) {
        $da = @(Get-DaArchiviare $accDa $accA).Count
        if ($da -eq 0) { Write-Log "Archiviazione gia' allineata."; return }
        $chiusa = $false
        if (-not $Prova) { $chiusa = Close-App }
        $f = Invoke-SincArchiviate $accDa $accA ([bool]$Prova)
        if ($f) { Write-Log "Annullare con: -Ripristina `"$f`"" }
        if (($Riavvia -or $chiusa) -and -not $Prova) { Start-App }
        return
    }
    if ($SincRecenti) {
        $da = @(Get-DaAggiornare $accDa $accA).Count
        if ($da -eq 0) { Write-Log "Schede gia' allineate sulla piu' recente."; return }
        $chiusa = $false
        if (-not $Prova) { $chiusa = Close-App }
        $f = Invoke-SincRecenti $accDa $accA ([bool]$Prova)
        if ($f) { Write-Log "Annullare con: -Ripristina `"$f`"" }
        if (($Riavvia -or $chiusa) -and -not $Prova) { Start-App }
        return
    }
    $schede = @(Get-Schede $accDa | Sort-Object UltimaAttivita -Descending)
    if ($Sessioni.Count) { $scelte = @($schede | Where-Object { $Sessioni -contains $_.Id -or $Sessioni -contains $_.Cli -or $Sessioni -contains ($_.Id -replace '^local_', '') }) }
    else { $scelte = @($schede | Out-GridView -Title "Sessioni da $($Modalita.ToLower()) (Ctrl/Maiusc per sceglierne piu' di una)" -PassThru) }
    if ($scelte.Count -eq 0) { Write-Log "Nessuna sessione scelta."; return }
    $chiusa = $false
    if (-not $Prova) {
        $ok = Read-Host "$Modalita $($scelte.Count) sessioni: l'app desktop verra' chiusa. Procedere? [S/N]"
        if ($ok -notmatch '^[sS]') { Write-Log "Annullato."; return }
        $chiusa = Close-App
        $cli = Get-ProcessiCli
        if ($cli.Count -gt 0) {
            Write-Warning "Ci sono $($cli.Count) processi Claude Code da terminale aperti: se uno lavora su una sessione scelta, va chiuso prima di riprenderla con l'altro account."
            $ok = Read-Host "Continuare comunque? [S/N]"
            if ($ok -notmatch '^[sS]') { Write-Log "Annullato (app non riaperta)."; return }
        }
    }
    $f = Invoke-Operazione $accDa $accA $scelte $Modalita ([bool]$Prova)
    if ($f) { Write-Log "Annullare con: -Ripristina `"$f`"" }
    if (($Riavvia -or $chiusa) -and -not $Prova) { Start-App }
    return
}

# --- INTERFACCIA GRAFICA (v1.2: due pannelli affiancati, come il trasferimento file di FileZilla) --------------
# Sinistra e destra = due account; le frecce al centro spostano (o copiano) le sessioni selezionate da un lato all'altro.
# Costruita al livello principale dello script (non dentro una funzione): i gestori degli eventi leggono le
# variabili dello script senza .GetNewClosure(); lo stato dei pannelli sta nella tabella $Lati (oggetto condiviso).
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

# Pannello di un lato (stesso XAML per sinistra e destra, nomi con suffisso L / R)
function Get-XamlPannello([string]$k, [string]$titolo) {
@"
    <DockPanel Grid.Column="$(if ($k -eq 'L') { 0 } else { 2 })" Margin="0">
      <TextBlock DockPanel.Dock="Top" Text="$titolo" FontWeight="Bold" Margin="0,0,0,4"/>
      <ComboBox x:Name="cb$k" DockPanel.Dock="Top" Margin="0,0,0,6"/>
      <DockPanel DockPanel.Dock="Top" Margin="0,0,0,6">
        <TextBlock Text="Cerca" VerticalAlignment="Center" Margin="0,0,6,0"/>
        <TextBox x:Name="tb$k" ToolTip="Filtra per titolo o cartella"/>
      </DockPanel>
      <TextBlock x:Name="tx$k" DockPanel.Dock="Bottom" Margin="0,4,0,0" Foreground="#555"/>
      <DataGrid x:Name="dg$k" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Extended"
                CanUserAddRows="False" HeadersVisibility="Column" GridLinesVisibility="Horizontal"
                CanUserSortColumns="False" RowHeight="22">
        <!-- 2026-10-26 v1.4: RowStyle con Background="{Binding Colore}" e DataTrigger su Vuota: il colore non compariva.
             Dalla v1.5 colore e righe vuote sono impostati in codice (Set-StileRiga, evento LoadingRow). -->
        <DataGrid.Columns>
          <DataGridTextColumn Header="Titolo" Binding="{Binding Titolo}" Width="2*"/>
          <DataGridTextColumn Header="Ultima attivita'" Binding="{Binding UltimaTesto}" Width="115"/>
          <DataGridTextColumn Header="Anche nell'altro" Binding="{Binding Altro}" Width="60"/>
          <DataGridTextColumn Header="Cartella" Binding="{Binding Cartella}" Width="2*"/>
        </DataGrid.Columns>
      </DataGrid>
    </DockPanel>
"@
}
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Sposta sessioni Claude v$Version" Width="1300" Height="760" WindowStartupLocation="CenterScreen"
        FontFamily="Segoe UI" FontSize="13">
  <Grid Margin="12">
    <Grid.RowDefinitions>
      <RowDefinition Height="*"/><RowDefinition Height="Auto"/><RowDefinition Height="130"/>
    </Grid.RowDefinitions>
    <Grid Grid.Row="0">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*"/><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>
$(Get-XamlPannello 'L' 'Account di sinistra')
      <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="10,0">
        <Button x:Name="btDestra" Content="&#x2192;" FontSize="26" Height="48" Margin="0,0,0,10"
                ToolTip="Sessioni selezionate a sinistra -&gt; account di destra"/>
        <Button x:Name="btSinistra" Content="&#x2190;" FontSize="26" Height="48" Margin="0,0,0,18"
                ToolTip="Sessioni selezionate a destra -&gt; account di sinistra"/>
        <RadioButton x:Name="rbSposta" Content="Sposta" Margin="0,0,0,4"
                     ToolTip="La sessione passa nell'altro account e sparisce da questo (scheda in backup)"/>
        <RadioButton x:Name="rbCopia" Content="Copia (in entrambi)" IsChecked="True" Margin="0,0,0,12"
                     ToolTip="La sessione compare in tutti e due gli account"/>
        <CheckBox x:Name="chProva" Content="Solo anteprima" Margin="0,0,0,4"
                  ToolTip="Le frecce scrivono nel registro cosa farebbero, senza modificare nulla e senza chiudere l'app"/>
        <CheckBox x:Name="chRiapri" Content="Riapri l'app alla fine" IsChecked="True" Margin="0,0,0,4"/>
        <CheckBox x:Name="chArchiviate" Content="Mostra archiviate" Margin="0,0,0,12"/>
        <Button x:Name="btAggiorna" Content="Aggiorna" Padding="6,3" Margin="0,0,0,6"/>
        <Button x:Name="btSincro" Content="Sincronizza ora" Padding="6,3" Margin="0,0,0,6" ToolTip="Allinea tra gli account l'archiviazione e l'ultima versione delle sessioni presenti in piu' account (avviene gia' da sola all'avvio)"/>
        <Button x:Name="btRinomina" Content="Rinomina account..." Padding="6,3" Margin="0,0,0,6" ToolTip="Da' un nome ai due account mostrati (salvato in sposta-config.json)"/>
        <Button x:Name="btRipristina" Content="Ripristina..." Padding="6,3" ToolTip="Annulla un'esecuzione scegliendo il suo registro"/>
      </StackPanel>
$(Get-XamlPannello 'R' 'Account di destra')
    </Grid>
    <TextBlock x:Name="txStato" Grid.Row="1" Margin="0,8,0,6" Foreground="#555"/>
    <TextBox x:Name="tbLog" Grid.Row="2" IsReadOnly="True" VerticalScrollBarVisibility="Auto" TextWrapping="Wrap"
             FontFamily="Consolas" FontSize="12"/>
  </Grid>
</Window>
"@
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
foreach ($n in 'cbL','tbL','txL','dgL','cbR','tbR','txR','dgR','btDestra','btSinistra','rbSposta','rbCopia','chProva','chRiapri','chArchiviate','btAggiorna','btSincro','btRinomina','btRipristina','txStato','tbLog') {
    $ui[$n] = $win.FindName($n)
}
$script:LogBox = $ui.tbLog
$Lati = @{ L = @{ cb = $ui.cbL; tb = $ui.tbL; dg = $ui.dgL; tx = $ui.txL; Tutte = @() }
           R = @{ cb = $ui.cbR; tb = $ui.tbR; dg = $ui.dgR; tx = $ui.txR; Tutte = @() } }

function Get-AccLato([string]$k) { $it = $Lati[$k].cb.SelectedItem; if ($it) { $it.Tag } else { $null } }
function Get-Opposto([string]$k) { if ($k -eq 'L') { 'R' } else { 'L' } }

# Tendine: "etichetta (n sessioni)"; Tag = cartella dell'account. Mantiene la scelta corrente.
function Fill-Account {
    foreach ($k in 'L', 'R') {
        $cb = $Lati[$k].cb; $prima = Get-AccLato $k
        $cb.Items.Clear()
        foreach ($a in $accounts) {
            $it = New-Object Windows.Controls.ComboBoxItem
            $it.Content = "$(Get-NomeAccount $a.Name)  ($(@(Get-ChildItem $a.FullName -Recurse -Filter 'local_*.json').Count) sessioni)"
            $it.Tag = $a
            [void]$cb.Items.Add($it)
            if ($prima -and $prima.Name -eq $a.Name) { $cb.SelectedItem = $it }
        }
    }
}

function Update-Stato {
    $app = (Get-ProcessiApp).Count; $cli = (Get-ProcessiCli).Count
    $ui.txStato.Text = "App desktop: $(if ($app) { 'APERTA (verra'' chiusa alla prima freccia)' } else { 'chiusa' })   |   processi Claude da terminale: $cli   |   schede: $radice"
}

# v1.3: schede di entrambi i lati allineate. Colore = progetto (cartella), uguale nei due pannelli; una sessione presente
# in tutti e due gli account occupa la stessa riga (sull'altro lato resta una riga vuota grigia se assente).
$Palette = @('#DCEBFA','#E3F4D7','#FBE5CF','#EBDDF5','#FFF4C2','#D5F1EF','#F8D9E1','#E4E8C8','#D9DEF7','#F2DFD0','#CFEBDD','#EFD5EC')
function New-RigaVuota([string]$id, [string]$gruppo) {
    [pscustomobject]@{ Titolo = ''; UltimaTesto = ''; Altro = ''; Cartella = ''; Vuota = $true; Tipo = 'vuota'; Gruppo = $gruppo; Colore = '#EEEEEE'; Id = $id; Archiviata = $false }
}
# v1.6: riga di intestazione di un progetto (stile cartella) e riga di spazio tra due progetti; non selezionabili (Vuota)
$script:ColoriProgetto = @{}
function Get-ColoreScuro([string]$hex) {
    $c = [Windows.Media.ColorConverter]::ConvertFromString($hex)
    $f = 0.82
    return ('#{0:X2}{1:X2}{2:X2}' -f [int]($c.R * $f), [int]($c.G * $f), [int]($c.B * $f))
}
function New-RigaIntestazione([string]$gruppo) {
    $nome = if ($gruppo) { Split-Path $gruppo -Leaf } else { '' }
    if (-not $nome) { $nome = if ($gruppo) { $gruppo } else { '(senza cartella)' } }
    $col = if ($gruppo -and $script:ColoriProgetto.ContainsKey($gruppo)) { Get-ColoreScuro $script:ColoriProgetto[$gruppo] } else { '#CCCCCC' }
    [pscustomobject]@{ Titolo = "$([char]::ConvertFromUtf32(0x1F4C1)) $nome"; UltimaTesto = ''; Altro = ''; Cartella = $gruppo; Vuota = $true
                       Tipo = 'intestazione'; Gruppo = $gruppo; Colore = $col; Id = ''; Archiviata = $false }
}
function New-RigaSpazio {
    [pscustomobject]@{ Titolo = ''; UltimaTesto = ''; Altro = ''; Cartella = ''; Vuota = $true; Tipo = 'spazio'; Gruppo = ''; Colore = '#FFFFFF'; Id = ''; Archiviata = $false }
}
function Update-Allineato {
    $dati = @{ L = @{}; R = @{} }
    foreach ($k in 'L', 'R') {
        $acc = Get-AccLato $k
        if ($acc) { foreach ($x in @(Get-Schede $acc)) { $dati[$k][$x.Id] = $x } }
    }
    $aL = Get-AccLato 'L'; $aR = Get-AccLato 'R'
    $stessi = ($aL -and $aR -and $aL.Name -eq $aR.Name)
    # un colore per cartella, assegnato in ordine alfabetico sull'unione delle due liste (stesso colore nei due pannelli)
    $cart = @(@($dati.L.Values) + @($dati.R.Values) | ForEach-Object { [string]$_.Cartella } | Where-Object { $_ } | Sort-Object -Unique)
    $mappa = @{}; for ($n = 0; $n -lt $cart.Count; $n++) { $mappa[$cart[$n]] = $Palette[$n % $Palette.Count] }
    $script:ColoriProgetto = $mappa
    # unione delle sessioni, ordinate per progetto (il piu' recente per primo) e poi per ultima attivita' decrescente
    $tutte = @{}
    foreach ($k in 'L', 'R') { foreach ($id in $dati[$k].Keys) {
        $x = $dati[$k][$id]
        if (-not $tutte.ContainsKey($id)) { $tutte[$id] = @{ Cartella = [string]$x.Cartella; Ult = $x.UltimaAttivita } }
        elseif ($x.UltimaAttivita -and (-not $tutte[$id].Ult -or $x.UltimaAttivita -gt $tutte[$id].Ult)) { $tutte[$id].Ult = $x.UltimaAttivita }
    } }
    $ultProg = @{}
    foreach ($id in $tutte.Keys) {
        $c = $tutte[$id].Cartella; $u = $tutte[$id].Ult
        if (-not $ultProg.ContainsKey($c) -or ($u -and (-not $ultProg[$c] -or $u -gt $ultProg[$c]))) { $ultProg[$c] = $u }
    }
    $ordine = @($tutte.Keys | Sort-Object `
        @{ Expression = { $ultProg[$tutte[$_].Cartella] }; Descending = $true }, `
        @{ Expression = { $tutte[$_].Cartella } }, `
        @{ Expression = { $tutte[$_].Ult }; Descending = $true })
    foreach ($k in 'L', 'R') {
        $o = if ($k -eq 'L') { 'R' } else { 'L' }
        $righe = @(); $reali = @()
        foreach ($id in $ordine) {
            $x = $dati[$k][$id]
            if (-not $x) { $righe += New-RigaVuota $id ([string]$tutte[$id].Cartella); continue }
            $ult = if ($x.UltimaAttivita) { $x.UltimaAttivita.ToString('dd/MM/yyyy HH:mm') } else { '' }
            $altro = if ($dati[$o].ContainsKey($id) -and -not $stessi) { 'si' } else { '' }
            $col = if ($x.Cartella) { $mappa[[string]$x.Cartella] } else { '#FFFFFF' }
            $r = $x | Select-Object *, @{ n = 'UltimaTesto'; e = { $ult } }, @{ n = 'Altro'; e = { $altro } },
                 @{ n = 'Vuota'; e = { $false } }, @{ n = 'Tipo'; e = { 'sessione' } }, @{ n = 'Gruppo'; e = { [string]$x.Cartella } }, @{ n = 'Colore'; e = { $col } }
            $reali += $r; $righe += $r
        }
        $Lati[$k].Tutte = $reali
        $Lati[$k].Righe = $righe
    }
    Apply-Filtro 'L'; Apply-Filtro 'R'
}
# Filtro (ricerca + archiviate): una riga sparisce da entrambi i lati solo se non passa il filtro in nessuno dei due
function Test-Passa($r, [string]$q) {
    ($ui.chArchiviate.IsChecked -or -not $r.Archiviata) -and (-not $q -or "$($r.Titolo) $($r.Cartella)" -like "*$q*")
}
function Apply-Filtro([string]$k) {
    $o = if ($k -eq 'L') { 'R' } else { 'L' }
    $q = $Lati[$k].tb.Text.Trim(); $qo = $Lati[$o].tb.Text.Trim()
    $altri = @{}; foreach ($r in $Lati[$o].Tutte) { $altri[$r.Id] = $r }
    $v = @(); $n = 0
    foreach ($r in $Lati[$k].Righe) {
        $okAltro = $altri.ContainsKey($r.Id) -and (Test-Passa $altri[$r.Id] $qo)
        if ($r.Vuota) {
            if ($okAltro) { $v += $r }                                   # l'altro lato la mostra: riga vuota per l'allineamento
        } elseif (Test-Passa $r $q) { $v += $r; $n++ }
        elseif ($okAltro) { $v += New-RigaVuota $r.Id ([string]$r.Gruppo) }
    }
    # v1.6: intestazione (cartella) prima del primo elemento di ogni progetto e riga di spazio tra i progetti.
    # Le righe visibili sono le stesse nei due lati, quindi anche intestazioni e spazi cadono sulle stesse righe.
    $fin = @(); $gPrec = $null; $primo = $true
    foreach ($r in $v) {
        if ($primo -or $r.Gruppo -ne $gPrec) {
            if (-not $primo) { $fin += New-RigaSpazio }
            $fin += New-RigaIntestazione ([string]$r.Gruppo)
            $gPrec = $r.Gruppo; $primo = $false
        }
        $fin += $r
    }
    $v = $fin
    $Lati[$k].dg.ItemsSource = $v
    $Lati[$k].Mostrate = $n
    Update-Conteggio $k
}
# v1.5: colore di sfondo e riga vuota non cliccabile, impostati sulla riga quando la griglia la crea o la riusa
function Set-StileRiga($riga) {
    $it = $riga.Item
    if ($it -isnot [psobject] -or -not ($it.PSObject.Properties['Colore'])) { return }
    try {
        $c = [Windows.Media.ColorConverter]::ConvertFromString([string]$it.Colore)
        $b = New-Object Windows.Media.SolidColorBrush $c
        $b.Freeze()
        $riga.Background = $b
    } catch { $riga.Background = [Windows.Media.Brushes]::White }
    $riga.IsHitTestVisible = -not [bool]$it.Vuota
    # v1.6: intestazione in grassetto, riga di spazio piu' bassa
    $riga.FontWeight = if ($it.Tipo -eq 'intestazione') { [Windows.FontWeights]::Bold } else { [Windows.FontWeights]::Normal }
    $riga.Height = if ($it.Tipo -eq 'spazio') { 10 } else { 22 }
}
function Update-Conteggio([string]$k) {
    $sel = @($Lati[$k].dg.SelectedItems | Where-Object { -not $_.Vuota }).Count
    $Lati[$k].tx.Text = "$($Lati[$k].Mostrate) sessioni mostrate su $(@($Lati[$k].Tutte).Count), $sel selezionate"
}

function Update-Tutto { Update-Allineato; Update-Stato }
# Freccia: dal lato $k verso il lato opposto
function Invoke-Freccia([string]$k) {
    $da = Get-AccLato $k; $a = Get-AccLato (Get-Opposto $k)
    if (-not $da -or -not $a) { [void][Windows.MessageBox]::Show("Scegliere un account per ogni lato.", "Sposta sessioni"); return }
    if ($da.Name -eq $a.Name) { [void][Windows.MessageBox]::Show("I due lati mostrano lo stesso account.", "Sposta sessioni"); return }
    $sel = @($Lati[$k].dg.SelectedItems | Where-Object { -not $_.Vuota })
    if ($sel.Count -eq 0) { [void][Windows.MessageBox]::Show("Selezionare almeno una sessione nel pannello di $(if ($k -eq 'L') { 'sinistra' } else { 'destra' }).", "Sposta sessioni"); return }
    $mod = if ($ui.rbCopia.IsChecked) { 'Copia' } else { 'Sposta' }
    if ($ui.chProva.IsChecked) {
        try { [void](Invoke-Operazione $da $a $sel $mod $true) } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
        Write-Log "(anteprima: nessuna modifica; togliere 'Solo anteprima' per eseguire)"
        return
    }
    $msg = "$mod $($sel.Count) sessioni da $(Get-NomeAccount $da.Name) a $(Get-NomeAccount $a.Name).`n`n" +
           "L'app desktop di Claude verra' chiusa (le sessioni in corso nell'app si fermano).`nProcedere?"
    if ([Windows.MessageBox]::Show($msg, "Sposta sessioni", 'YesNo', 'Question') -ne 'Yes') { return }
    try {
        [void](Close-App)
        $cli = (Get-ProcessiCli).Count
        if ($cli -gt 0) {
            $m2 = "Ci sono $cli processi Claude Code da terminale aperti.`nSe uno lavora su una sessione scelta, va chiuso prima di riprenderla con l'altro account.`n`nContinuare?"
            if ([Windows.MessageBox]::Show($m2, "Sposta sessioni", 'YesNo', 'Warning') -ne 'Yes') { Write-Log "Annullato (app non riaperta)."; Update-Stato; return }
        }
        $f = Invoke-Operazione $da $a $sel $mod $false
        if ($f) { Write-Log "Per annullare: 'Ripristina...' e scegliere $([IO.Path]::GetFileName($f))" }
        if ($ui.chRiapri.IsChecked) { Start-App }
    } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Fill-Account; Update-Tutto
}

$ui.cbL.Add_SelectionChanged({ Update-Allineato })
$ui.cbR.Add_SelectionChanged({ Update-Allineato })
$ui.tbL.Add_TextChanged({ Apply-Filtro 'L'; Apply-Filtro 'R' })
$ui.tbR.Add_TextChanged({ Apply-Filtro 'R'; Apply-Filtro 'L' })
$ui.dgL.Add_LoadingRow({ Set-StileRiga $args[1].Row })
$ui.dgR.Add_LoadingRow({ Set-StileRiga $args[1].Row })
$ui.dgL.Add_SelectionChanged({ Update-Conteggio 'L' })
$ui.dgR.Add_SelectionChanged({ Update-Conteggio 'R' })
$ui.chArchiviate.Add_Click({ Apply-Filtro 'L'; Apply-Filtro 'R' })
$ui.btDestra.Add_Click({ Invoke-Freccia 'L' })
$ui.btSinistra.Add_Click({ Invoke-Freccia 'R' })
$ui.btAggiorna.Add_Click({ Fill-Account; Update-Tutto })
# v1.10: un solo pulsante manuale (all'avvio la sincronizzazione parte da sola)
$ui.btSincro.Add_Click({
    try { Invoke-SincTutto $false } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Fill-Account; Update-Tutto
})
# v1.3: dare un nome agli account mostrati (salvato in sposta-config.json, vale anche per la riga di comando)
$ui.btRinomina.Add_Click({
    Add-Type -AssemblyName Microsoft.VisualBasic
    foreach ($k in 'L', 'R') {
        $acc = Get-AccLato $k
        if (-not $acc) { continue }
        $lato = if ($k -eq 'L') { 'sinistra' } else { 'destra' }
        $nuovo = [Microsoft.VisualBasic.Interaction]::InputBox("Nome per l'account di $lato ($($acc.Name)).`\nLasciare vuoto per non cambiare.", "Rinomina account", (Get-NomeAccount $acc.Name))
        if ($nuovo.Trim()) { $Etichette[$acc.Name.ToLower()] = $nuovo.Trim() }
    }
    try { Save-Etichette; Write-Log "Nomi salvati in $ConfigFile" } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Fill-Account; Update-Tutto
})
$ui.btRipristina.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.InitialDirectory = $(if (Test-Path $Registri) { $Registri } else { $PSScriptRoot })
    $dlg.Filter = "Registri (sposta_*.csv)|sposta_*.csv"
    if ($dlg.ShowDialog() -ne 'OK') { return }
    if ([Windows.MessageBox]::Show("Annullare le operazioni di $([IO.Path]::GetFileName($dlg.FileName))?`nL'app desktop verra' chiusa.", "Sposta sessioni", 'YesNo', 'Question') -ne 'Yes') { return }
    try { Invoke-Ripristino $dlg.FileName $false ([bool]$ui.chRiapri.IsChecked) } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Fill-Account; Update-Tutto
})

# Avvio: personale a sinistra e lavoro a destra se presenti, altrimenti i primi due account
Fill-Account
$nomi = @($accounts | ForEach-Object { Get-NomeAccount $_.Name })
$iL = [array]::IndexOf($nomi, 'personale'); if ($iL -lt 0) { $iL = 0 }
$iR = [array]::IndexOf($nomi, 'lavoro');    if ($iR -lt 0) { $iR = [Math]::Min(1, $accounts.Count - 1) }
$ui.cbL.SelectedIndex = $iL; $ui.cbR.SelectedIndex = $iR
Update-Tutto
Write-Log "Sposta-SessioniClaude v$Version  |  $($accounts.Count) account. Selezionare le sessioni in un pannello e premere la freccia verso l'altro."
if ($accounts.Count -lt 2) { Write-Log "Sul PC c'e' un solo account nell'app desktop: niente da spostare." }
# v1.3: i due pannelli scorrono insieme (hanno sempre lo stesso numero di righe)
function Find-ScrollViewer($o) {
    if ($o -is [Windows.Controls.ScrollViewer]) { return $o }
    for ($n = 0; $n -lt [Windows.Media.VisualTreeHelper]::GetChildrenCount($o); $n++) {
        $r = Find-ScrollViewer ([Windows.Media.VisualTreeHelper]::GetChild($o, $n))
        if ($r) { return $r }
    }
    return $null
}
$win.Add_ContentRendered({
    if (-not $script:AvvioFatto) {                                             # v1.10: una volta sola, dopo la comparsa della finestra
        $script:AvvioFatto = $true
        $Stat.avvii++; $Stat.ultimoAvvio = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Save-Stat
        if ($NoSincAvvio -or -not $SincAvvio) { Write-Log "Sincronizzazione all'avvio disattivata." }
        else {
            Write-Log "Controllo le sessioni presenti in piu' account..."
            try { Invoke-SincTutto $true } catch { Write-Log "ERRORE nella sincronizzazione all'avvio: $($_.Exception.Message)" }
        }
        Fill-Account; Update-Tutto
        Write-Log (Get-TestoStat)
    }
    $Lati.L.sv = Find-ScrollViewer $ui.dgL
    $Lati.R.sv = Find-ScrollViewer $ui.dgR
    if ($Lati.L.sv -and $Lati.R.sv) {
        $Lati.L.sv.Add_ScrollChanged({ if ($Lati.R.sv.VerticalOffset -ne $Lati.L.sv.VerticalOffset) { $Lati.R.sv.ScrollToVerticalOffset($Lati.L.sv.VerticalOffset) } })
        $Lati.R.sv.Add_ScrollChanged({ if ($Lati.L.sv.VerticalOffset -ne $Lati.R.sv.VerticalOffset) { $Lati.L.sv.ScrollToVerticalOffset($Lati.R.sv.VerticalOffset) } })
    }
})
[void]$win.ShowDialog()

# =============================================================================================================
# 2026-10-26 v1.1 - finestra a pannello unico, sostituita dalla v1.2:
<#
# --- INTERFACCIA GRAFICA (v1.1) -----------------------------------------------------------------------------
# Costruita al livello principale dello script (non dentro una funzione): i gestori degli eventi leggono e
# scrivono le variabili $script: senza .GetNewClosure().
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Sposta sessioni Claude v$Version" Width="1100" Height="720" WindowStartupLocation="CenterScreen"
        FontFamily="Segoe UI" FontSize="13">
  <Grid Margin="12">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/><RowDefinition Height="140"/>
    </Grid.RowDefinitions>
    <WrapPanel Grid.Row="0" Margin="0,0,0,8">
      <TextBlock Text="Da" VerticalAlignment="Center" Margin="0,0,6,0"/>
      <ComboBox x:Name="cbDa" Width="230" Margin="0,0,16,0"/>
      <TextBlock Text="A" VerticalAlignment="Center" Margin="0,0,6,0"/>
      <ComboBox x:Name="cbA" Width="230" Margin="0,0,16,0"/>
      <RadioButton x:Name="rbSposta" Content="Sposta" IsChecked="True" VerticalAlignment="Center" Margin="0,0,10,0"
                   ToolTip="La sessione passa nell'account di destinazione e sparisce da quello di origine (scheda in backup)"/>
      <RadioButton x:Name="rbCopia" Content="Copia (in entrambi)" VerticalAlignment="Center" Margin="0,0,16,0"
                   ToolTip="La sessione compare in tutti e due gli account"/>
      <CheckBox x:Name="chRiapri" Content="Riapri l'app alla fine" IsChecked="True" VerticalAlignment="Center"/>
    </WrapPanel>
    <WrapPanel Grid.Row="1" Margin="0,0,0,8">
      <TextBlock Text="Cerca" VerticalAlignment="Center" Margin="0,0,6,0"/>
      <TextBox x:Name="tbCerca" Width="320" Margin="0,0,16,0" ToolTip="Filtra per titolo o cartella"/>
      <CheckBox x:Name="chArchiviate" Content="Mostra archiviate" VerticalAlignment="Center" Margin="0,0,16,0"/>
      <Button x:Name="btTutte" Content="Seleziona tutte" Padding="10,2" Margin="0,0,8,0"/>
      <Button x:Name="btAggiorna" Content="Aggiorna" Padding="10,2" Margin="0,0,16,0"/>
      <TextBlock x:Name="txStato" VerticalAlignment="Center" Foreground="#555"/>
    </WrapPanel>
    <DataGrid x:Name="dg" Grid.Row="2" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Extended"
              CanUserAddRows="False" HeadersVisibility="Column" GridLinesVisibility="Horizontal">
      <DataGrid.Columns>
        <DataGridTextColumn Header="Titolo" Binding="{Binding Titolo}" Width="3*"/>
        <DataGridTextColumn Header="Ultima attivita'" Binding="{Binding UltimaTesto}" Width="140" SortMemberPath="UltimaAttivita"/>
        <DataGridTextColumn Header="Cartella" Binding="{Binding Cartella}" Width="3*"/>
        <DataGridTextColumn Header="Arch." Binding="{Binding ArchTesto}" Width="50"/>
        <DataGridTextColumn Header="Id" Binding="{Binding Id}" Width="120"/>
      </DataGrid.Columns>
    </DataGrid>
    <DockPanel Grid.Row="3" Margin="0,8,0,8" LastChildFill="False">
      <TextBlock x:Name="txSel" DockPanel.Dock="Left" VerticalAlignment="Center"/>
      <Button x:Name="btEsegui" Content="Esegui" DockPanel.Dock="Right" Padding="18,4" Margin="8,0,0,0" FontWeight="Bold"/>
      <Button x:Name="btProva" Content="Anteprima" DockPanel.Dock="Right" Padding="14,4" Margin="8,0,0,0"
              ToolTip="Mostra cosa farebbe, senza modificare nulla e senza chiudere l'app"/>
      <Button x:Name="btRipristina" Content="Ripristina da registro..." DockPanel.Dock="Right" Padding="14,4"/>
    </DockPanel>
    <TextBox x:Name="tbLog" Grid.Row="4" IsReadOnly="True" VerticalScrollBarVisibility="Auto" TextWrapping="Wrap"
             FontFamily="Consolas" FontSize="12"/>
  </Grid>
</Window>
"@
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
foreach ($n in 'cbDa','cbA','rbSposta','rbCopia','chRiapri','tbCerca','chArchiviate','btTutte','btAggiorna','txStato','dg','txSel','btEsegui','btProva','btRipristina','tbLog') {
    $ui[$n] = $win.FindName($n)
}
$script:LogBox = $ui.tbLog
$script:Tutte = @()

# Voci delle due tendine: "etichetta (n sessioni)"; Tag = cartella dell'account
function Fill-Account {
    foreach ($cb in $ui.cbDa, $ui.cbA) {
        $cb.Items.Clear()
        foreach ($a in $accounts) {
            $it = New-Object Windows.Controls.ComboBoxItem
            $it.Content = "$(Get-NomeAccount $a.Name)  ($(@(Get-ChildItem $a.FullName -Recurse -Filter 'local_*.json').Count) sessioni)"
            $it.Tag = $a
            [void]$cb.Items.Add($it)
        }
    }
}
function Get-AccScelto($cb) { if ($cb.SelectedItem) { $cb.SelectedItem.Tag } else { $null } }

# Stato dell'app e dei terminali, mostrato accanto ai pulsanti
function Update-Stato {
    $app = (Get-ProcessiApp).Count; $cli = (Get-ProcessiCli).Count
    $ui.txStato.Text = "App desktop: $(if ($app) { 'APERTA (verra'' chiusa)' } else { 'chiusa' })   |   processi Claude da terminale: $cli"
}

# Elenco delle sessioni dell'account di origine, con filtro di ricerca e archiviate
function Update-Lista {
    $acc = Get-AccScelto $ui.cbDa
    if (-not $acc) { $ui.dg.ItemsSource = $null; return }
    $script:Tutte = @(Get-Schede $acc | Sort-Object UltimaAttivita -Descending | ForEach-Object {
        $_ | Add-Member -NotePropertyName UltimaTesto -NotePropertyValue $(if ($_.UltimaAttivita) { $_.UltimaAttivita.ToString('dd/MM/yyyy HH:mm') } else { '' }) -PassThru |
             Add-Member -NotePropertyName ArchTesto -NotePropertyValue $(if ($_.Archiviata) { 'si' } else { '' }) -PassThru
    })
    Apply-Filtro
}
function Apply-Filtro {
    $q = $ui.tbCerca.Text.Trim()
    $v = @($script:Tutte | Where-Object {
        ($ui.chArchiviate.IsChecked -or -not $_.Archiviata) -and
        (-not $q -or "$($_.Titolo) $($_.Cartella)" -like "*$q*")
    })
    $ui.dg.ItemsSource = $v
    $ui.txSel.Text = "$($v.Count) sessioni mostrate, 0 selezionate"
}

$ui.cbDa.Add_SelectionChanged({ Update-Lista })
$ui.tbCerca.Add_TextChanged({ Apply-Filtro })
$ui.chArchiviate.Add_Click({ Apply-Filtro })
$ui.btTutte.Add_Click({ $ui.dg.SelectAll() })
$ui.btAggiorna.Add_Click({ Update-Stato; Update-Lista })
$ui.dg.Add_SelectionChanged({ $ui.txSel.Text = "$(@($ui.dg.ItemsSource).Count) sessioni mostrate, $($ui.dg.SelectedItems.Count) selezionate" })

# Controlli comuni ad Anteprima ed Esegui; restituisce $null se manca qualcosa
function Get-Richiesta {
    $da = Get-AccScelto $ui.cbDa; $a = Get-AccScelto $ui.cbA
    if (-not $da -or -not $a) { [void][Windows.MessageBox]::Show("Scegliere l'account di origine e quello di destinazione.", "Sposta sessioni"); return $null }
    if ($da.Name -eq $a.Name) { [void][Windows.MessageBox]::Show("Origine e destinazione coincidono.", "Sposta sessioni"); return $null }
    $sel = @($ui.dg.SelectedItems)
    if ($sel.Count -eq 0) { [void][Windows.MessageBox]::Show("Selezionare almeno una sessione.", "Sposta sessioni"); return $null }
    return @{ Da = $da; A = $a; Scelte = $sel; Modalita = $(if ($ui.rbCopia.IsChecked) { 'Copia' } else { 'Sposta' }) }
}

$ui.btProva.Add_Click({
    $r = Get-Richiesta; if (-not $r) { return }
    try { [void](Invoke-Operazione $r.Da $r.A $r.Scelte $r.Modalita $true) } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
})

$ui.btEsegui.Add_Click({
    $r = Get-Richiesta; if (-not $r) { return }
    $msg = "$($r.Modalita) $($r.Scelte.Count) sessioni da $(Get-NomeAccount $r.Da.Name) a $(Get-NomeAccount $r.A.Name).`n`n" +
           "L'app desktop di Claude verra' chiusa (le sessioni in corso nell'app si fermano).`nProcedere?"
    if ([Windows.MessageBox]::Show($msg, "Sposta sessioni", 'YesNo', 'Question') -ne 'Yes') { return }
    try {
        $chiusa = Close-App
        $cli = (Get-ProcessiCli).Count
        if ($cli -gt 0) {
            $m2 = "Ci sono $cli processi Claude Code da terminale aperti.`nSe uno lavora su una sessione scelta, va chiuso prima di riprenderla con l'altro account.`n`nContinuare?"
            if ([Windows.MessageBox]::Show($m2, "Sposta sessioni", 'YesNo', 'Warning') -ne 'Yes') { Write-Log "Annullato (app non riaperta)."; Update-Stato; return }
        }
        $f = Invoke-Operazione $r.Da $r.A $r.Scelte $r.Modalita $false
        if ($ui.chRiapri.IsChecked) { Start-App }                                    # riapre l'app (anche se era gia' chiusa)
        Fill-Account; $ui.cbDa.SelectedIndex = [array]::IndexOf($accounts, $r.Da); $ui.cbA.SelectedIndex = [array]::IndexOf($accounts, $r.A)
        Update-Lista
        if ($f) { Write-Log "Per annullare: 'Ripristina da registro...' e scegliere $([IO.Path]::GetFileName($f))" }
    } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Update-Stato
})

$ui.btRipristina.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.InitialDirectory = $(if (Test-Path $Registri) { $Registri } else { $PSScriptRoot })
    $dlg.Filter = "Registri (sposta_*.csv)|sposta_*.csv"
    if ($dlg.ShowDialog() -ne 'OK') { return }
    if ([Windows.MessageBox]::Show("Annullare le operazioni di $([IO.Path]::GetFileName($dlg.FileName))?`nL'app desktop verra' chiusa.", "Sposta sessioni", 'YesNo', 'Question') -ne 'Yes') { return }
    try { Invoke-Ripristino $dlg.FileName $false ([bool]$ui.chRiapri.IsChecked); Fill-Account; Update-Lista } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Update-Stato
})

# Avvio: personale come origine e lavoro come destinazione se presenti, altrimenti i primi due account
Fill-Account
$iDa = [array]::IndexOf(@($accounts | ForEach-Object { Get-NomeAccount $_.Name }), 'personale'); if ($iDa -lt 0) { $iDa = 0 }
$iA  = [array]::IndexOf(@($accounts | ForEach-Object { Get-NomeAccount $_.Name }), 'lavoro');    if ($iA -lt 0) { $iA = [Math]::Min(1, $accounts.Count - 1) }
$ui.cbDa.SelectedIndex = $iDa; $ui.cbA.SelectedIndex = $iA
Update-Stato
Write-Log "Sposta-SessioniClaude v$Version  |  schede: $radice  |  $($accounts.Count) account"
if ($accounts.Count -lt 2) { Write-Log "Sul PC c'e' un solo account nell'app desktop: niente da spostare." }
[void]$win.ShowDialog()
#>

# =============================================================================================================
# 2026-10-26 v1.0 - corpo principale precedente (solo riga di comando), sostituito dalla v1.1:
<#
# =============================================================================================================
$radice = Get-RadiceSchede
$backup = Join-Path (Split-Path $radice -Parent) 'claude-code-sessions-backup'
Write-Host "Sposta-SessioniClaude v$Version  |  schede: $radice"

# --- Ripristino -----------------------------------------------------------------------------------------------
if ($Ripristina) {
    $righe = @(Import-Csv $Ripristina -Delimiter ';')
    $chiusa = $false
    if (-not $Prova) { $chiusa = Close-App }
    foreach ($r in $righe) {
        if ($Prova) { Write-Host "[prova] annullerei: $($r.Azione) $($r.Titolo)"; continue }
        if ($r.Destinazione -and (Test-Path $r.Destinazione)) { Remove-Item $r.Destinazione -Force }   # scheda creata dal tool
        if ($r.Azione -eq 'Sposta' -and $r.Backup -and (Test-Path $r.Backup) -and -not (Test-Path $r.Origine)) {
            Move-Item $r.Backup $r.Origine                                             # rimette la scheda originale
        }
        Write-Host "Annullato: $($r.Titolo)"
    }
    if ($Riavvia -or $chiusa) { if (-not $Prova) { Start-App } }
    return
}

# --- Scelta degli account -------------------------------------------------------------------------------------
$accounts = @(Get-ChildItem $radice -Directory | Where-Object { $_.Name -match '^[0-9a-f-]{36}$' })
if ($accounts.Count -lt 2) { throw "Sul PC c'e' un solo account nell'app desktop: niente da spostare." }
$scegli = { param($titolo, $escludi)
    $sel = $accounts | Where-Object { $_.Name -ne $escludi } |
        ForEach-Object { [pscustomobject]@{ Account = (Get-NomeAccount $_.Name); Uuid = $_.Name; Schede = @(Get-ChildItem $_.FullName -Recurse -Filter 'local_*.json').Count } } |
        Out-GridView -Title $titolo -OutputMode Single
    if (-not $sel) { throw "Nessun account scelto." }
    $accounts | Where-Object { $_.Name -eq $sel.Uuid }
}
$accDa = if ($Da) { Resolve-Account $radice $Da } else { & $scegli "Account di ORIGINE" "" }
$accA  = if ($A)  { Resolve-Account $radice $A }  else { & $scegli "Account di DESTINAZIONE" $accDa.Name }
if ($accDa.Name -eq $accA.Name) { throw "Origine e destinazione coincidono." }
$orgA = Get-OrgDestinazione $accA
Write-Host "$Modalita da $(Get-NomeAccount $accDa.Name) a $(Get-NomeAccount $accA.Name) (organizzazione $($orgA.Name))"

# --- Scelta delle sessioni ------------------------------------------------------------------------------------
$schede = @(Get-Schede $accDa | Sort-Object UltimaAttivita -Descending)
if ($Sessioni.Count) { $scelte = @($schede | Where-Object { $Sessioni -contains $_.Id }) }
else { $scelte = @($schede | Out-GridView -Title "Sessioni da $($Modalita.ToLower()) (Ctrl/Maiusc per sceglierne piu' di una)" -PassThru) }
if ($scelte.Count -eq 0) { Write-Host "Nessuna sessione scelta."; return }

# --- Conferma, chiusura dell'app, controllo sessioni da terminale ----------------------------------------------
$chiusa = $false
if (-not $Prova) {
    $ok = Read-Host "$Modalita $($scelte.Count) sessioni: l'app desktop verra' chiusa. Procedere? [S/N]"
    if ($ok -notmatch '^[sS]') { Write-Host "Annullato."; return }
    $chiusa = Close-App
    # controllo dopo la chiusura dell'app, cosi' i suoi processi figli non vengono contati
    $cli = Get-ProcessiCli
    if ($cli.Count -gt 0) {
        Write-Warning "Ci sono $($cli.Count) processi Claude Code da terminale aperti: se uno lavora su una sessione scelta, va chiuso prima di riprenderla con l'altro account."
        $ok = Read-Host "Continuare comunque? [S/N]"
        if ($ok -notmatch '^[sS]') { Write-Host "Annullato (app non riaperta)."; return }
    }
}

# --- Esecuzione -------------------------------------------------------------------------------------------------
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$log = @()
foreach ($s in $scelte) {
    $dest = Join-Path $orgA.FullName ([IO.Path]::GetFileName($s.File))
    $esiste = @(Get-ChildItem $accA.FullName -Recurse -Filter ([IO.Path]::GetFileName($s.File))).Count -gt 0
    $bk = Join-Path $backup ("$stamp\" + $s.File.Substring($radice.Length).TrimStart('\'))
    if ($Prova) { Write-Host "[prova] $Modalita '$($s.Titolo)'$(if ($esiste) { ' (gia'' presente nella destinazione)' })"; continue }
    $creata = ""
    if (-not $esiste) { Write-Scheda $s.File $dest; $creata = $dest }
    $bkFatto = ""
    if ($Modalita -eq 'Sposta') {
        New-Item -ItemType Directory -Force (Split-Path $bk -Parent) | Out-Null
        Move-Item $s.File $bk                                                          # mai cancellata: va in backup
        $bkFatto = $bk
    }
    $log += [pscustomobject]@{ Data = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Azione = $Modalita; Titolo = $s.Titolo; Id = $s.Id
                               Da = (Get-NomeAccount $accDa.Name); A = (Get-NomeAccount $accA.Name)
                               Origine = $s.File; Destinazione = $creata; Backup = $bkFatto }
    Write-Host "$Modalita fatto: $($s.Titolo)$(if ($esiste) { ' (scheda gia'' presente nella destinazione, non riscritta)' })"
}
if ($log.Count) {
    New-Item -ItemType Directory -Force $Registri | Out-Null
    $f = Join-Path $Registri "sposta_$stamp.csv"
    $log | Export-Csv $f -Delimiter ';' -NoTypeInformation -Encoding UTF8
    Write-Host "Registro: $f  (annullare con -Ripristina `"$f`")"
}
if (($Riavvia -or $chiusa) -and -not $Prova) { Start-App }
#>

# =============================================================================================================
# 2026-10-26 v1.2 - Update-Lato / Apply-Filtro (pannelli indipendenti, nessun colore), sostituiti dalla v1.3:
<#
# Carica le sessioni di un lato; "Anche nell'altro" = la stessa sessione ha una scheda anche nell'account opposto
function Update-Lato([string]$k) {
    $acc = Get-AccLato $k; $alt = Get-AccLato (Get-Opposto $k)
    if (-not $acc) { $Lati[$k].Tutte = @(); Apply-Filtro $k; return }
    $idAltro = @{}
    if ($alt -and $alt.Name -ne $acc.Name) { foreach ($x in @(Get-Schede $alt)) { $idAltro[$x.Id] = $true } }
    $Lati[$k].Tutte = @(Get-Schede $acc | Sort-Object UltimaAttivita -Descending | ForEach-Object {
        $_ | Add-Member -NotePropertyName UltimaTesto -NotePropertyValue $(if ($_.UltimaAttivita) { $_.UltimaAttivita.ToString('dd/MM/yyyy HH:mm') } else { '' }) -PassThru |
             Add-Member -NotePropertyName Altro -NotePropertyValue $(if ($idAltro.ContainsKey($_.Id)) { 'si' } else { '' }) -PassThru
    })
    Apply-Filtro $k
}
function Update-Tutto { Update-Lato 'L'; Update-Lato 'R'; Update-Stato }
function Apply-Filtro([string]$k) {
    $q = $Lati[$k].tb.Text.Trim()
    $v = @($Lati[$k].Tutte | Where-Object {
        ($ui.chArchiviate.IsChecked -or -not $_.Archiviata) -and (-not $q -or "$($_.Titolo) $($_.Cartella)" -like "*$q*")
    })
    $Lati[$k].dg.ItemsSource = $v
    $Lati[$k].tx.Text = "$($v.Count) sessioni mostrate su $(@($Lati[$k].Tutte).Count), $($Lati[$k].dg.SelectedItems.Count) selezionate"
}

#>

# =============================================================================================================
# 2026-10-26 v1.6 - blocco di avvio sostituito dalla v1.7 (console sempre visibile, rilancio solo se non STA):
<#
# --- v1.4: avvio da tasto destro "Esegui con PowerShell" ----------------------------------------------------
# 1) Errori: senza questo la finestra di PowerShell si chiude subito e non si legge nulla. Tutto il resto dello script
#    e' al livello principale: un errore bloccante arriva qui, lo mostra e aspetta Invio.
trap {
    Write-Host ""
    Write-Host "ERRORE: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray
    Read-Host "Premere Invio per chiudere"
    exit 1
}
# 2) La finestra WPF richiede un thread STA (PowerShell 5.1 e' STA di default, PowerShell 7 no): se serve, lo script si
#    rilancia da solo con -STA e criteri Bypass limitati a quel processo (nessuna modifica permanente al PC).
if (-not ($Da -or $A -or $Sessioni.Count -or $Ripristina -or $NoGui) -and
    [Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    $exe = (Get-Process -Id $PID).Path
    & $exe -STA -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath
    exit $LASTEXITCODE
}
#>

# =============================================================================================================
# 2026-11-26 v1.8/v1.9 - gestori dei due pulsanti manuali (Sincronizza archiviate, Sincronizza alla piu' recente), sostituiti dalla v1.10:
<#
# v1.8: archiviazione allineata tra i due account mostrati (archiviata in uno = archiviata in entrambi)
$ui.btSincro.Add_Click({
    $aL = Get-AccLato 'L'; $aR = Get-AccLato 'R'
    if (-not $aL -or -not $aR -or $aL.Name -eq $aR.Name) { [void][Windows.MessageBox]::Show("Scegliere due account diversi.", "Sposta sessioni"); return }
    try {
        if ($ui.chProva.IsChecked) {
            [void](Invoke-SincArchiviate $aL $aR $true)
            Write-Log "(anteprima: nessuna modifica; togliere 'Solo anteprima' per eseguire)"
            return
        }
        $n = @(Get-DaArchiviare $aL $aR).Count
        if ($n -eq 0) { Write-Log "Archiviazione gia' allineata: nessuna scheda da modificare."; return }
        if ([Windows.MessageBox]::Show("Archiviare $n schede per allinearle all'altro account.`n`nL'app desktop di Claude verra' chiusa. Procedere?", "Sposta sessioni", 'YesNo', 'Question') -ne 'Yes') { return }
        [void](Close-App)
        $f = Invoke-SincArchiviate $aL $aR $false
        if ($f) { Write-Log "Per annullare: 'Ripristina...' e scegliere $([IO.Path]::GetFileName($f))" }
        if ($ui.chRiapri.IsChecked) { Start-App }
    } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Fill-Account; Update-Tutto
})
# v1.9: schede allineate sulla piu' recente (le sessioni presenti in entrambi gli account hanno la stessa data e lo stesso titolo)
$ui.btRecenti.Add_Click({
    $aL = Get-AccLato 'L'; $aR = Get-AccLato 'R'
    if (-not $aL -or -not $aR -or $aL.Name -eq $aR.Name) { [void][Windows.MessageBox]::Show("Scegliere due account diversi.", "Sposta sessioni"); return }
    try {
        if ($ui.chProva.IsChecked) {
            [void](Invoke-SincRecenti $aL $aR $true)
            Write-Log "(anteprima: nessuna modifica; togliere 'Solo anteprima' per eseguire)"
            return
        }
        $n = @(Get-DaAggiornare $aL $aR).Count
        if ($n -eq 0) { Write-Log "Schede gia' allineate sulla piu' recente: nessuna da modificare."; return }
        if ([Windows.MessageBox]::Show("Aggiornare $n schede con i dati della scheda piu' recente dell'altro account.`n`nL'app desktop di Claude verra' chiusa. Procedere?", "Sposta sessioni", 'YesNo', 'Question') -ne 'Yes') { return }
        [void](Close-App)
        $f = Invoke-SincRecenti $aL $aR $false
        if ($f) { Write-Log "Per annullare: 'Ripristina...' e scegliere $([IO.Path]::GetFileName($f))" }
        if ($ui.chRiapri.IsChecked) { Start-App }
    } catch { Write-Log "ERRORE: $($_.Exception.Message)" }
    Fill-Account; Update-Tutto
})
#>
