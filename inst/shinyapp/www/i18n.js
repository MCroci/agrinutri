/* agrinutri app: Italian interface. English stays in the R code; in Italian mode this script swaps the
   visible text (text nodes, placeholders, titles) through the dictionary below and restores it on return
   to English. Values sent to the server never change. Crop names come from agrinutri::crop_en2it
   (window.AG_CROPS, set in app.R). Plots drawn by R keep their English labels. */
(function () {
  "use strict";

  var IT = {
    // navigation and header
    "Toggle navigation": "Apri il menu",
    "Welcome": "Benvenuto",
    "N balance": "Bilancio N",
    "P & K balance": "Bilancio P e K",
    "Distribution plan": "Piano di distribuzione",
    "Precision N": "N di precisione",
    "Spatial balance": "Bilancio spaziale",
    "Farm": "Azienda",
    "About": "Info",
    "Research mode": "Modalità ricerca",

    // welcome
    "Transparent, balance-based N, P and K management": "Gestione di N, P e K trasparente, basata sul bilancio",
    "agrinutri computes field N, P and K doses from a predictive nutrient balance, splits them into organic and mineral applications, and -- when a Sentinel-2 scene or UAV multispectral raster is available -- redistributes the N target pixel-by-pixel while preserving the balance at the field scale.":
      "agrinutri calcola le dosi di N, P e K del campo con un bilancio previsionale dei nutrienti, le divide tra apporti organici e minerali e, quando è disponibile una scena Sentinel-2 o un raster multispettrale da drone, ridistribuisce l'obiettivo di N pixel per pixel mantenendo il bilancio alla scala del campo.",
    "Use the tabs above to move through the workflow, or start here:": "Usa le schede in alto per seguire il flusso di lavoro, oppure inizia da qui:",
    "New N balance": "Nuovo bilancio N",
    "Variable-rate + NNI": "Dose variabile + NNI",
    "What happens behind each button": "Cosa fa ciascun pulsante",
    "New N balance:": "Nuovo bilancio N:",
    "Distribution plan:": "Piano di distribuzione:",
    "Variable-rate + NNI:": "Dose variabile + NNI:",
    "enter the crop, expected yield and soil analysis, pick a previous crop and the organic-legacy pattern. Returns the field-scale N target and the full breakdown of the ten balance terms.":
      "inserisci coltura, resa attesa e analisi del suolo, scegli la coltura precedente e la storia degli apporti organici. Restituisce l'obiettivo di N del campo e il dettaglio dei dieci termini del bilancio.",
    "takes the N (and optionally P, K) target and splits it into pre-sowing organic + in-season mineral, enforcing the 170 kg N ha⁻¹ livestock N limit and the crop maximum dose.":
      "prende l'obiettivo di N (e, se vuoi, di P e K) e lo divide tra organico in pre-semina e minerale in copertura, rispettando il limite di 170 kg N ha⁻¹ da effluenti zootecnici e la dose massima della coltura.",
    "upload an NDVI / NDRE raster to get a pixel-level VRT map or run the GPR-based NNI pipeline on a Sentinel-2 L2A scene.":
      "carica un raster NDVI / NDRE per ottenere una mappa a dose variabile per pixel, oppure applica la procedura NNI basata su GPR a una scena Sentinel-2 L2A.",

    // N balance
    "Crop and field inputs": "Coltura e dati del campo",
    "Crop": "Coltura",
    "Expected yield (t ha⁻¹)": "Resa attesa (t ha⁻¹)",
    "Climate period": "Periodo climatico",
    "Soil analysis": "Analisi del suolo",
    "Sand (%)": "Sabbia (%)",
    "Clay (%)": "Argilla (%)",
    "N tot (g/kg)": "N totale (g/kg)",
    "SOM (%)": "Sostanza organica (%)",
    "O2 availability": "Disponibilità di O2",
    "Weather and history": "Meteo e storia del campo",
    "Winter rain (mm)": "Pioggia invernale (mm)",
    "Early-spring rain (mm)": "Pioggia di inizio primavera (mm)",
    "Previous crop": "Coltura precedente",
    "Current-yr organic": "Organico dell'anno",
    "Organic history": "Storia degli apporti organici",
    "Location": "Localizzazione",
    "Current-yr organic -- N delivered (kg N ha⁻¹)": "Organico dell'anno: N apportato (kg N ha⁻¹)",
    "Research overrides": "Parametri per la ricerca",
    "Override the default coefficients. Leave blank to use the bundled tables.": "Sostituisci i coefficienti predefiniti. Lascia vuoto per usare le tabelle incluse.",
    "A -- crop demand (kg N/ha)": "A: fabbisogno della coltura (kg N/ha)",
    "B1 -- mineralisation": "B1: mineralizzazione",
    "B2 -- ready-N": "B2: N prontamente disponibile",
    "Compute balance": "Calcola il bilancio",
    "1. Balance": "1. Bilancio",
    "2. Distribution plan": "2. Piano di distribuzione",
    "3. Precision / VRT": "3. Precisione / dose variabile",
    "Balance result": "Risultato del bilancio",
    "Waterfall from crop demand (A) to net mineral N to apply": "Dal fabbisogno della coltura (A) all'N minerale netto da apportare",
    "Each red segment adds to the N requirement; each green segment reduces it; the running total lands on the blue bar (Net N*). The dashed line is the maximum dose of the selected crop.":
      "Ogni segmento rosso aumenta il fabbisogno di N, ogni segmento verde lo riduce; il totale arriva alla barra blu (N* netto). La linea tratteggiata è la dose massima della coltura scelta.",
    "Dose against the limits": "Dose rispetto ai limiti",
    "Breakdown of every balance term": "Dettaglio di ogni termine del bilancio",
    "Emissions of the dose": "Emissioni della dose",
    "N2O, NH3 and the CO2 of urea and of fertiliser production for the mineral N, with the inventory factors of IPCC 2019 and EMEP/EEA 2023. In temperate zones the climate class is dry where annual rainfall is below potential evapotranspiration.":
      "N2O, NH3 e CO2 dell'urea e della produzione del concime per l'N minerale, con i fattori degli inventari IPCC 2019 ed EMEP/EEA 2023. Nelle zone temperate la classe climatica è secca dove la pioggia annua è inferiore all'evapotraspirazione potenziale.",
    "Mineral fertiliser (for the emissions)": "Fertilizzante minerale (per le emissioni)",
    "Urea": "Urea",
    "Ammonium nitrate": "Nitrato ammonico",
    "Calcium ammonium nitrate": "Nitrato ammonico calcareo",
    "Urea ammonium nitrate (UAN)": "Soluzione urea-nitrato ammonico (UAN)",
    "IPCC climate class": "Classe climatica IPCC",
    "Dry": "Secca",
    "Wet": "Umida",
    "Soil pH": "pH del suolo",
    "Irrigated (not drip)": "Irrigato (non a goccia)",
    "Dose": "Dose",
    "Balance dose (N*)": "Dose del bilancio (N*)",
    "Standard dose": "Dose standard",
    "of which N2O": "di cui N2O",
    "t CO2e (mineral N)": "t CO2e (N minerale)",
    "Download CSV": "Scarica CSV",
    "Download HTML report": "Scarica il report HTML",
    "Send N* to Distribution plan": "Invia N* al piano di distribuzione",
    "Raw N_balance() object": "Oggetto N_balance() completo",
    "Crop maximum dose": "Dose massima della coltura",
    "Within the maximum": "Entro il massimo",
    "MAS breaches": "Superamenti della MAS",
    "Strategy": "Strategia",
    "Net N* (kg N ha⁻¹)": "N* netto (kg N ha⁻¹)",
    "P2O5 to apply (kg ha⁻¹)": "P2O5 da apportare (kg ha⁻¹)",
    "K2O to apply (kg ha⁻¹)": "K2O da apportare (kg ha⁻¹)",
    "Plan alerts:": "Avvisi del piano:",
    "N target": "Obiettivo di N",
    "Date format: yyyy-mm-dd": "Formato data: aaaa-mm-gg",
    // tables and maps
    "Show": "Mostra", "entries": "righe", "Search:": "Cerca:", "Previous": "Precedente", "Next": "Successiva",
    "No data available in table": "Nessun dato nella tabella",
    "Aerial": "Foto aerea", "Zoom in": "Ingrandisci", "Zoom out": "Riduci", "Layers": "Livelli",

    // N balance select choices
    "Spring-summer crop <70 days": "Coltura primaverile-estiva <70 giorni",
    "Spring-summer crop 70-100 days": "Coltura primaverile-estiva 70-100 giorni",
    "Spring-summer crop 100-130 days": "Coltura primaverile-estiva 100-130 giorni",
    "Spring-summer crop >130 days": "Coltura primaverile-estiva >130 giorni",
    "Autumn-winter crop <150 days": "Coltura autunno-vernina <150 giorni",
    "Autumn-winter crop >150 days": "Coltura autunno-vernina >150 giorni",
    "Full cycle (forage)": "Ciclo intero (foraggere)",
    "Second harvest": "Secondo raccolto",
    "Normal": "Normale",
    "Fast (well drained)": "Rapida (ben drenato)",
    "Slow (poorly drained)": "Lenta (mal drenato)",
    "None": "Nessuno",
    "Maize stalks removed": "Stocchi di mais asportati",
    "Maize stalks buried": "Stocchi di mais interrati",
    "Winter cereals straw removal": "Paglia di cereali vernini asportata",
    "Winter cereals straw burial": "Paglia di cereali vernini interrata",
    "Alfalfa in good conditions": "Medicaio in buone condizioni",
    "Alfalfa thinned": "Medicaio diradato",
    "Short meadow or clover": "Prato di breve durata o trifoglio",
    "Leaf vegetables": "Ortaggi da foglia",
    "Tomato and other vegetables": "Pomodoro e altri ortaggi",
    "Maize": "Mais", "Wheat": "Frumento", "Barley": "Orzo", "Sorghum": "Sorgo", "Soybean": "Soia",
    "Sunflower": "Girasole", "Rapeseed": "Colza", "Rice": "Riso", "Potato": "Patata", "Sugar beet": "Barbabietola da zucchero",
    "Cattle slurry": "Liquame bovino",
    "Pig slurry or poultry manure": "Liquame suino o pollina",
    "Manures": "Letami",
    "1st cut": "1° taglio",
    "2nd cut or later": "2° taglio o successivi",
    "every year": "ogni anno",
    "every 2 years": "ogni 2 anni",
    "every 3 years": "ogni 3 anni",
    "occasional": "occasionale",
    "Plain adjacent to urbanized areas": "Pianura vicina ad aree urbanizzate",
    "Isolated plain": "Pianura isolata",
    "Hill or mountain": "Collina o montagna",

    // P & K
    "P balance": "Bilancio P",
    "Olsen P (ppm)": "P Olsen (ppm)",
    "Olsen unit": "Unità del P Olsen",
    "Compute P balance": "Calcola il bilancio P",
    "K balance": "Bilancio K",
    "Exchangeable K (ppm)": "K scambiabile (ppm)",
    "K unit": "Unità del K",
    "Compute K balance": "Calcola il bilancio K",
    "Send P* and K* to Distribution plan": "Invia P* e K* al piano di distribuzione",
    "Enrichment": "Arricchimento",
    "Maintenance": "Mantenimento",
    "Reduction": "Riduzione",

    // plan
    "Plan inputs": "Dati del piano",
    "Organic application": "Apporto organico",
    "Organic fertiliser": "Fertilizzante organico",
    "Dairy cattle slurry": "Liquame di bovine da latte",
    "Beef cattle slurry": "Liquame di bovini da carne",
    "Pig slurry": "Liquame suino",
    "Cattle manure": "Letame bovino",
    "Mixed composted amendment": "Ammendante compostato misto",
    "Whole digestate (biomass / cattle effluent)": "Digestato tal quale (biomasse / effluenti bovini)",
    "Quantity (t/m³ ha⁻¹)": "Quantità (t/m³ ha⁻¹)",
    "Application year": "Anno di distribuzione",
    "Application epoch": "Epoca di distribuzione",
    "Pre-sowing": "Pre-semina",
    "Pre-sowing + cover": "Pre-semina + copertura",
    "Side-dress": "Copertura",
    "Side-dress stage 1": "Copertura, 1° intervento",
    "Side-dress stage 2": "Copertura, 2° intervento",
    "Distribution technique": "Tecnica di distribuzione",
    "High efficiency": "Alta efficienza",
    "Medium efficiency": "Media efficienza",
    "Low efficiency": "Bassa efficienza",
    "Mineral application": "Apporto minerale",
    "Mineral fertiliser": "Fertilizzante minerale",
    "Quantity (q ha⁻¹)": "Quantità (q ha⁻¹)",
    "Enforce the 170 kg N ha⁻¹ livestock N limit": "Applica il limite di 170 kg N ha⁻¹ da effluenti zootecnici",
    "Build plan": "Crea il piano",
    "Fertilisation plan": "Piano di concimazione",
    "Split vs. target and limits": "Ripartizione rispetto a obiettivo e limiti",
    "Application rows": "Interventi",
    "Download plan CSV": "Scarica il piano (CSV)",

    // precision: strips
    "Strip prescription (machine width)": "Prescrizione a strisce (larghezza macchina)",
    "Variable-rate N (NDVI / NDRE)": "N a dose variabile (NDVI / NDRE)",
    "NNI (empirical, VI-based)": "NNI (empirico, da indice di vegetazione)",
    "NNI (S2 L2A, GPR)": "NNI (S2 L2A, GPR)",
    "Strip builder inputs": "Dati per le strisce",
    "Generate machine-width strips along an A-B line inside a farm plot and assign a dose per strip. Output is ready to be exported in any tractor-monitor format.":
      "Genera strisce larghe quanto la macchina lungo una linea A-B dentro un appezzamento e assegna una dose a ogni striscia. Il risultato si esporta in qualsiasi formato per monitor del trattore.",
    "My field (upload its boundary)": "Il mio campo (carica il confine)",
    "Field boundary (polygon)": "Confine del campo (poligono)",
    "GeoJSON, GeoPackage or KML; for a Shapefile select the .shp, .shx, .dbf and .prj together. The first polygon is used.":
      "GeoJSON, GeoPackage o KML; per uno Shapefile seleziona insieme .shp, .shx, .dbf e .prj. Viene usato il primo poligono.",
    "Choose a .geojson, .gpkg or .kml file, or the .shp together with its .shx, .dbf and .prj.":
      "Scegli un file .geojson, .gpkg o .kml, oppure lo .shp insieme a .shx, .dbf e .prj.",
    "The file could not be read as a vector layer.": "Il file non si legge come strato vettoriale.",
    "The file has no polygon.": "Il file non contiene poligoni.",
    "The file has no coordinate reference system (add the .prj).": "Il file non ha un sistema di riferimento (aggiungi il .prj).",
    "Machine width (m)": "Larghezza della macchina (m)",
    "Cell length (m, 0 = continuous)": "Lunghezza della cella (m, 0 = continua)",
    "A-B angle (deg, NA = auto)": "Angolo A-B (gradi, NA = automatico)",
    "A-B line source": "Origine della linea A-B",
    "Longest side (auto)": "Lato più lungo (automatico)",
    "Click on the map": "Clic sulla mappa",
    "A-B LINESTRING (GeoJSON)": "LINESTRING A-B (GeoJSON)",
    "Browse...": "Sfoglia...",
    "No file selected": "Nessun file selezionato",
    "Click once for A, again for B. Click a third time to reset.": "Un clic per A, un altro per B. Il terzo clic azzera.",
    "Reset A-B points": "Azzera i punti A-B",
    "Variability method": "Metodo di variabilità",
    "Uniform (baseline)": "Uniforme (riferimento)",
    "VI calibration curve": "Curva di calibrazione dell'indice",
    "NNI zones": "Zone NNI",
    "VI quantile classes": "Classi di quantili dell'indice",
    "N target (kg/ha)": "Obiettivo di N (kg/ha)",
    "min dose": "dose minima",
    "max dose": "dose massima",
    "VI low anchor": "Indice: estremo basso",
    "VI high anchor": "Indice: estremo alto",
    "Load demo NDVI raster": "Carica il raster NDVI di esempio",
    "deficient threshold": "soglia di carenza",
    "excessive threshold": "soglia di eccesso",
    "Load demo NNI raster": "Carica il raster NNI di esempio",
    "Rescale to preserve field-mean dose": "Riscala per mantenere la dose media del campo",
    "Build strips": "Crea le strisce",
    "Prescription strips": "Strisce di prescrizione",
    "Dose summary": "Riepilogo delle dosi",
    "strips": "strisce",
    "total ha": "ha totali",
    "mean dose (kg/ha)": "dose media (kg/ha)",
    "total kg N": "kg N totali",
    "plots": "parcelle",
    "Download prescription": "Scarica la prescrizione",
    "Download bundle (.zip)": "Scarica il pacchetto (.zip)",

    // precision: VRT
    "VRT inputs": "Dati per la dose variabile",
    "Normalised 0-1 VI raster (GeoTIFF)": "Raster dell'indice normalizzato 0-1 (GeoTIFF)",
    "Load synthetic demo NDVI": "Carica l'NDVI sintetico di esempio",
    "Redistribution method": "Metodo di ridistribuzione",
    "Calibration curve (linear)": "Curva di calibrazione (lineare)",
    "Calibration curve (quadratic)": "Curva di calibrazione (quadratica)",
    "N target (kg N/ha)": "Obiettivo di N (kg N/ha)",
    "min N": "N minimo",
    "max N": "N massimo",
    "Use N* from N balance tab": "Usa l'N* della scheda Bilancio N",
    "NDVI_ref (SI = 1)": "NDVI_ref (SI = 1)",
    "Crop maximum dose override (kg N/ha)": "Dose massima della coltura, valore alternativo (kg N/ha)",
    "Compute VRT prescription": "Calcola la prescrizione a dose variabile",
    "VRT prescription map": "Mappa di prescrizione a dose variabile",
    "Rate distribution": "Distribuzione delle dosi",
    "Download prescription (GeoTIFF)": "Scarica la prescrizione (GeoTIFF)",
    "min": "minimo", "max": "massimo", "mean": "media",

    // precision: empirical NNI
    "VI -> NNI (no GPR)": "Indice -> NNI (senza GPR)",
    "Derive an NNI map directly from one vegetation index using a published linear regression. No GPR models or model-directory path required. Suggested when you only have a single-index raster (NDRE / NDVI / CIred-edge).":
      "Ricava una mappa NNI direttamente da un indice di vegetazione con una regressione lineare pubblicata. Non servono modelli GPR né la cartella dei modelli. Consigliato quando hai un raster con un solo indice (NDRE / NDVI / CIred-edge).",
    "VI raster (GeoTIFF)": "Raster dell'indice (GeoTIFF)",
    "Load synthetic demo (NDRE)": "Carica l'esempio sintetico (NDRE)",
    "Vegetation index": "Indice di vegetazione",
    "wheat": "frumento", "maize": "mais",
    "Override regression coefficients": "Sostituisci i coefficienti della regressione",
    "If you have locally calibrated slope / intercept values, override the defaults here.": "Se hai pendenza e intercetta calibrate localmente, inseriscile qui al posto dei valori predefiniti.",
    "slope": "pendenza",
    "intercept": "intercetta",
    "Compute NNI (empirical)": "Calcola l'NNI (empirico)",
    "NNI map and zones": "Mappa NNI e zone",
    "mean NNI": "NNI medio",

    // precision: Sentinel-2 NNI
    "Sentinel-2 -> NNI": "Sentinel-2 -> NNI",
    "Sentinel-2 image": "Immagine Sentinel-2",
    "Find it online (Sentinel-2 L2A)": "Cercala online (Sentinel-2 L2A)",
    "Example scene (field F02, 29 Jul 2025)": "Scena di esempio (campo F02, 29 lug 2025)",
    "Example scene ready (F02, 29 July 2025).": "Scena di esempio pronta (F02, 29 luglio 2025).",
    "Upload a 10-band GeoTIFF": "Carica un GeoTIFF a 10 bande",
    "Field": "Campo",
    "Field boundary (GeoJSON)": "Confine del campo (GeoJSON)",
    "Period": "Periodo",
    "to": "a",
    "Find scenes": "Cerca le scene",
    "Pick a row (clear field, right crop stage) and download it.": "Scegli una riga (campo sereno, fase colturale giusta) e scaricala.",
    "Download selected scene": "Scarica la scena scelta",
    "Download the clearest scene": "Scarica la scena più serena",
    "No image selected yet.": "Nessuna immagine scelta.",
    "Bundled GPR models detected.": "Modelli GPR inclusi trovati.",
    "The 8 PROSAIL-trained models shipped with the package will be used.": "Verranno usati gli 8 modelli addestrati con PROSAIL inclusi nel pacchetto.",
    "Calibration caveat.": "Attenzione alla calibrazione.",
    "Defaults for alpha_leaf and k (N:Chl) usually introduce": "I valori predefiniti di alpha_leaf e k (N:Chl) introducono di solito",
    "15-30 % bias": "un errore sistematico del 15-30 %",
    "in operational NNI. A minimal local recalibration dataset is 30-50 plot-level samples of biomass and total N across the target growing season.":
      "nell'NNI operativo. Per ricalibrare localmente servono almeno 30-50 campioni per parcella di biomassa e N totale nella stagione di interesse.",
    "term": "termine", "sign": "segno", "value": "valore",
    "Only scenes with the field clear (at least 90 %)": "Solo scene con il campo sereno (almeno 90 %)",
    "No scene in this period.": "Nessuna scena in questo periodo.",
    "Clear field %": "Campo sereno %",
    "Tile cloud %": "Nubi sulla tile %",
    "Date": "Data",
    "S2 L2A 10-band GeoTIFF": "GeoTIFF S2 L2A a 10 bande",
    "Path to GPR models directory (leave empty to use bundled models)": "Cartella dei modelli GPR (lascia vuoto per usare quelli inclusi)",
    "Canopy-N path": "Via di stima dell'N della chioma",
    "CNC_Cprot (protein, direct)": "CNC_Cprot (proteine, diretta)",
    "CNC_Cab (chlorophyll * k)": "CNC_Cab (clorofilla * k)",
    "Parameter overrides": "Parametri alternativi",
    "Leave blank to use the crop defaults from crop_params_NNI().": "Lascia vuoto per usare i valori della coltura di crop_params_NNI().",
    "NNI deficient threshold": "Soglia NNI di carenza",
    "NNI excessive threshold": "Soglia NNI di eccesso",
    "Run NNI pipeline": "Calcola l'NNI",
    "Distribution of NNI values": "Distribuzione dei valori di NNI",
    "Area fraction per agronomic zone": "Quota di superficie per zona agronomica",
    "date": "data",
    "tile cloud (%)": "nubi sulla tile (%)",
    "field clear (%)": "campo sereno (%)",

    // spatial
    "Spatial N balance": "Bilancio N spaziale",
    "Apply N_balance() pixel-by-pixel to a stack of soil rasters (Ntot, SOM, Clay, Sand, CN). The Cremonesi field ships with the package as a 12-ha demo.":
      "Applica N_balance() pixel per pixel a una serie di raster del suolo (Ntot, SOM, argilla, sabbia, C/N). Il campo Cremonesi è incluso nel pacchetto come esempio di 12 ha.",
    "Soil stack source": "Origine dei raster del suolo",
    "Bundled Cremonesi demo": "Esempio Cremonesi incluso",
    "Upload GeoTIFFs": "Carica i GeoTIFF",
    "TN (%) GeoTIFF": "N totale (%) GeoTIFF",
    "SOM (%) GeoTIFF": "Sostanza organica (%) GeoTIFF",
    "Clay (%) GeoTIFF": "Argilla (%) GeoTIFF",
    "Sand (%) GeoTIFF": "Sabbia (%) GeoTIFF",
    "CN ratio GeoTIFF": "Rapporto C/N GeoTIFF",
    "Compute spatial balance": "Calcola il bilancio spaziale",
    "Field-level N to apply": "N da apportare a livello di campo",
    "Within-field distribution": "Distribuzione dentro il campo",
    "Download N map (GeoTIFF)": "Scarica la mappa di N (GeoTIFF)",

    // farm
    "Upload a GeoJSON where each feature is a field.": "Carica un GeoJSON in cui ogni elemento è un campo.",
    "Each feature needs the columns required by": "Ogni elemento deve avere le colonne richieste da",
    "(crop, soil analysis, organic history).": "(coltura, analisi del suolo, storia degli apporti organici).",
    "Data source": "Origine dei dati",
    "Example: CERZOO farm (32.1 ha, 8 fields)": "Esempio: azienda CERZOO (32,1 ha, 8 campi)",
    "Upload your GeoJSON / Shapefile": "Carica il tuo GeoJSON / Shapefile",
    "GeoJSON file": "File GeoJSON",
    "Compute also P2O5 balance (needs olsen_value column)": "Calcola anche il bilancio P2O5 (serve la colonna olsen_value)",
    "Compute also K2O balance (needs k_value column)": "Calcola anche il bilancio K2O (serve la colonna k_value)",
    "Compute farm balance": "Calcola il bilancio aziendale",
    "Download enriched GeoJSON": "Scarica il GeoJSON arricchito",
    "Download summary CSV": "Scarica il riepilogo (CSV)",
    "Prescription map export for on-board monitors": "Esportazione della mappa di prescrizione per i monitor di bordo",
    "Write the N_target layer in the format accepted by the target tractor monitor. Select one or more and click Download: the result is a zip of the chosen formats.":
      "Scrive lo strato N_target nel formato accettato dal monitor del trattore. Scegline uno o più e premi Scarica: ottieni uno zip con i formati scelti.",
    "Shapefile (universal)": "Shapefile (universale)",
    "ISOXML product": "Prodotto ISOXML",
    "ISOXML unit": "Unità ISOXML",
    "ISOXML task name": "Nome del task ISOXML",
    "Download prescription bundle (.zip)": "Scarica il pacchetto di prescrizione (.zip)",
    "Plot map": "Mappa degli appezzamenti",
    "N* distribution across plots": "Distribuzione di N* tra gli appezzamenti",
    "Summary table": "Tabella di riepilogo",

    // about
    "About agrinutri": "Informazioni su agrinutri",
    "agrinutri is an open-source R package that implements balance-based and sensor-based nitrogen fertilisation planning. This web interface exposes the core functionality of the package through interactive forms and visualisations.":
      "agrinutri è un pacchetto R open source per pianificare la concimazione azotata con il bilancio e con i sensori. Questa interfaccia web offre le funzioni principali del pacchetto con moduli e grafici interattivi.",
    "Reference parameterisation:": "Parametri di riferimento:",
    "Emilia-Romagna coefficient tables (default; replaceable with agrinutri_tables()).": "tabelle dei coefficienti dell'Emilia-Romagna (predefinite; sostituibili con agrinutri_tables()).",
    "Source code and documentation:": "Codice sorgente e documentazione:",
    "Licence:": "Licenza:",
    "Two working modes": "Due modalità di lavoro",
    "Agronomist view (default):": "Vista agronomo (predefinita):",
    "clean forms, realtime checks of the crop maximum and livestock N constraints, single-click export of the fertilisation plan. Designed for extension services and on-farm consulting.":
      "moduli essenziali, controllo immediato della dose massima della coltura e del limite dell'N da effluenti, esportazione del piano di concimazione con un clic. Pensata per l'assistenza tecnica e la consulenza in azienda.",
    "Research view:": "Vista ricerca:",
    "all modules expose additional parameters (coefficient overrides, intermediate balance terms, debug logs) marked with the dashed gold border. Toggle the \"Research mode\" switch at the top-right.":
      "tutti i moduli mostrano parametri aggiuntivi (coefficienti alternativi, termini intermedi del bilancio, log di controllo) con il bordo tratteggiato dorato. Attivala con l'interruttore \"Modalità ricerca\" in alto a destra.",
    "Report an issue": "Segnala un problema",
    "Source on GitHub": "Codice su GitHub",

    // notifications and progress messages
    "Research mode enabled -- additional parameters and intermediate outputs are now visible.": "Modalità ricerca attiva: ora vedi i parametri aggiuntivi e i risultati intermedi.",
    "'sf' required.": "Serve il pacchetto 'sf'.",
    "Building plan...": "Creo il piano...",
    "Choose a Sentinel-2 image first.": "Scegli prima un'immagine Sentinel-2.",
    "Compute an N balance first (and push N* to plan).": "Calcola prima un bilancio N (e invia N* al piano).",
    "Compute at least one balance first.": "Calcola prima almeno un bilancio.",
    "Computing N balance...": "Calcolo il bilancio N...",
    "Computing VRT...": "Calcolo la dose variabile...",
    "Demo NDRE raster loaded.": "Raster NDRE di esempio caricato.",
    "Demo NDVI raster loaded.": "Raster NDVI di esempio caricato.",
    "Demo NNI raster loaded.": "Raster NNI di esempio caricato.",
    "Install 'terra' to run the NNI pipeline.": "Installa 'terra' per calcolare l'NNI.",
    "N target sent to Distribution plan tab.": "Obiettivo di N inviato al piano di distribuzione.",
    "No input layer available.": "Nessuno strato di input disponibile.",
    "No soil stack available.": "Nessun raster del suolo disponibile.",
    "P* and K* sent to Distribution plan tab.": "P* e K* inviati al piano di distribuzione.",
    "Running S2 -> NNI pipeline...": "Calcolo S2 -> NNI...",
    "Running per-plot balance...": "Calcolo il bilancio per appezzamento...",
    "Running spatial balance...": "Calcolo il bilancio spaziale...",
    "Searching Sentinel-2 scenes...": "Cerco le scene Sentinel-2...",
    "Select at least one format.": "Scegli almeno un formato.",
    "Select at least one output format.": "Scegli almeno un formato di uscita."
  };

  // texts that carry numbers or names: [pattern, replacement]
  var RULES = [
    [/^agrinutri v(\S+) -- build (\S+)\.$/, "agrinutri v$1, versione del $2."],
    [/^Example farm: (F\d+.*)$/, "Azienda di esempio: $1"],
    [/^deficient \((.+) ha\)$/, "carente ($1 ha)"],
    [/^optimal \((.+) ha\)$/, "ottimale ($1 ha)"],
    [/^excessive \((.+) ha\)$/, "eccessivo ($1 ha)"],
    [/^slope \((.+)\)$/, "pendenza ($1)"],
    [/^Downloading the scene of (.+)\.\.\.$/, "Scarico la scena del $1..."],
    [/^Scene of (.+) downloaded and ready\.$/, "Scena del $1 scaricata e pronta."],
    [/^Showing (\d+) to (\d+) of (\d+) entries$/, "Righe da $1 a $2 di $3"],
    [/^Download the scene of (.+)$/, "Scarica la scena del $1"],
    [/^Field loaded: (.+) \((.+) ha\), used in every tab\.$/, "Campo caricato: $1 ($2 ha), usato in tutte le schede."],
    [/^Download failed:(.*)$/, "Download non riuscito:$1"],
    [/^Search failed:(.*)$/, "Ricerca non riuscita:$1"]
  ];

  var crops = window.AG_CROPS || {};
  var lang = "en";
  var orig = new WeakMap();               // node -> English text
  var mine = new WeakMap();               // node -> Italian text written by this script
  var missing = window.__agMissing = {};  // untranslated texts seen in Italian mode (for maintenance)

  function tr(s) {
    var key = s.trim().replace(/\s+/g, " ");
    if (!key || !/[A-Za-z]{2}/.test(key)) return null;
    var t = IT[key] || crops[key];
    if (!t) for (var i = 0; i < RULES.length && !t; i++) if (RULES[i][0].test(key)) t = key.replace(RULES[i][0], RULES[i][1]);
    if (!t) { missing[key] = 1; return null; }
    var lead = s.match(/^\s*/)[0], tail = s.match(/\s*$/)[0];
    return lead + t + tail;
  }

  function doText(n) {
    if (orig.has(n)) return;
    var t = tr(n.nodeValue);
    if (t !== null && t !== n.nodeValue) { orig.set(n, n.nodeValue); mine.set(n, t); n.nodeValue = t; }
  }

  function doAttr(el, a) {
    var key = "data-ag-en-" + a, v = el.getAttribute(a);
    if (!v || el.hasAttribute(key)) return;
    var t = tr(v);
    if (t !== null) { el.setAttribute(key, v); el.setAttribute(a, t); }
  }

  function walk(root) {
    if (root.nodeType === 3) { if (root.parentElement && !root.parentElement.closest("select,.ag-lang")) doText(root); return; }
    if (root.nodeType !== 1 || /^(SCRIPT|STYLE|TEXTAREA|PRE|CODE|SELECT|OPTION)$/.test(root.tagName)) return;
    var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
      acceptNode: function (n) {
        var p = n.parentElement;
        return p && !p.closest("script,style,textarea,pre,code,select,.ag-lang") ? 1 : 2;
      }
    });
    var n; while ((n = w.nextNode())) doText(n);
    var els = root.querySelectorAll ? root.querySelectorAll("[placeholder],[title]") : [];
    for (var i = 0; i < els.length; i++) { doAttr(els[i], "placeholder"); doAttr(els[i], "title"); }
  }

  function restore() {
    var w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT), n;
    while ((n = w.nextNode())) if (orig.has(n)) { n.nodeValue = orig.get(n); orig.delete(n); }
    ["placeholder", "title"].forEach(function (a) {
      document.querySelectorAll("[data-ag-en-" + a + "]").forEach(function (el) {
        el.setAttribute(a, el.getAttribute("data-ag-en-" + a)); el.removeAttribute("data-ag-en-" + a);
      });
    });
  }

  var obs = new MutationObserver(function (muts) {
    if (lang !== "it") return;
    muts.forEach(function (m) {
      if (m.type === "characterData") {
        if (mine.get(m.target) === m.target.nodeValue) return;  // our own edit
        orig.delete(m.target); doText(m.target);
      }
      else m.addedNodes.forEach(walk);
    });
  });

  function setLang(l) {
    lang = l === "it" ? "it" : "en";
    document.documentElement.lang = lang;
    try { localStorage.setItem("agrinutri-lang", lang); } catch (e) { /* storage unavailable */ }
    document.querySelectorAll(".ag-lang button").forEach(function (b) {
      b.setAttribute("aria-pressed", b.dataset.lang === lang ? "true" : "false");
    });
    if (lang === "it") walk(document.body); else restore();
    sendLang();
  }

  // plot labels are drawn by R: tell the server (input$lang)
  function sendLang() {
    if (window.Shiny && Shiny.setInputValue) Shiny.setInputValue("lang", lang);
  }
  document.addEventListener("shiny:connected", sendLang);
  if (window.jQuery) jQuery(document).on("shiny:connected", sendLang);

  document.addEventListener("DOMContentLoaded", function () {
    document.querySelectorAll(".ag-lang button").forEach(function (b) {
      b.addEventListener("click", function () { setLang(b.dataset.lang); });
    });
    obs.observe(document.body, { childList: true, subtree: true, characterData: true });
    var saved = "en";
    try { saved = localStorage.getItem("agrinutri-lang") || "en"; } catch (e) { /* storage unavailable */ }
    setLang(saved);
  });
})();
