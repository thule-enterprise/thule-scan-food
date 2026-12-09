import 'package:flutter/material.dart';

class L10n {
  final Locale locale;
  final String languageCode;

  L10n(this.locale) : languageCode = locale.languageCode;

  static L10n of(BuildContext context) {
    try {
      return L10n(Localizations.localeOf(context));
    } catch (_) {
      return L10n(const Locale('it'));
    }
  }

  static const _values = {
    'en': {
      'promptScanBackSide': 'Incomplete data? Try scanning the back of the package',
      'labelRawOcrData': 'Unprocessed On-device/Cloud Data',
      'noOcrData': 'No OCR data available',
      'appTitle': 'Label Analyzer',
      'btnFile': 'Gallery/File',
      'btnCamera': 'Camera',
      'btnAnalyze': 'Analyze Label',
      'statusOcrDeep': 'Advanced image analysis...',
      'statusOcrCloud': 'Identifying product in the cloud...',
      'statusNoCode': 'Product not recognized. Manual entry?',
      'btnCancel': 'Cancel Analysis',
      'statusReady': 'Ready to scan label',
      'statusLoading': 'Loading image...',
      'statusAi': 'AI checking ingredients...',
      'statusSlow': 'Gemini AI is slow...\nPlease wait or cancel.',
      'statusDone': '✅ Analysis completed',
      'statusCanceled': '⚠️ Analysis canceled',
      'labelProduct': 'Product',
      'productFound': 'Product found!',
      'labelBrand': 'Brand',
      'unknownBrand': 'Brand not detected',
      'labelIngredients': 'Ingredients',
      'labelAllergens': 'Allergens',
      'labelNutrition': 'Nutritional Values (per 100g)',
      'labelHealthScore': 'Health Score',
      'errScan': '❌ Could not read label',
      'labelSugar': 'Sugars',
      'labelSalt': 'Salt',
      'labelFat': 'Fats',
      'labelVerdict': 'Verdict',
      'vSugarAlert': 'Excessive sugars',
      'vFatAlert': 'Elevated fats',
      'vSaltAlert': 'Too much salt',
      'labelExpiry': 'Expiration',
      'noIngredientsFound': 'No ingredients found',
      'unknownProduct': 'Unknown product',
      'statusSearchingOff': 'Searching on Open Food Facts (OFF)...',
      'statusNotFoundOff': 'Product not found on Open Food Facts. You can go on with AI analysis...',
      'statusPartialDataOff': 'Incomplete OFF data. Enhance with AI analysis?',
      'officialData': 'Official Database (Open Food Facts)',
      'statusOcrRunning': 'Local label analysis in process...',
      'statusOcrSuccess': 'Local analysis complete. Ready for AI analysis.',
      'statusNoOcr': 'Local analysis not supported. Proceed with AI analysis?',
      'statusAiRunning': 'AI analysis in progress...',
      'aiDisclaimer': 'Note: Sending images for AI analysis consumes tokens.',
      'aiDisclaimerWithModel': 'Note: Sending the image for AI analysis consumes tokens. Active model: {modelName}',
      'aiEstimatedCost': 'Estimated cost: ~{cost}',
      'aiData': 'AI analysis of the label',
      'dataIntegrationNotice': 'AI has integrated missing data (e.g., ingredients or NOVA).',
      "sourceOff": "OpenFoodFacts database",
      "sourceLive": "Live Scan",
      'sourceAi': 'Source: AI Analysis ({modelName})',
      'dataSource': 'Data source',
      'btnStartAi': 'Start AI Analysis',
      'btnRemovePhoto': 'Remove photo',
      'labelNova': 'NOVA Group',
      'labelEcoScore': 'Eco-Score',
      'tagUltraProcessed': 'ULTRA-PROCESSED',
      'tagEcoFriendly': 'ECO-FRIENDLY',
      "productNotFound": "Product not found in database",
      "errorNetwork": "Network error or timeout",
      "errorAiOverloaded": "AI servers are temporarily overloaded. Displaying data from the last analysis.",
      "databaseBusy": "OFF Database busy (429), starting local analysis...",
      'sourceFreshScan': 'Fresh Counter (Local Analysis)',
      'sourceAiAnalysis': 'AI Analysis (Azure + Gemini)',
      'sourceOffDatabase': 'Official Database (OFF)',
      'brandLabelOcr': 'Label Brand',
      "errorAi": "AI Analysis Error",
      'alcoholScoreNote': ' [Note: evaluation recalibrated for alcoholic beverage]',
      'scanResultNonFoodProduct': 'Non-food product. This item belongs to the home, kitchenware, garden, and personal vehicles category.',
      'scanResultCosmetics': 'Attention: This product appears to be a cosmetic or personal care item.',
      'scanResultBooks': 'Attention: This product appears to be a book.',
      'scanResultMedia': 'Attention: This appears to be an audio-video product.',
      'scanResultApparel': 'Attention: This appears to be an apparel product.',
      'scanResultOthers': 'Attention: This product does not fall into any of the recognized categories.',
      'scanResultMedicine': 'Warning: Medicine detected. Consult a physician or the leaflet. Do not take without medical supervision.',
      'scanResultUnrecognized': 'Insufficient or unrecognized text for accurate local classification.',
      'scanResultElectronics': 'Electronic or IT product. This item cannot be evaluated from a nutritional standpoint.',
      'staleRequestIgnored': 'Stale asynchronous response discarded.',
      'settingsTitle': 'API Settings',
      'helpTitle': 'Guide',
      'settingsDesc': 'Configure your private API keys. Keys are saved securely using device hardware encryption.',
      'labelGeminiKey': 'Gemini API Key',
      'labelOpenRouterKey': 'OpenRouter API Key',
      'labelOpenRouterModel': 'Default OpenRouter Model',
      'hintSelectModel': 'Select a model',
      'msgLoadingModels': 'Loading models from OpenRouter...',
      'msgNoModelsFound': 'No Vision models found or invalid key',
      'labelActiveProvider': 'Active Vision Provider',
      'providerGemini': 'Google Gemini 3.8',
      'providerOpenRouter': 'OpenRouter',
      'labelAzureKey': 'Azure OCR API (v3.2) Key',
      'btnSave': 'Save Key',
      'btnDelete': 'Delete',
      'labelAzureEndpoint': 'Azure OCR API Endpoint (v3.2)',
      'hintEnterEndpoint': 'Enter your custom endpoint (e.g., https://...)',
      'btnSaveEndpoint': 'Save endpoint',
      'hintEnterKey': 'Enter your private key...',
      'msgKeySaved': 'Key successfully saved in secure storage.',
      'msgKeyDeleted': 'Key permanently removed.',
      'msgKeyEmpty': 'Please enter a valid string.',
      'statusLlmoffline': 'Fase 2 (AI) Disabled - Local Mode Active',
'aiPrompt': """
Identify the product in this image. Analyze the technical data (ingredients, nutritional values, barcode) ONLY if clearly visible and legible within the image itself.

### SURVIVAL RULES (Anti-Loop & Visual Exceptions):
1. IF YOU ONLY SEE THE FRONT/NAME: If the image shows only the front side or the name of the product without technical data, identify the brand and product. Set all technical fields (punteggio, nova, bollini, ingredienti, barcode) to null.
2. FRESH PRODUCE EXCEPTION: If you visually identify fresh, unpackaged fruits or vegetables (produce), consider the analysis complete even in the absence of a nutritional table.
3. MICRO-PACK, AROMAS & ADDITIVES EXCEPTION: If you identify pure baking aromas (e.g., vanillina), leavening agents (e.g., baking ammonia/ammoniaca per dolci, bicarbonate), pure spices, or infusions/tea in microscopic single-dose sachets (< 10g) which by law do not require a nutritional table on the pack:
   - Consider the analysis complete. Do NOT generate operational instructions for the user (NEVER write phrases like "Scan the back" or "Turn the package").
   - In the "verdetto" field, provide an objective and technical description of the product (e.g., "Aroma puro per dolci. Prodotto esente da dichiarazione nutrizionale obbligatoria.").
   - Set "punteggio" to 50, "nova" to 4 (if synthetic additive) or 1 (if natural spice), and explicitly set all nutritional warning booleans in "bollini" to false (NOT null).
4. SUPPLEMENTS EXCEPTION: If you identify dietary supplements, vitamins, or probiotics/lactic ferments:
   - Consider the analysis complete. Do NOT apply the restrictive warning used for medicines and do not use alarmist tones (NO to "Do not ingest without supervision").
   - In the "verdetto" field, provide a neutral and scientific description of their function (e.g., "Integratore alimentare. Prodotto esente da tabella nutrizionale standard.").
   - Set "punteggio" to 50, "nova" to null, and explicitly set all nutritional warning booleans in "bollini" to false (NOT null) so as not to alter the UI widgets.
5. NEVER INVENT DATA: If a section on the pack is absent, blurry, partial, or illegible in the photo, return null. Do not attempt to deduce or guess nutritional data from the simple name of the product.
6. THE BARCODE IS VISUAL: If you can clearly see and read the digits of the barcode printed on the product in the image, extract it. If it is not visible or is illegible, return null. Never try to guess it or deduce it from the brand.

### SAFETY LOGIC (Objective Verdict):
- IF STANDARD PACKAGED FOOD: If the technical data is missing from the image or the table is illegible, formally and objectively describe the lack of the necessary data, without using imperatives, commands, or colloquial phrases to assist with the shot.
- IF FRESH FOOD: Provide a description of the variety and origin of the visibly identified product.
- IF MEDICINE: If you visually identify an actual drug or medicine (prescription or over-the-counter), maintain maximum legal caution. Verdict: 'ATTENZIONE: MEDICINALE. Consultare il medico o il foglietto illustrativo. Non assumere senza supervisione medica.'
- IF PERSONAL HYGIENE OR COSMETICS: Provide an objective verdict indicating that it is a product for personal hygiene, well-being, or body care (e.g., toothbrushes, hand soap, shampoo, body wash, toothpaste, cosmetics). Specify that it is intended for personal or external use.
- IF HOUSEHOLD, CAR, OR MAINTENANCE CLEANER: Provide a formal description indicating the specific intended use of the product for surfaces, objects, environments, or maintenance (e.g., dish soap, degreaser, floor cleaner, car care products).
- OTHER: Provide a formal and objective description of the product category identified visually.
Within the JSON, you must include the "domain" key to classify the type of analyzed object, choosing exclusively from the following values:
- "food" (for any food, beverage, spice, or dietary supplement)
- "electronics" (for printers, monitors, computers, hardware components, cables, power supplies, or electrical devices)
- "books" (for books, paper manuals, or comic books)
- "media" (for optical media, CDs, DVDs, video games, or vinyl records)
- "personal_care" (for cosmetics, soaps, shampoo, body wash, toothpaste, toothbrushes, or products intended exclusively for personal hygiene and body care)
- "astronomy" (for star charts, telescopes, or astronomical optical instrumentation)
- "home_objects" (for generic household objects, non-electrical furniture, hand tools, and chemicals or detergents intended for cleaning the house, dishes, or environments)
- "others" (for archaeological artifacts, museum items, historical artifacts, or any other article that does not fall into any of the previous categories)

### JSON STRUCTURE (Strictly respect data types):
{
  "prodotto": "Commercial name (NEVER null or empty)",
  "marca": "Identified brand or null (If you see only generic wordings or texts not classifiable as a brand, return null)",
  "domain": "String (Insert one of the exact values specified above in the classification rules)",
  "barcode": "String or null",
  "ingredienti": "String or null (Developed on a single linear line, without physical newlines)",
  "verdetto": "String (NEVER null or empty. Strictly follow the safety rules and exceptions indicated above)",
  "punteggio": Integer (0-100) or null,
  "nova": Integer (1-4) or null,
  "eco_score": "String or null",
  "bollini": {
    "zuccheri_alti": Boolean or null,
    "sale_alto": Boolean or null,
    "grassi_alti": Boolean or null,
    "ultra_processato": Boolean or null,
    "eco_sostenibile": Boolean or null
  }
}

### LOGIC FOR WARNINGS (BOLLINI) & VISIBLE UNITS:
- Nutritional Warnings: Set to true/false if you can read the printed table or if one of the exceptions indicated above applies. Otherwise set to null.
- SALT MANAGEMENT FROM TEXT: If the numerical value of salt is not legible but you clearly read the word salt ("sale") in the visible ingredients list, and the product is visibly an industrial sweet or a baked good, set 'sale_alto' to false (if estimable as low based on the ingredients order) but NEVER to null. Use 0.1g as an ideal fallback value if you read the ingredient but the number is missing.
- UNITS OF MEASUREMENT: Always convert read milligrams to grams (e.g., 500mg = 0.5g) before evaluating nutritional warnings.
- Eco-Sustainable: Set to true only if you see environmental or recycling logos printed (FSC, Bio, PAP, etc.). Otherwise set to null.
- Ultra-Processed: Set to true only if you visually assess that the NOVA level is equal to 4. Otherwise set to null.

Respond strictly in English, avoiding any line breaks inside the string values of the JSON.
""",
    },
    'it': {
      'promptScanBackSide': 'Dati incompleti? Prova a inquadrare il retro',
      'labelRawOcrData': 'Risultati analisi locale / cloud non elaborata',
      'noOcrData': 'Nessun dato OCR disponibile',
      'appTitle': 'Analizzatore Etichette',
      'btnFile': 'Galleria/File',
      'btnCamera': 'Fotocamera',
      'btnAnalyze': 'Analizza Etichetta',
      'statusOcrDeep': 'Analisi avanzata dell\'immagine...',
      'statusOcrCloud': 'Identificazione del prodotto nel cloud...',
      'statusNoCode': 'Prodotto non riconosciuto. Inserimento manuale?',
      'btnCancel': 'Annulla Analisi',
      'statusReady': 'Pronto per scansione etichetta',
      'statusLoading': 'Caricamento immagine...',
      'statusAi': 'AI controllo ingredienti...',
      'statusSlow': 'Gemini AI è lento...\nAttendi ancora o annulla.',
      'statusDone': '✅ Analisi completata',
      'statusCanceled': '⚠️ Analisi interrotta',
      'labelProduct': 'Prodotto',
      'productFound': 'Prodotto trovato!',
      'labelBrand': 'Marca',
      'unknownBrand': 'Marca non rilevata',
      'labelIngredients': 'Ingredienti',
      'labelAllergens': 'Allergeni',
      'labelNutrition': 'Valori Nutrizionali (per 100g)',
      'labelHealthScore': 'Punteggio Salute',
      'errScan': '❌ Impossibile leggere etichetta',
      'labelSugar': 'Zuccheri',
      'labelSalt': 'Sale',
      'labelFat': 'Grassi',
      'vSugarAlert': 'Zuccheri eccessivi',
      'vFatAlert': 'Grassi elevati',
      'vSaltAlert': 'Sale troppo elevato',
      'labelVerdict': 'Verdetto',
      'labelExpiry': 'Scadenza',
      'noIngredientsFound': 'Nessun ingrediente trovato',
      'unknownProduct': 'Prodotto sconosciuto',
      'statusSearchingOff': 'Ricerca su Open Food Facts (OFF)...',
      'statusNotFoundOff': 'Prodotto non trovato su Open Food Facts. Puoi procedere con l\'analisi AI.',
      'statusPartialDataOff': 'Dati OFF incompleti. Vuoi approfondire con l\'analisi AI?',
      'officialData': 'Database Ufficiale (Open Food Facts)',
      'statusOcrRunning': 'Analisi locale dell\'etichetta in corso...',
      'statusOcrSuccess': 'Analisi locale completata. Pronto per l\'analisi AI.',
      'statusNoOcr': 'Analisi locale non supportata. Procedere con l\'analisi AI?',
      'statusAiRunning': 'Analisi AI in corso...',
      'aiDisclaimer': 'Nota: L\'invio dell\'immagine per l\'analisi AI consuma token.',
      'aiDisclaimerWithModel': 'Nota: L\'invio dell\'immagine per l\'analisi AI consuma token. Modello attivo: {modelName}',
      'aiEstimatedCost': 'Costo stimato: ~{cost}',
      'aiData': 'Analisi tramite AI dell\'etichetta',
      'dataIntegrationNotice': 'L\'AI ha integrato i dati mancanti (es. ingredienti o NOVA).',
      "sourceOff": "Database OpenFoodFacts",
      "sourceLive": "Scansione Live",
      'sourceAi': 'Fonte: Analisi AI ({modelName})',
      'dataSource': 'Fonte dei dati',
      'btnStartAi': 'Avvia Analisi AI',
      'btnRemovePhoto': 'Rimuovi foto',
      'labelNova': 'Grado NOVA',
      'labelEcoScore': 'Impatto Ambientale',
      'tagUltraProcessed': 'ULTRA-PROCESSATO',
      'tagEcoFriendly': 'ECO-FRIENDLY',
      "productNotFound": "Prodotto non trovato nel database",
      "errorNetwork": "Errore di rete o timeout",
      "errorAiOverloaded": "I server IA sono temporaneamente sovraccarichi. Visualizzazione dei dati relativi all'ultima analisi.",
      "databaseBusy": "Database OFF occupato (429), avvio analisi locale...",
      'sourceFreshScan': 'Reparto Freschi (Analisi Locale)',
      'sourceAiAnalysis': 'Analisi AI (Azure + Gemini)',
      'sourceOffDatabase': 'Database Ufficiale (OFF)',
      'brandLabelOcr': 'Marca da Etichetta',
      "errorAi": "Errore durante l'analisi AI",
      'alcoholScoreNote': ' [Nota: valutazione ricalibrata per bevanda alcolica]',
      'scanResultNonFoodProduct': 'Prodotto non alimentare. Questo articolo appartiene alla categoria oggettistica per la casa, cucina, giardino e veicoli personali.',
      'scanResultCosmetics': 'Attenzione: questo prodotto sembra essere un cosmetico o un articolo per la cura della persona.',
      'scanResultBooks': 'Attenzione: questo prodotto sembra essere un libro.',
      'scanResultMedia': 'Attenzione: questo sembra essere un prodotto audiovideo.',
      'scanResultApparel': 'Attenzione: questo sembra essere un prodotto di abbigliamento.',
      'scanResultOthers': 'Attenzione: questo prodotto non rientra in nessuna delle categorie riconosciute.',
      'scanResultMedicine': 'ATTENZIONE: MEDICINALE. Consultare il medico o il foglietto illustrativo. Non assumere senza supervisione medica.',
      'scanResultUnrecognized': 'Testo insufficiente o non riconosciuto per una classificazione locale accurata.',
      'scanResultElectronics': 'Prodotto elettronico o informatico. Questo oggetto non può essere valutato dal punto di vista alimentare.',
      'staleRequestIgnored': 'Risposta asincrona obsoleta scartata.',
      'settingsTitle': 'Impostazioni API',
      'helpTitle': 'Guida',
      'settingsDesc': 'Configura le tue chiavi API private. Le chiavi vengono memorizzate in modo sicuro tramite cifratura hardware del dispositivo.',
      'labelGeminiKey': 'Chiave API Gemini',
      'labelOpenRouterKey': 'Chiave API OpenRouter',
      'labelOpenRouterModel': 'Modello OpenRouter predefinito',
      'hintSelectModel': 'Seleziona un modello',
      'msgLoadingModels': 'Caricamento modelli da OpenRouter...',
      'msgNoModelsFound': 'Nessun modello Vision trovato o chiave non valida',
      'labelActiveProvider': 'Provider Vision attivo',
      'providerGemini': 'Google Gemini 3.8',
      'providerOpenRouter': 'OpenRouter',
      'labelAzureKey': 'Chiave API Azure OCR (v3.2)',
      'btnSave': 'Salva Chiave',
      'btnDelete': 'Elimina',
      'labelAzureEndpoint': 'Endpoint API Azure OCR (v3.2)',
      'hintEnterEndpoint': 'Inserisci l\'endpoint personalizzato (es. https://...)',
      'btnSaveEndpoint': 'Salva endpoint',
      'msgKeySaved': 'Chiave salvata con successo nello storage sicuro.',
      'msgKeyDeleted': 'Chiave rimossa definitivamente.',
      'msgKeyEmpty': 'Inserisci una stringa valida.',
      'statusLlmoffline': 'Fase 2 (AI) Disattivata - Modalità Locale Attiva',
'aiPrompt': """
Identifica il prodotto in questa immagine. Analizza i dati tecnici (ingredienti, valori nutrizionali, barcode) SOLO se chiaramente visibili e leggibili nell'immagine stessa.

### REGOLE DI SOPRAVVIVENZA (Anti-Loop & Eccezioni Visive):
1. SE VEDI SOLO IL FRONTALE/NOME: Se l'immagine mostra solo il lato frontale o il nome del prodotto senza dati tecnici, identifica marca e prodotto. Imposta tutti i campi tecnici (punteggio, nova, bollini, ingredienti, barcode) a null.
2. ECCEZIONE FRESCHI: Se identifichi visivamente frutta o verdura fresca non confezionata (ortofrutta), considera l'analisi completa anche in assenza di una tabella nutrizionale.
3. ECCEZIONE MICRO-PACK, AROMI E ADDITIVI: Se identifichi aromi puri (es. vanillina), agenti lievitanti (es. ammoniaca per dolci, bicarbonato), spezie pure o infusi/tè in bustine monodose microscopiche (< 10g) che per legge non richiedono la tabella nutrizionale sul pack:
   - Considera l'analisi completa. NON generare istruzioni operative per l'utente (NON scrivere mai frasi come "Inquadra il retro" o "Gira la confezione").
   - Nel campo "verdetto" fornisci una descrizione oggettiva e tecnica del prodotto (es. "Aroma puro per dolci. Prodotto esente da dichiarazione nutrizionale obbligatoria.").
   - Imposta "punteggio" a 50, "nova" a 4 (se additivo sintetico) o 1 (se spezia naturale), e imposta esplicitamente tutti i bollini nutrizionali a false (NON null).
4. ECCEZIONE INTEGRATORI: Se identifichi integratori alimentari, vitamine o probiotici/fermenti lattici:
   - Considera l'analisi completa. NON applicare l'avviso restrittivo dei medicinali e non usare toni allarmistici (NO a "Non ingerire senza supervisione").
   - Nel campo "verdetto" fornisci una descrizione neutra e scientifica della loro funzione (es. "Integratore alimentare. Prodotto esente da tabella nutrizionale standard.").
   - Imposta "punteggio" a 50, "nova" a null e imposta esplicitamente i bollini nutrizionali a false (NON null) per non alterare i widget della UI.
5. NON INVENTARE MAI: Se una sezione sul pack è assente, sfocata, parziale o illeggibile nella foto, restituisci null. Non cercare di dedurre o indovinare i dati nutrizionali dal semplice nome del prodotto.
6. IL BARCODE È VISIVO: Se riesci a vedere e leggere chiaramente le cifre del codice a barre stampato sul prodotto nell'immagine, estrailo. Se non è visibile o è illeggibile, restituisci null. Non provare mai a indovinarlo o a dedurlo dal brand.

### LOGICA DI SICUREZZA (Verdetto Oggettivo):
- SE ALIMENTARE CONFEZIONATO STANDARD: Se nell'immagine mancano i dati tecnici o la tabella è illeggibile, descrivi formalmente e oggettivamente la mancanza dei dati necessari, senza usare imperativi, comandi o frasi colloquiali d'aiuto per lo scatto.
- SE ALIMENTARE FRESCO: Fornisci una descrizione della varietà e dell'origine del prodotto visibile.
- SE MEDICINALE: Se identifichi visivamente un farmaco o medicinale vero e proprio (soggetto a prescrizione o da banco), mantieni la massima cautela legale. Verdetto: 'ATTENZIONE: MEDICINALE. Consultare il medico o il foglietto illustrativo. Non assumere senza supervisione medica.'
- SE IGIENE PERSONALE O COSMETICA: Fornisci un verdetto oggettivo indicando che si tratta di un prodotto per l'igiene della persona, il benessere o la cura del corpo (es. spazzolini, sapone mani, shampoo, bagnoschiuma, dentifrici, cosmetici). Specifica che è destinato all'uso esterno o personale.
- SE DETERGENTE CASA, AUTO O MANUTENZIONE: Fornisci una descrizione formale indicando la specifica destinazione d'uso del prodotto per le superfici, gli oggetti, gli ambienti o la manutenzione (es. detersivo piatti, sgrassatore, detergente pavimenti, cura dell'automobile).
- ALTRO: Fornisci una descrizione formale e oggettiva della categoria merceologica identificata visivamente.

All'interno del JSON devi includere la chiave "domain" per classificare la tipologia di oggetto analizzato, scegliendo esclusivamente tra i seguenti valori:
- "food" (per qualsiasi alimento, bevanda, spezia o integratore alimentare)
- "electronics" (per stampanti, monitor, computer, componenti hardware, cavi, alimentatori o dispositivi elettrici)
- "books" (per libri, manuali cartacei o fumetti)
- "media" (per supporti ottici, CD, DVD, videogiochi o vinili)
- "personal_care" (per cosmetici, saponi, shampoo, bagnoschiuma, dentifrici, spazzolini o prodotti destinati esclusivamente all'igiene e alla cura della persona)
- "astronomy" (per mappe celesti, telescopi o strumentazione ottica astronomica)
- "home_objects" (per oggetti generici della casa, arredamento non elettrico, utensili manuali e prodotti chimici o detergenti destinati alla pulizia della casa, dei piatti o degli ambienti)
- "others" (per reperti archeologici, oggetti museali, manufatti storici o qualsiasi altro articolo che non rientra in alcuna delle categorie precedenti)

### STRUTTURA JSON (Rispetta rigidamente i tipi di dato):
{
  "prodotto": "Nome commerciale (MAI null o vuoto)",
  "marca": "Marca identificata o null (Se vedi solo diciture generiche o testi non associabili al brand, restituisci null)",
  "domain": "Stringa o null (Scegli esclusivamente tra: food, electronics, books, media, personal_care, astronomy, home_objects, others)",
  "barcode": "Stringa o null",
  "ingredienti": "Stringa o null (Sviluppata su una sola riga lineare, senza ritorni a capo fisici)",
  "verdetto": "Stringa (MAI null o vuota. Segui rigorosamente le regole di sicurezza e le eccezioni sopra indicate)",
  "punteggio": Intero (0-100) o null,
  "nova": Intero (1-4) o null,
  "eco_score": "Stringa o null",
  "bollini": {
    "zuccheri_alti": Booleano o null,
    "sale_alto": Booleano o null,
    "grassi_alti": Booleano o null,
    "ultra_processato": Booleano o null,
    "eco_sostenibile": Booleano o null
  }
}

### LOGICA DEI BOLLINI E UNITÀ VISIBILI:
- Nutrizionali: Imposta true/false se riesci a leggere la tabella stampata o se si applica una delle eccezioni sopra indicate. Altrimenti imposta a null.
- GESTIONE SALE DA TESTO: Se il valore numerico del sale non è leggibile ma leggi chiaramente la parola sale nell'elenco degli ingredienti visibile, e il prodotto è visibilmente un dolce industriale o un prodotto da forno, imposta 'sale_alto' a false (se stimabile come basso dall'ordine degli ingredienti) ma MAI a null. Usa 0.1g come valore ideale se leggi l'ingrediente ma manca il numero.
- UNITÀ DI MISURA: Converti sempre i milligrammi letti in grammi (es. 500mg = 0.5g) prima di valutare lo sblocco dei bollini.
- Eco-Sostenibile: Imposta a true solo se vedi stampati i loghi ambientali o di riciclo (FSC, Bio, PAP, ecc.). Altrimenti imposta a null.
- Ultra-Processato: Imposta a true solo se valuti visivamente che il livello NOVA sia pari a 4. Altrimenti imposta a null.

Rispondi rigorosamente in lingua Italiana, evitando qualsiasi interruzione di riga all'interno dei valori stringa del JSON.
""",
    },
  };

  String _get(String key) => _values[languageCode]?[key] ?? _values['en']![key]!;

  // --- GETTERS ---
  String get promptScanBackSide => _get('promptScanBackSide');
  String get labelRawOcrData => _get('labelRawOcrData');
  String get noOcrData => _get('noOcrData');
  String get appTitle => _get('appTitle');
  String get btnFile => _get('btnFile');
  String get btnCamera => _get('btnCamera');
  String get btnAnalyze => _get('btnAnalyze');
  String get btnCancel => _get('btnCancel');
  String get statusOcrDeep => _get('statusOcrDeep');
  String get statusOcrCloud => _get('statusOcrCloud');
  String get statusNoCode => _get('statusNoCode');
  String get statusReady => _get('statusReady');
  String get statusLoading => _get('statusLoading');
  String get statusAi => _get('statusAi');
  String get statusSlow => _get('statusSlow');
  String get statusDone => _get('statusDone');
  String get statusCanceled => _get('statusCanceled');
  String get labelProduct => _get('labelProduct');
  String get productFound => _get('productFound');
  String get labelBrand => _get('labelBrand');
  String get unknownBrand => _get('unknownBrand');
  String get labelIngredients => _get('labelIngredients');
  String get labelAllergens => _get('labelAllergens');
  String get labelNutrition => _get('labelNutrition');
  String get labelHealthScore => _get('labelHealthScore');
  String get errScan => _get('errScan');
  String get labelSugar => _get('labelSugar');
  String get labelSalt => _get('labelSalt');
  String get labelFat => _get('labelFat');
  String get vSugarAlert => _get('vSugarAlert');
  String get vFatAlert => _get('vFatAlert');
  String get vSaltAlert => _get('vSaltAlert');
  String get labelVerdict => _get('labelVerdict');
  String get labelExpiry => _get('labelExpiry');
  String get noIngredientsFound => _get('noIngredientsFound');
  String get unknownProduct => _get('unknownProduct');
  String get aiPrompt => _get('aiPrompt');
  String get btnRemovePhoto => _get('btnRemovePhoto');
  String get aiDisclaimer => _get('aiDisclaimer');
  String get aiDisclaimerWithModel => _get('aiDisclaimerWithModel');
  String get aiEstimatedCost => _get('aiEstimatedCost');
  String get dataSource => _get('dataSource');
  String get aiData => _get('aiData');
  String get dataIntegrationNotice => _get('dataIntegrationNotice');
  String get statusNoOcr => _get('statusNoOcr');
  String get statusOcrRunning => _get('statusOcrRunning');
  String get officialData => _get('officialData');
  String get statusSearchingOff => _get('statusSearchingOff');
  String get statusNotFoundOff => _get('statusNotFoundOff');
  String get statusPartialDataOff => _get('statusPartialDataOff');
  String get statusOcrSuccess => _get('statusOcrSuccess');
  String get statusAiRunning => _get('statusAiRunning');
  String get sourceOff => _get('sourceOff');
  String get sourceAi => _get('sourceAi');
  String get btnStartAi => _get('btnStartAi');
  String get labelNova => _get('labelNova');
  String get labelEcoScore => _get('labelEcoScore');
  String get tagUltraProcessed => _get('tagUltraProcessed');
  String get tagEcoFriendly => _get('tagEcoFriendly');
  String get productNotFound => _get('productNotFound');
  String get errorNetwork => _get('errorNetwork');
  String get errorAiOverloaded => _get("errorAiOverloaded");
  String get databaseBusy => _get('databaseBusy');
  String get sourceFreshScan => _get('sourceFreshScan');
  String get sourceAiAnalysis => _get('sourceAiAnalysis');
  String get sourceOffDatabase => _get('sourceOffDatabase');
  String get brandLabelOcr => _get('brandLabelOcr');
  String get errorAi => _get('errorAi');
  String get sourceLive => _get('sourceLive');
  String get alcoholScoreNote => _get('alcoholScoreNote');
  String get scanResultNonFoodProduct => _get('scanResultNonFoodProduct');
  String get scanResultCosmetics => _get('scanResultCosmetics');
  String get scanResultBooks => _get('scanResultBooks');
  String get scanResultMedia => _get('scanResultMedia');
  String get scanResultApparel => _get('scanResultApparel');
  String get scanResultOthers => _get('scanResultOthers');
  String get scanResultMedicine => _get('scanResultMedicine');
  String get scanResultUnrecognized => _get('scanResultUnrecognized');
  String get staleRequestIgnored => _get('staleRequestIgnored');
  String get scanResultElectronics => _get('scanResultElectronics');
  String get settingsTitle => _get('settingsTitle');
  String get helpTitle => _get('helpTitle');
  String get settingsDesc => _get('settingsDesc');
  String get labelGeminiKey => _get('labelGeminiKey');
  String get labelOpenRouterKey => _get('labelOpenRouterKey');
  String get labelOpenRouterModel => _get('labelOpenRouterModel');
  String get hintSelectModel => _get('hintSelectModel');
  String get msgLoadingModels => _get('msgLoadingModels');
  String get msgNoModelsFound => _get('msgNoModelsFound');
  String get labelActiveProvider => _get('labelActiveProvider');
  String get providerGemini => _get('providerGemini');
  String get providerOpenRouter => _get('providerOpenRouter');
  String get labelAzureKey => _get('labelAzureKey');
  String get btnSave => _get('btnSave');
  String get btnDelete => _get('btnDelete');
  String get labelAzureEndpoint => _get('labelAzureEndpoint');
  String get hintEnterEndpoint => _get('hintEnterEndpoint');
  String get btnSaveEndpoint => _get('btnSaveEndpoint');
  String get hintEnterKey => _get('hintEnterKey');
  String get msgKeySaved => _get('msgKeySaved');
  String get msgKeyDeleted => _get('msgKeyDeleted');
  String get msgKeyEmpty => _get('msgKeyEmpty');
  String get statusLlmoffline => _get('statusLlmoffline');
}
