# 📖 Guida e Suggerimenti d'Uso

Benvenuto nella guida dell'applicazione. Qui trovi i consigli pratici e le spiegazioni dettagliate per ottenere i migliori risultati dalle scansioni e dalle analisi AI.

---

## ⚙️ Come Funziona l'Analisi: Fase 1 e Fase 2

L'applicazione utilizza una pipeline a due livelli per bilanciare immediatezza, riservatezza e accuratezza dei dati:

### 1. 🔍 Fase 1: Riconoscimento Istantaneo (OCR ed Euristiche)

L'app estrae prima di tutto il testo visibile nell'immagine sfruttando il motore OCR di sistema (ML Kit su mobile) oppure **Azure OCR** (se configurato nelle Impostazioni).

* **Cosa fa:** Rileva codici a barre, identifica la categoria del prodotto (alimentare, elettronica, libri, ecc.) ed estrae le informazioni chiave in frazioni di secondo.
* **Obiettivo:** Offrire un verdetto immediato senza costi aggiuntivi di elaborazione, integrando anche le informazioni e i dati aperti messi a disposizione dal database collaborativo di Open Food Facts (OFF).
* **Limiti:** L'euristica lavora esclusivamente sul testo letto dall'OCR. In presenza di riflessi, etichette consumate o inquadrature parziali, l'estrazione potrebbe risultare incompleta.

> **🌍 I Dati di Open Food Facts:** L'applicazione consulta il database aperto di Open Food Facts per arricchire l'analisi dei prodotti alimentari. Nel repository ufficiale del progetto sono disponibili tutti i dettagli sul funzionamento dell'integrazione, sui termini di utilizzo dei dati aperti e sulle modalità per contribuire o sostenere direttamente la community di Open Food Facts con una donazione.

### 2. 🤖 Fase 2: Analisi Avanzata AI (Visione Multimodale)

Se i dati di Fase 1 sono insufficienti o se desideri un'analisi approfondita, puoi avviare l'elaborazione tramite i modelli di Intelligenza Artificiale visiva (Gemini, Claude, GPT).

* **Cosa fa:** Il modello AI "vede" e comprende l'intera immagine: riconosce la forma dell'oggetto, interpreta tabelle complesse, deduce il contesto ed elimina gli errori d'interpretazione del testo.
* **Utilizzo e costi:** Poiché l'uso dei modelli AI avanzati comporta un consumo di token/API (con relativi costi o limiti di quota), l'analisi di Fase 2 viene eseguita su richiesta o come supporto intelligente, garantendo sempre il massimo controllo all'utente.

---

## 📸 Come Scattare una Foto Ottimale

Per garantire la massima precisione dell'OCR (riconoscimento del testo) e del modello AI:

* **Inquadratura retta:** Inquadra l'etichetta, la copertina o la tabella frontalmente, evitando angolazioni estreme.
* **Illuminazione uniforme:** Evita ombre forti o riflessi diretti su superfici lucide (come plastica o cellophane).
* **Fuoco nitido:** Assicurati che il testo del retro-confezione o del prodotto sia ben a fuoco prima di scattare.
* **Testi rilevanti:** Cerca di includere i dettagli principali (tabella nutrizionale, ingredienti, titolo, codice a barre) in una singola immagine.

> **💡 Suggerimento:** L'applicazione ridimensiona automaticamente le immagini per ottimizzare l'elaborazione, mantenendo inalterata la leggibilità dei testi. Se l'OCR di Fase 1 non rileva tutti i dati a causa di un riflesso, la Fase 2 saprà comunque riconoscere l'oggetto dal suo aspetto visivo.

---

## 💾 Salvataggio dei Dati e Proiezione Futura

L'applicazione offre la possibilità di salvare i risultati delle analisi all'interno di un database locale denominato `food_scanner.db`.

* **Comodità e Controllo Rapido:** Per garantire la massima immediatezza, l'attivazione o la disattivazione del salvataggio dei dati è gestita direttamente tramite uno **switch dedicato presente nella finestra principale** dell'app, a portata di mano per ogni esigenza.
* **Stato Attuale e Sviluppi Futuri:** Al momento i dati vengono registrati nel database in modo trasparente e non sono consultabili direttamente dall'interfaccia dell'app, ma richiedono l'uso di un programma esterno per la lettura. Questa struttura è pensata per raccogliere e preservare lo storico in vista di integrazioni avanzate nelle versioni future (come l'interazione con sistemi di automazione tipo **Home Assistant**).

---

## 🏷️ Categorie e Domini Rilevati

Il sistema di analisi riconosce automaticamente la tipologia di prodotto e applica le logiche di valutazione dedicate:

* **🥗 Food (Alimentari):** Analisi di tabelle nutrizionali, lista ingredienti, presenza di allergeni, classificazione NOVA e calcolo del punteggio di qualità.
* **📚 Books (Libri e Pubblicazioni):** Riconoscimento copertine, identificazione di titolo, autore, codice ISBN/EAN e sintesi dei contenuti.
* **💻 Electronics (Elettronica):** Identificazione di dispositivi, specifiche tecniche, componenti ed etichette di conformità.
* **🎮 Media (Film, Musica e Videogiochi):** Supporti fisici (DVD, Blu-ray, CD, vinili), dettagli dell'edizione e catalogazione.
* **🧴 Personal Care (Igiene e Cosmetici):** Riconoscimento INCI e componenti per la cura della persona.
* **🏠 Home Objects (Casa e Pulizia):** Detergenti, chimica domestica e indicazioni d'uso.

---

## 📊 Indici e Classificazioni Alimentari

### 🟢 Classificazione NOVA

Valuta il livello di trasformazione industriale degli alimenti:

* **NOVA 1:** Cibi non trasformati o minimamente trasformati (es. pasta secca mono-ingrediente, fiocchi d'avena, frutta).
* **NOVA 2:** Ingredienti culinari trasformati (es. oli, sale, zucchero).
* **NOVA 3:** Cibi trasformati (es. conserve con aggiunte, pane artigianale).
* **NOVA 4:** Prodotti ultra-processati (es. snack confezionati con additivi, aromi o emulsionanti).

### ⭐ Punteggio Complessivo (0-100)
Il punteggio viene calcolato bilanciando l'apporto nutrizionale (proteine, fibre, calcolo calorico) con la presenza di zuccheri, grassi saturi, sale e il grado di lavorazione.

---

## 🔑 Configurazione Chiave API Gemini

Per utilizzare il motore di analisi avanzato basato su Google Gemini, è necessaria una chiave API personale. Google mette a disposizione un **piano gratuito** senza costi di abbonamento.

### Come ottenere la chiave API:
1. Accedi a [Google AI Studio](https://aistudio.google.com/).
2. Effettua l'accesso con il tuo account Google.
3. Clicca sul pulsante **Get API key** e seleziona **Create API key**.
4. Copia la stringa alfanumerica generata (es. `AIzaSy...`).
5. Apri le **Impostazioni** dell'app, incolla la chiave nel campo **Chiave API Gemini** e salva.

> **⚠️ Nota sul piano gratuito:** Il piano *Free Tier* fornito da Google include una quota di richieste giornaliere e mensili ampiamente sufficiente per l'uso personale dell'applicazione. Tuttavia, in caso di traffico elevato sui server, l'elaborazione può richiedere anche parecchi minuti o ricevere un errore di sovraccarico.

---

## ❓ Risoluzione Problemi e Segnalazioni

Se l'analisi restituisce dati incompleti:
1. Riprova lo scatto assicurandoti di inquadrare bene la superficie con le informazioni principali.
2. Verifica che il prodotto rientri tra le categorie supportate.
3. Controlla che la chiave API sia inserita correttamente nelle Impostazioni.

Per segnalare anomalie o inviare feedback sul funzionamento:
* Visita la pagina di supporto o il [Repository GitHub](https://github.com/tuo-account/tuo-repo).
