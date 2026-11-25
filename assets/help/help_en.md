# 📖 Help & Usage Tips

Welcome to the application guide. Here you will find practical tips and detailed explanations to get the best results from scans and AI analyses.

---

## ⚙️ How the Analysis Works: Phase 1 and Phase 2

The application uses a two-tier pipeline to balance speed, privacy, and data accuracy:

### 1. 🔍 Phase 1: Instant Recognition (OCR & Heuristics)

First, the app extracts visible text from the image using the system's native OCR engine (ML Kit on mobile) or Azure OCR (if configured in Settings).

* **What it does:** Detects barcodes, identifies the product category (food, electronics, books, etc.), and extracts key information in a fraction of a second.
* **Objective:** Provides an immediate verdict at no additional processing cost, integrating open data provided by the collaborative Open Food Facts (OFF) database.
* **Limitations:** Heuristics rely strictly on text read by the OCR. In the presence of glare, worn labels, or partial framing, text extraction may be incomplete.

> **🌍 Open Food Facts Data:** The application queries the Open Food Facts open database to enrich food product analysis. Complete details regarding the integration, open data usage terms, and how to contribute to or support the Open Food Facts community through donations are available in the project's official repository.

### 2. 🤖 Phase 2: Advanced AI Analysis (Multimodal Vision)
If Phase 1 data is insufficient or if you require an in-depth analysis, you can trigger processing via visual Artificial Intelligence models (Gemini, Claude, GPT).
- **What it does:** The AI model analyzes the overall visual structure of the image: it recognizes the shape of the object, interprets complex tables, deduces context, and resolves text reading errors.
- **Usage and costs:** Since advanced AI models consume API tokens (which may incur costs or quota limits), Phase 2 analysis runs on request or as intelligent fallback, giving you full control over when to use it.

---

## 📸 How to Take an Optimal Photo

To ensure maximum accuracy for both OCR (text recognition) and the AI model:

- **Straight framing:** Frame the label, cover, or table head-on, avoiding extreme angles.
- **Even lighting:** Avoid harsh shadows or direct reflections on glossy surfaces (such as plastic or cellophane).
- **Sharp focus:** Make sure the text on the back of the package or product is clearly in focus before taking the shot.
- **Relevant text:** Try to include the main details (nutrition table, ingredients, title, barcode) in a single image.

> **💡 Tip:** The application automatically resizes images to optimize processing while preserving text readability. If Phase 1 OCR misses details due to glare or reflections, Phase 2 will still be able to recognize the object from its visual appearance.

---

## 💾 Data Saving & Future Roadmap

The application provides the ability to save analysis results inside a local database named `food_scanner.db`.

* **Quick Switch Control:** For maximum convenience, enabling or disabling data saving is controlled directly via a **dedicated switch located on the main screen** of the app, keeping this core setting always within reach.
* **Current State and Future Use:** At the moment, data is recorded transparently into the database and cannot be viewed directly from within the app's interface (requiring an external tool to browse). This architecture is designed to store your history in preparation for advanced integrations in future versions (such as interaction with automation systems like **Home Assistant**).

---

## 🏷️ Detected Categories & Domains

The analysis system automatically detects the product category and applies dedicated evaluation rules:

* **🥗 Food:** Analysis of nutrition facts, ingredient list, allergen detection, NOVA classification, and quality score calculation.
* **📚 Books:** Cover recognition, title/author identification, ISBN/EAN extraction, and content summary.
* **💻 Electronics:** Device identification, technical specifications, components, and compliance labels.
* **🎮 Media:** Physical media (DVD, Blu-ray, CD, vinyl), edition details, and cataloging.
* **🧴 Personal Care:** INCI recognition and personal hygiene components.
* **🏠 Home Objects:** Detergents, household chemistry, and usage directions.

---

## 📊 Food Indices & Ratings

### 🟢 NOVA Classification

Evaluates the degree of industrial processing:

* **NOVA 1:** Unprocessed or minimally processed foods (e.g., single-ingredient dry pasta, rolled oats, fruit).
* **NOVA 2:** Processed culinary ingredients (e.g., oils, salt, sugar).
* **NOVA 3:** Processed foods (e.g., canned foods with additions, artisanal bread).
* **NOVA 4:** Ultra-processed products (e.g., packaged snacks with additives, flavorings, or emulsifiers).

### ⭐ Overall Quality Score (0-100)
The score balances nutritional quality (protein, fiber, caloric density) against sugars, saturated fats, salt, and the extent of processing.

---

## 🔑 Gemini API Key Setup

To use the advanced analysis engine powered by Google Gemini, a personal API key is required. Google provides a **free tier** with no subscription fee.

### How to get your API key:
1. Go to [Google AI Studio](https://aistudio.google.com/).
2. Sign in with your Google account.
3. Click on the **Get API key** button and select **Create API key**.
4. Copy the generated alphanumeric string (e.g., `AIzaSy...`).
5. Open the app **Settings**, paste the key into the **Gemini API Key** field, and save.

> **⚠️ Note on the free tier:** Google's Free Tier provides a generous limit of daily and monthly requests that is more than sufficient for personal use. However, in the event of high server traffic, processing may take several minutes, or you might receive an overload error.

---

## ❓ Troubleshooting & Feedback

If the analysis returns incomplete data:
1. Retake the photo ensuring the surface with the main information is clearly visible.
2. Make sure the product belongs to one of the supported categories.
3. Verify that your API key is correctly saved in the Settings page.

To report issues or provide feedback:
* Visit the support page or check our [GitHub Repository](https://github.com/tuo-account/tuo-repo).
