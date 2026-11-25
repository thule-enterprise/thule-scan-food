# Thule Client - Guida ai Trigger e alle Logiche di Dominio

Questo documento descrive l'architettura, la sintassi e le linee guida per la gestione dei file di dominio (es. `food_it.json`) utilizzati dalle applicazioni client della suite Thule per la classificazione autonoma di **Fase 1**.

> **Nota:** I file descritti in questo documento regolano le euristiche di classificazione e la logica di business dell'applicazione client. Per i dizionari dedicati alla pura correzione ortografica e pulizia dei refusi dell'OCR, fai riferimento al file `LOCALIZATION.md` nel repository `thule-shared-core`.

---

## 1. Architettura della Fase 1 (Motore Euristico)

Durante la Fase 1, l'applicazione analizza il testo estratto e normalizzato dall'OCR per determinare se il prodotto appartiene a uno specifico dominio merceologico (es. `food`, `books`, `personal_care`, `home_objects`).

La valutazione avviene tramite un **sistema a punteggio ponderato**:

1. Il testo viene confrontato con le parole chiave e le regole definite nel file JSON del dominio.
2. Ogni corrispondenza assegna un punteggio.
3. Se il punteggio totale supera la **soglia di decisione** (`threshold`), l'applicazione assegna il dominio al prodotto e completa la Fase 1 in locale senza interrogare il cloud.

---

## 2. Struttura dei File di Dominio (`assets/data/`)

I file seguono la nomenclatura `<dominio>_<lingua>.json` (es. `food_it.json`, `food_en.json`) e sono suddivisi in sezioni chiave:

```json
{
  "language": "it",
  "domain": "food",
  "domain_logic": { ... },
  "industrial_technical_triggers": { ... },
  "contextual_matrices": [ ... ]
}

```

---

## 3. Analisi delle Sezioni di Configurazione

### 3.1. Parametri di Soglia (`domain_logic.<dominio>`)

Definiscono il comportamento globale del motore euristico per quel dominio:

* **`threshold`**: Il punteggio minimo totale da raggiungere affinché il prodotto venga classificato con certezza in questo dominio (es. `50` per `food`).


* **`bias`**: Un punteggio di base opzionale applicato all'avvio dell'analisi.



```json
"domain_logic": {
  "food": {
    "threshold": 50,
    "bias": 25
  }
}

```

---

### 3.2. Trigger Diretti (`triggers`)

I trigger diretti sono parole chiave a **forte polarizzazione**. La loro sola presenza nel testo dell'etichetta garantisce l'assegnazione del relativo punteggio:

* **Punteggi elevati (50–85):** Termini inequivocabili come `"valori nutrizionali"` (+50), `"integratore alimentare"` (+85), `"gianduiotto"` (+55) o `"sale marino"` (+60).
* **Punteggi medi (20–40):** Termini descrittivi generali come `"zuccheri"` (+25), `"pasta"` (+30) o `"sale"` (+20).

```json
"triggers": {
  "valori nutrizionali": 50,
  "integratore alimentare": 85,
  "cioccolato": 40,
  "zuccheri": 25
}

```

---

### 3.3. Trigger Condizionali e Co-occorrenza (`conditional_triggers`)

Per evitare falsi positivi su parole ambigue, i **trigger condizionali** assegnano un bonus solo se il termine principale compare **assieme ad almeno una parola di riscontro** presente nell'array `ancillaries_or`:

```json
"conditional_triggers": {
  "grassi": {
    "bonus": 45,
    "ancillaries_or": ["saturi", "totali", "valori nutrizionali", "100g", "acidi"]
  },
  "cottura": {
    "bonus": 45,
    "ancillaries_or": ["conservare", "temperatura", "minuti"]
  }
}

```

> **Esempio:** La parola *"grassi"* isolata non attiva il bonus. Se l'OCR legge *"grassi saturi"* o *"grassi ... 100g"*, il sistema assegna un bonus di +45 punti al dominio `food`.

---

### 3.4. Regole di Contesto ed Eccezioni (`context_rules`)

Servono a gestire classificazioni complesse o sottocategorie con regole rigide ed elenchi di esclusione.

Un esempio è il controllo delle **bevande alcoliche**:

* **`primary`**: Parole chiave che identificano la bevanda (es. `"vino"`, `"birra"`, `"rum"`).
* **`ancillaries_or`**: Indicatori di gradazione (es. `"% vol"`, `"alc."`).
* **`ignore_if`**: Termini di esclusione che bloccano i falsi positivi (es. `"lievito di birra"`, `"aceto di vino"`, `"aroma rum"`, `"cioccolatini al"`).

```json
"context_rules": {
  "bevanda_alcolica": {
    "primary": ["vino", "birra", "rum", "liqueur"],
    "ancillaries_or": ["% vol", "alc."],
    "ignore_if": ["lievito di birra", "aceto di vino", "aroma rum"],
    "bonus": 80
  }
}

```

---

### 3.5. Indicatori Tecnici e Industriali (`industrial_technical_triggers`)

Contiene diciture tipiche dei processi industriali, del confezionamento o del settore agricolo/ortivo. Aiutano a intercettare semilavorati o alimenti con etichette essenziali:

```json
"industrial_technical_triggers": {
  "food_indicators": [
    "impanatura",
    "sali di fusione",
    "massa di cacao",
    "da consumarsi previa cottura"
  ]
}

```

---

### 3.6. Marchi Ombrello e Matrici Contestuali (`contextual_matrices`)

I marchi della Grande Distribuzione Organizzata (GDO) o i grandi marchi commerciali producono spesso articoli appartenenti a domini diversi (es. alimentari, igiene personale, pulizia casa).

Le **matrici contestuali** identificano il marchio e applicano un boost al dominio corretto analizzando il contesto:

```json
"contextual_matrices": [
  {
    "umbrella_brand": "SELEX",
    "boosts": [
      { "keywords": ["farina", "sale", "latte", "olio"], "target_domain": "food", "bonus": 50 },
      { "keywords": ["shampoo", "bagnoschiuma", "dischetti"], "target_domain": "personal_care", "bonus": 50 }
    ]
  }
]

```

---

### 3.7. Gestione Avanzata dei Marchi (`BrandsMaster`)

Il file `brands_master.json` gestisce il riconoscimento di marchi commerciali, brand industriali e marchi della GDO tramite un sistema di alias e sanzioni incrociate. Questo permette di identificare con precisione la categoria merceologica di appartenenza anche quando le etichette presentano descrizioni sintetiche o ambigue.

La struttura si divide in tre macro-categorie:

#### A. Marchi Specifici Alimentari (`hyper_specific_food`)

Raggruppa i brand dedicati esclusivamente o prevalentemente al settore alimentare.

* **Funzionamento:** Se viene rilevato il nome o uno degli alias associati, il sistema assegna direttamente un bonus al dominio principale (`base_food_boost`).


* **Esempio:**

```json
{
  "name": "Ferrero",
  "aliases": ["ferrero s.p.a.", "p.le p. ferrero"],
  "base_food_boost": 50,
}

```



#### B. Marchi con Esclusione e Dominio Dedicato (`hyper_specific_exclusions`)

Gestisce i brand che appartengono a settori **non alimentari** (es. cura della persona, elettronica, articoli per la casa, abbigliamento, editoria/libri).

* **Funzionamento:** Oltre ad assegnare un `boost` elevato verso il rispettivo `target_domain` (es. `personal_care`, `electronics`, `home_objects`, `apparel`, `books`), applicano una **penalità al dominio alimentare** (`food_penalty`). Questo meccanismo è cruciale per azzerare o stroncare sul nascere qualsiasi falso positivo che classificherebbe erroneamente un prodotto non edibile come "cibo".


* **Esempio (Cosmetici / Elettronica / Libri):**

```json
{
  "name": "Nivea",
  "aliases": ["nivea visage", "nivea body", "nivea q10", "nivea"],
  "target_domain": "personal_care",
  "boost": 50,
  "food_penalty": -30
}

```


```json
{
  "name": "Mondadori",
  "aliases": ["mondadori", "arnoldo mondadori editore", "mondadori electa"],
  "target_domain": "books",
  "boost": 60,
  "food_penalty": -50
}

```



#### C. Marchi Ombrello / GDO (`umbrella_brands`)

Rappresenta i marchi commerciali dei distributori su larga scala che offrono un catalogo estremamente eterogeneo (spaziando dai generi alimentari ai prodotti per la pulizia o la cura della persona).

* **Funzionamento:** Assegnano un punteggio neutro di base (`base_neutral_score`), lasciando poi alle singole keyword o alle matrici contestuali il compito di indirizzare il prodotto verso il dominio corretto senza distorsioni iniziali.


* **Esempio:**

```json
{
  "name": "Coop",
  "aliases": ["origine coop", "coop italia"],
  "base_neutral_score": 10
}

```

---

## 4. Guida per i Contributori: Come Aggiungere o Modificare i Trigger

Se desideri contribuire al miglioramento delle euristiche di Fase 1:

1. **Evita Punteggi Sproporzionati:** Non assegnare valori vicini o superiori alla `threshold` (es. 50+) a parole generiche che potrebbero comparire su altri prodotti (es. "fresco", "qualità", "confezione").
2. **Usa i Trigger Condizionali per i Termini Ambigui:** Se un termine può apparire in contesti differenti o generare falsi positivi, non affidarti a un trigger diretto, bensì inseriscilo in `conditional_triggers` associandolo a un elenco rigoroso di parole di riscontro obbligatorie (`ancillaries_or`).
3. **Rispetta la Specializzazione di `ignore_if`:** La sezione `ignore_if` è una regola di contesto avanzata (utilizzata ad esempio per escludere usi marginali o aromatizzanti nelle bevande alcoliche). Non va modificata o utilizzata per gestire falsi positivi generali, compito invece demandato ai trigger condizionali.
4. **Testa le Modifiche:** Prima di inviare una Pull Request, esegui la suite di test euristiche dell'app per verificare che i nuovi trigger non causino regressioni su altri prodotti.
