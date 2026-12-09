> **Language:** **English** | [Italiano](README.it.md)

# Thule Scan: Food

An advanced cross-platform application built with Flutter for intelligent label and product analysis, designed to deliver fast and reliable verdicts by combining local heuristics with AI-powered vision models.

## 🚀 Overview & Purpose

This software is part of a broader suite of applications focused on efficiency and transparency. Its primary goal is to rapidly analyze food and pantry labels and packaging, providing an immediate, structured, and transparent response without relying entirely on costly cloud calls or heavy processing.

The project is built with a strong cross-platform design, ensuring a smooth experience across Android mobile devices and desktop systems (Windows and Linux).

## ⚙️ Two-Stage Architecture

The application adopts an efficient hybrid pipeline to balance speed and accuracy:

* **Stage 1 (Local Heuristic Engine):**
  Leverages spelling dictionaries, direct barcode reading (EAN/UPC), and domain rules to instantly identify products and handle markers, preventing false positives, drastically reducing computational costs, and eliminating latency for baseline classification.
* **Stage 2 (Vision Language Models - VLM):**
  Runs exclusively upon explicit user request (by pressing the AI Analysis button) for in-depth inspection. It extracts ingredients, brands, package sizes, and complex nutritional data, translating them into clear, structured verdicts.

## 🤖 AI Providers & Flexibility

For Stage 2, the application follows a modular, decoupled architecture:

* **Supported Providers:** The app currently includes native support for Google Gemini and the OpenRouter gateway (providing access to models such as Anthropic Claude, OpenAI GPT, and others).
* **Future Outlook:** The architecture is designed to accommodate additional providers and models over time, allowing users to freely configure their own API keys as technology evolves. Recommended models are kept dynamically updated in the repository.

## 🔌 Native Components, OCR & Generational Gap

The app dynamically adapts to the capabilities of the host operating system and platform through dedicated OCR engines:

- **Windows OCR Plugin (C++):** Developed for native integration with Windows desktop system APIs (Windows 10/11). *Transparency note:* this low-level component was created entirely by an AI system, demonstrating the capabilities of modern AI-assisted development workflows.
- **Performance Gap Across Local Engines:**
  - **Windows 10:** The native system OCR engine is now outdated and offers limited performance, working effectively only on simple, linear, high-contrast text labels.
  - **Windows 11 (WinRT/UWP APIs):** Delivers a substantial improvement over its predecessor, handling structured layouts with solid overall reliability. *Technical note:* the engine is heavily optimized for horizontal text and still shows limitations when reading vertical text or non-standard orientations (an area slated for dedicated algorithmic work in the future).
  - **Google ML Kit (Mobile Devices):** Reaches a markedly higher level of accuracy, with advanced recognition capabilities ensuring a very high success rate and performance close to cloud engines.
- **Optional Cloud OCR Provider (Azure OCR 3.2):** A Microsoft cloud service that can be enabled upon explicit user configuration as an alternative scanning engine. It requires registering an account and subscribing to a Microsoft plan, but provides a **Free Tier** whose monthly quotas are more than sufficient to cover all typical usage needs for a standard user.

## 🌍 Open Food Facts (OFF) Integration

For food products, the application prioritizes using the extracted barcode to query the collaborative Open Food Facts (OFF) database and promote open data:

* Learn more about the project on the [official Open Food Facts website](https://world.openfoodfacts.org/).
* *Support the community:* Since OFF relies on volunteers and donations, if you value this integration we encourage you to consider donating to Open Food Facts.

## Recommended AI Vision Models (Optional)

The application follows a **local-first** approach: deterministic local OCR and dictionary heuristics handle standard labels at zero cost and without sending data to external servers. When a product is not found in the Open Food Facts database, the app can only provide raw data. At that point, a full analysis can only be carried out by an AI model.

Using Vision/LLM models via your own API key (for example Google Gemini or OpenRouter) is completely optional and intended for difficult images, complex layouts, or deeper ingredient analysis.

In the API provider configuration, you can choose the model based on your needs. Different models can provide significantly different answers for a number of reasons. As a consequence, a model may make errors in its analyses, which should therefore not be regarded as certainties. The tests revealed that the best results in food product analyses are obtained from the following models:

- **Gemini 3.9 Flash** or equivalents on OpenRouter offer great text reading and structured ingredient recognition with low latency and minimal cost. When available, the free usage tier via Google APIs allows you to get excellent results.
- **Claude Sonnet 5.5** or **GPT-6 Astra Pro** via OpenRouter handle low-contrast photos, curved surfaces, and dense nutrition tables better. However, the cost of **GPT-6 Astra Pro** is noticeably higher.

> **Note:** Model names, availability, and pricing change frequently. Always verify current model IDs and token costs in your chosen provider's dashboard before setting a default model. The app includes a cost estimate that is still very experimental, so an accurate evaluation should be made by checking the data on the Google Gemini and OpenRouter websites.

## 📄 License

This project is licensed under the **GNU General Public License v3.0 (GPLv3)**, with an additional permission under **Section 7** allowing linking, combination, and distribution with **Google ML Kit** and its associated runtime libraries and models (which remain governed by Google's proprietary license terms). See the [LICENSE](LICENSE) file for the full license text and exception terms. Third-party dependencies and open datasets retain their respective licenses.

## 📦 Repository Structure & Dependencies

The software ecosystem is split across separate repositories managed under the same organization to ensure modularity and maintainability:

* **`thule-enterprise/shared-core`:** The standalone repository housing the shared "brain" of the suite (OCR services, spatial reconstruction, JSON spell-checkers, and the native C++ `windows_ocr_plugin`).
* **`thule-enterprise/thule-scan-food`:** The main application repository containing the Flutter user interface, assets, and food-domain-specific logic.

In the application's `pubspec.yaml`, Shared Core is referenced as a dependency (via a local path during development or directly via Git in production):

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

## 🛠️ Installation & Building from Source

If you want to build the source code or contribute to development, make sure you have the Flutter and Dart SDKs installed.

### 🪟 Windows-Specific Prerequisites (Native C++ Plugin)

Because the application integrates the native C++ `windows_ocr_plugin` component to interact with system APIs, building on **Windows** requires the development machine to have the following tools installed:

* **Visual Studio** (e.g., Community 2022 or later) with the **"Desktop development with C++"** workload enabled (this automatically installs the MSVC compiler, CMake, and Ninja required by Flutter to compile the plugin's native code).

Once the system prerequisites are met, follow these steps:

```bash
# Create a shared workspace directory and enter it
mkdir thule-workspace && cd thule-workspace

# Clone the shared-core repository (keeping the shared_core folder name expected by pubspec.yaml)
git clone https://github.com/thule-enterprise/shared-core.git shared_core

# Clone the application repository alongside shared_core
git clone https://github.com/thule-enterprise/thule-scan-food.git
cd thule-scan-food

# Fetch local and remote dependencies
flutter pub get

# Run the application on your target platform
flutter run

```

## 🎯 Contributions & Domain Logic

For detailed guidelines on adding or modifying heuristics, classification triggers, and context matrices (e.g., umbrella brands, food products, cosmetics, etc.), please refer to `TRIGGERS.md`. Note that spell-checking and OCR typo cleanup rules live in the `shared-core` repository (`LOCALIZATION.md`).

## 🛡️ Privacy, Telemetry & Data Handling

**Thule Scan: Food** is built around the principles of transparency, data sovereignty, and zero tracking:

* **Zero Proprietary Telemetry:** **Thule Enterprise** does not collect, receive, or store any data regarding application installations, usage frequency, or the contents of scans and analyses performed by users.
* **Local-First Processing:** Heuristic analysis, OCR correction, and dictionary lookups (Stage 1) run entirely locally on the device, with zero data transmitted to proprietary servers.
* **Third-Party Cloud Services:** When users freely choose to configure and enable cloud features (the Azure OCR engine for Stage 1, or VLM providers such as Google Gemini and OpenRouter for Stage 2), images or text are transmitted directly between the user's device and the selected provider's endpoint using the user's own API keys. For the handling, retention, and protection of data sent to those services, please refer exclusively to each provider's legal terms and privacy policy:
* [Google Cloud / Gemini Privacy Notice](https://cloud.google.com/terms/cloud-privacy-notice)
* [Microsoft Privacy Statement (Azure)](https://privacy.microsoft.com/privacy-statement)
* [OpenRouter Privacy Policy](https://openrouter.ai/privacy)
