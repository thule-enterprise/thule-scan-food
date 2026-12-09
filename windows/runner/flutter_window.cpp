#include "flutter_window.h"
#include <unknwn.h>

#include <optional>

#include "flutter/generated_plugin_registrant.h"
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>
#include <string>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Storage.h>
#include <winrt/Windows.Graphics.Imaging.h>
#include <winrt/Windows.Media.Ocr.h>
#include <winrt/Windows.Storage.Streams.h>

using namespace winrt;
using namespace Windows::Foundation;

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
    frame.right - frame.left, frame.bottom - frame.top, project_);

  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }

  RegisterPlugins(flutter_controller_->engine());

  // --- INIZIO CONFIGURAZIONE OCR MODERNO ---

  // Creiamo il canale (deve avere lo stesso nome che useremo in Dart)
  static const std::string channel_name = "com.food_assistant/ocr_modern";

  auto channel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
    flutter_controller_->engine()->messenger(),
                                                                                   channel_name,
                                                                                   &flutter::StandardMethodCodec::GetInstance());

  // Settiamo il gestore dei messaggi
  channel->SetMethodCallHandler(
    [](const flutter::MethodCall<flutter::EncodableValue>& call,
       std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {

      if (call.method_name() == "recognizeText") {
        const auto* arguments = std::get_if<flutter::EncodableMap>(call.arguments());
        auto path_it = arguments->find(flutter::EncodableValue("path"));

        if (path_it != arguments->end()) {
          std::string image_path = std::get<std::string>(path_it->second);

          // Trasferiamo la gestione a una Lambda asincrona (C++ Coroutine)
          // Usiamo un puntatore condiviso per il result così non viene distrutto
          std::shared_ptr<flutter::MethodResult<flutter::EncodableValue>> shared_result = std::move(result);

          [image_path, shared_result]() -> winrt::Windows::Foundation::IAsyncAction {
            try {
              // 1. Prepariamo il percorso del file
              std::wstring wide_path(image_path.begin(), image_path.end());
              auto file = co_await winrt::Windows::Storage::StorageFile::GetFileFromPathAsync(wide_path);
              auto stream = co_await file.OpenAsync(winrt::Windows::Storage::FileAccessMode::Read);

              // 2. Decodifichiamo l'immagine
              auto decoder = co_await winrt::Windows::Graphics::Imaging::BitmapDecoder::CreateAsync(stream);
              auto bitmap = co_await decoder.GetSoftwareBitmapAsync();

              // 3. Eseguiamo l'OCR con la lingua di sistema
              auto engine = winrt::Windows::Media::Ocr::OcrEngine::TryCreateFromUserProfileLanguages();
              if (engine != nullptr) {
                auto ocrResult = co_await engine.RecognizeAsync(bitmap);
                std::string text = winrt::to_string(ocrResult.Text());
                shared_result->Success(flutter::EncodableValue(text));
              } else {
                shared_result->Error("OCR_ENGINE_FAIL", "Impossibile creare il motore OCR");
              }
            } catch (...) {
              shared_result->Error("OCR_ERROR", "Errore critico durante l'analisi WinRT");
            }
          }(); // Esecuzione immediata della lambda
        } else {
          result->Error("BAD_ARGS", "Percorso file mancante");
        }
      }
      else {
        // Questa è la chiusura che dicevi tu
        result->NotImplemented();
      }
       });

  // --- FINE CONFIGURAZIONE OCR MODERNO ---

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();
  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
