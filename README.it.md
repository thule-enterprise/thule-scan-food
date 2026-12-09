# Thule Scan: Food

Un'applicazione multipiattaforma avanzata sviluppata in Flutter per l'analisi intelligente di etichette e prodotti, progettata per offrire verdetti rapidi e affidabili unendo euristiche locali e modelli visivi basati su intelligenza artificiale.

## 🚀 Panoramica e Scopo

Questo software fa parte di una suite più ampia di applicazioni orientate all'efficienza e alla trasparenza. L'obiettivo principale è analizzare rapidamente etichette e confezioni appartenenti al dominio alimentare e da dispensa, fornendo un responso immediato, strutturato e trasparente senza dipendere interamente da costose chiamate cloud o elaborazioni pesanti.

Il progetto nasce con una forte impronta multipiattaforma, garantendo un'esperienza fluida su dispositivi mobili Android e sistemi desktop (Windows e Linux).

## ⚙️ Architettura a Due Fasi

L'applicazione adotta una pipeline ibrida ed efficiente per bilanciare velocità e precisione:

* **Fase 1 (Motore Euristico Locale):**
Sfrutta un sistema basato su dizionari ortografici, la lettura diretta dei codici a barre (EAN/UPC) e regole di dominio per identificare istantaneamente il prodotto e gestire i contrassegni, prevenendo i falsi positivi, riducendo drasticamente i costi computazionali e azzerando i tempi di attesa per la classificazione di base.
* **Fase 2 (Vision Language Models - VLM):**
Interviene esclusivamente su richiesta dell'utente (tramite la pressione del tasto di Analisi AI) per analisi di profondità. Estrae ingredienti, marche, formati e dati nutrizionali complessi traducendoli in verdetti chiari e strutturati.

## 🤖 Provider AI e Flessibilità

Per la Fase 2, l'applicazione adotta un'architettura modulare e disaccoppiata:

* **Provider Supportati:** Attualmente l'app integra il supporto nativo per Google Gemini e per il gateway OpenRouter (per l'accesso a modelli come Claude di Anthropic, GPT di OpenAI e altri).
* **Prospettive Future:** L'architettura è predisposta per accogliere ulteriori provider e modelli in futuro, consentendo agli utenti di configurare liberamente le proprie chiavi API in base all'evoluzione tecnologica. I modelli consigliati sono mantenuti dinamicamente aggiornati nel repository.

## 🔌 Componenti Nativi, OCR e Divario Generazionale

L'app si adatta dinamicamente alle capacità del sistema operativo e della piattaforma in uso attraverso una serie di motori OCR dedicati:

- **Plugin Windows OCR (C++):** Sviluppato per l'integrazione nativa con le API di sistema desktop Windows (10/11). *Nota di trasparenza:* questo componente di basso livello è stato creato interamente da un sistema di intelligenza artificiale, a dimostrazione delle potenzialità dei moderni flussi di sviluppo assistito.
- **Divario Prestazionale dei Motori Locali:**
  - **Windows 10:** Il motore OCR nativo di sistema è ormai obsoleto e offre prestazioni limitate, risultando efficiente solo con etichette a testo semplice, lineare e ad alto contrasto.
  - **Windows 11 (API WinRT/UWP):** Offre un netto miglioramento rispetto alla versione precedente, gestendo layout strutturati con una buona affidabilità generale. *Nota tecnica:* il motore è fortemente ottimizzato per il testo orizzontale e mostra ancora limiti nella lettura di testi disposti verticalmente o su assi anomali (un aspetto che richiederà un lavoro algoritmico dedicato in futuro).
  - **Google ML Kit (Dispositivi Mobili):** Raggiunge un livello di eccellenza nettamente superiore, con capacità di riconoscimento avanzate che garantiscono un tasso di successo elevatissimo e prestazioni vicinissime a quelle dei motori cloud.
- **Provider OCR Cloud Opzionale (Azure OCR 3.2):** Servizio cloud di Microsoft attivabile su esplicita configurazione dell'utente come motore di scansione alternativo. Richiede la registrazione di un account e la sottoscrizione di un piano Microsoft, ma mette a disposizione un **piano gratuito (Free Tier)** i cui volumi mensili sono ampiamente sufficienti a coprire tutte le esigenze d'uso di un utente standard.


## 🌍 Integrazione con Open Food Facts (OFF)

Per i prodotti alimentari, l'applicazione sfrutta prioritariamente il codice a barre estratto per interrogare il database collaborativo di Open Food Facts (OFF) e valorizzare i dati aperti:

* Puoi scoprire di più sul loro progetto sul [sito ufficiale di Open Food Facts](https://it.openfoodfacts.org/).
* *Sostieni la community:* Poiché OFF vive grazie al lavoro di volontari e donazioni, se apprezzi questa integrazione ti invitiamo a effettuare una donazione a Open Food Facts.

## Modelli AI Vision consigliati (Opzionali)

L'applicazione adotta un approccio **local-first**: l'OCR locale deterministico e le euristiche basate sui dizionari gestiscono le etichette standard a costo zero e senza inviare dati a server esterni. Quando il prodotto non viene trovato nel database di Open Food Facts, l'app può fornire solo dati grezzi. A quel punto, un'analisi completa può essere condotta solo da un modello AI.

L'uso di modelli Vision/LLM tramite chiave API personale (ad esempio Google Gemini o OpenRouter) è del tutto facoltativo ed è pensato per immagini difficili, impaginazioni complesse o analisi più approfondite degli ingredienti.

Nella configurazione del provider API puoi scegliere il modello in base alle tue esigenze. Modelli diversi possono fornire risposte diverse in modo significativo per una serie di motivi. Di conseguenza, un modello può commettere errori nelle analisi, le quali non vanno considerate come certezze. I test hanno rivelato che le risposte migliori nelle analisi di prodotti alimentari arrivano da questi modelli:

* **Gemini 3.9 Flash** (o equivalenti su OpenRouter) offrono un'ottima lettura del testo e un buon riconoscimento strutturato degli ingredienti con bassa latenza e costi minimi. Quando funziona, il piano gratuito di utilizzo tramite le API di Google permette di ottenere eccellenti risultati.
* **Claude Sonnet 5.5** o **GPT-6 Astra Pro** (tramite OpenRouter) gestiscono meglio foto poco contrastate, superfici curve e tabelle nutrizionali dense. Tuttavia, il costo di **GPT-6 Astra Pro** è notevolmente più elevato.

> **Nota:** Nomi, disponibilità e tariffe dei modelli cambiano con frequenza. Verifica sempre gli identificativi aggiornati e i costi per token nella console del provider scelto prima di impostare un modello predefinito. L'app include una stima dei costi che è ancora molto sperimentale perciò una valutazione precisa va effettuata consultando i dati sui siti di Google Gemini e OpenRouter.

## 📄 Licenza

Questo progetto è rilasciato sotto **GNU General Public License v3.0 (GPLv3)**, con un permesso aggiuntivo ai sensi della **Sezione 7** che autorizza il collegamento, la combinazione e la distribuzione con **Google ML Kit** e le relative librerie runtime e modelli (che restano soggetti ai termini di licenza proprietari di Google). Consulta il file [LICENSE](LICENSE) per il testo completo della licenza e i termini dell'eccezione. Le dipendenze di terze parti e i dataset aperti mantengono le rispettive licenze.

## 📦 Struttura dei Repository e Dipendenze

L'ecosistema del software è suddiviso in repository distinti gestiti sotto la stessa organizzazione per garantire modularità e manutenibilità:

* **`thule-enterprise/shared-core`:** Il repository indipendente che racchiude il "cervello" condiviso della suite (i servizi OCR, la ricostruzione spaziale, i correttori ortografici JSON e il plugin nativo `windows_ocr_plugin` in C++).
* **`thule-enterprise/thule-scan-food`:** Il repository dell'applicazione principale che contiene l'interfaccia utente Flutter, la grafica e le logiche specifiche del dominio alimentare.

Nel file `pubspec.yaml` dell'applicazione, lo Shared Core viene richiamato come dipendenza (tramite percorso locale in fase di sviluppo o direttamente tramite Git in produzione):

```yaml
dependencies:
  shared_core:
    git:
      url: https://github.com/thule-enterprise/shared-core.git
      ref: main

  windows_ocr_plugin:
    git:
      url: https://github.com/thule-enterprise/shared-core.git
      ref: main
      path: windows_ocr_plugin

```

## 🛠️ Installazione e Compilazione (Sorgenti)

Se desideri compilare il codice sorgente o contribuire allo sviluppo, assicurati di avere installato l'SDK di Flutter e Dart.

### 🪟 Prerequisiti specifici per Windows (Plugin Nativo C++)
Poiché l'applicazione integra il componente nativo `windows_ocr_plugin` in C++ per l'interazione con le API di sistema, la compilazione su ambiente **Windows** richiede che la macchina di sviluppo disponga dei seguenti strumenti:
* **Visual Studio** (es. Community 2022 o versioni successive) con il carico di lavoro **"Sviluppo di applicazioni desktop con C++"** abilitato (questo installerà automaticamente il compilatore MSVC, CMake e Ninja necessari a Flutter per compilare il codice nativo del plugin).

Una volta soddisfatti i requisiti di sistema, procedi con i seguenti passaggi:

```bash
# Crea una cartella di lavoro comune ed entraci
mkdir thule-workspace && cd thule-workspace

# Clona il repository shared-core (mantenendo il nome cartella shared_core richiesto da pubspec.yaml)
git clone https://github.com/thule-enterprise/shared-core.git shared_core

# Clona il repository dell'applicazione accanto a shared_core
git clone https://github.com/thule-enterprise/thule-scan-food.git
cd thule-scan-food

# Recupera le dipendenze locali e remote
flutter pub get

# Avvia l'applicazione sulla piattaforma desiderata
flutter run
```

## 🎯 Contributi e Logiche di Dominio

Per le linee guida dettagliate sull'aggiunta o la modifica di euristiche, trigger di classificazione e matrici di contesto (es. marchi ombrello, prodotti alimentari, cosmetici, ecc.), fare riferimento al file `TRIGGERS.md`. Si ricorda che la correzione ortografica e la pulizia dei refusi prodotti dai motori OCR risiedono invece nel repository dello `shared-core` (file `LOCALIZATION.md`).


## 🛡️ Privacy, Telemetria e Gestione dei Dati

L'app **Thule Scan: Food** è progettata attorno ai principi di trasparenza, sovranità dei dati e assenza di tracciamento:

* **Zero Telemetria Proprietaria:** **Thule Enterprise** non raccoglie, non riceve e non memorizza alcun dato relativo alle installazioni dell'applicazione, alla frequenza d'uso o ai contenuti delle analisi e delle scansioni effettuate dagli utenti.
* **Elaborazione Locale Prioritaria:** L'analisi euristica, la correzione OCR e la ricerca tramite dizionari (Fase 1) avvengono interamente in locale sul dispositivo, senza alcuna trasmissione dati verso server proprietari.
* **Servizi Cloud di Terze Parti:** Nei casi in cui l'utente scelga liberamente di configurare ed attivare funzionalità cloud (motore Azure OCR per la Fase 1 o provider VLM come Google Gemini e OpenRouter per la Fase 2), la trasmissione delle immagini o dei testi avviene direttamente tra il dispositivo dell'utente e l'endpoint del provider selezionato tramite le chiavi API dell'utente. Per la gestione, la conservazione e la tutela dei dati inviati a tali servizi, si fa riferimento esclusivo alle rispettive note legali e informative sulla privacy dei singoli operatori:
  * [Informativa sulla Privacy di Google Cloud / Gemini](https://cloud.google.com/terms/cloud-privacy-notice)
  * [Informativa sulla Privacy di Microsoft Azure](https://privacy.microsoft.com/privacy-statement)
  * [Informativa sulla Privacy di OpenRouter](https://openrouter.ai/privacy)
