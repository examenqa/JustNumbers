#include "flutter_window.h"

#include <optional>
#include <string>
#include <wtsapi32.h>

#include <flutter/standard_method_codec.h>

#include "flutter/generated_plugin_registrant.h"

namespace {
constexpr char kCaptureProtectionChannel[] =
    "app.justnumbers/screen_capture_protection";
constexpr DWORD kExcludeFromCapture = 0x00000011;
}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  session_events_channel_ = std::make_unique<flutter::MethodChannel<>>(
      flutter_controller_->engine()->messenger(), "app.justnumbers/session_events",
      &flutter::StandardMethodCodec::GetInstance());
  session_notifications_registered_ =
      WTSRegisterSessionNotification(GetHandle(), NOTIFY_FOR_THIS_SESSION) != FALSE;
  session_events_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<>& call,
             std::unique_ptr<flutter::MethodResult<>> result) {
        if (call.method_name() != "isAvailable") {
          result->NotImplemented();
          return;
        }
        if (!session_notifications_registered_) {
          session_notifications_registered_ = WTSRegisterSessionNotification(
              GetHandle(), NOTIFY_FOR_THIS_SESSION) != FALSE;
        }
        result->Success(flutter::EncodableValue(session_notifications_registered_));
      });

  // Protect from the first visible frame. Dart may later disable this through
  // the persisted user setting.
  SetWindowDisplayAffinity(GetHandle(), kExcludeFromCapture);
  capture_protection_channel_ = std::make_unique<flutter::MethodChannel<>>(
      flutter_controller_->engine()->messenger(), kCaptureProtectionChannel,
      &flutter::StandardMethodCodec::GetInstance());
  capture_protection_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<>& call,
             std::unique_ptr<flutter::MethodResult<>> result) {
        if (call.method_name() != "setEnabled") {
          result->NotImplemented();
          return;
        }
        const auto* enabled = std::get_if<bool>(call.arguments());
        if (enabled == nullptr) {
          result->Error("INVALID_ARGUMENT", "Expected a Boolean value.");
          return;
        }
        const DWORD affinity = *enabled ? kExcludeFromCapture : WDA_NONE;
        if (!SetWindowDisplayAffinity(GetHandle(), affinity)) {
          result->Error("CAPTURE_PROTECTION_FAILED",
                        "Windows could not change display affinity.",
                        flutter::EncodableValue(
                            static_cast<int32_t>(GetLastError())));
          return;
        }
        result->Success(flutter::EncodableValue(true));
      });

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (session_notifications_registered_) {
    WTSUnRegisterSessionNotification(GetHandle());
    session_notifications_registered_ = false;
  }
  session_events_channel_ = nullptr;
  capture_protection_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Observe these before plugins can consume the message. Focus loss is not a
  // workstation lock: it continues to use the user's configurable delay.
  if (session_events_channel_) {
    if (message == WM_WTSSESSION_CHANGE) {
      if (wparam == WTS_SESSION_LOCK || wparam == WTS_REMOTE_DISCONNECT ||
          wparam == WTS_CONSOLE_DISCONNECT) {
        session_events_channel_->InvokeMethod("sessionLocked", nullptr);
      } else if (wparam == WTS_SESSION_UNLOCK) {
        session_events_channel_->InvokeMethod("resumed", nullptr);
      }
    } else if (message == WM_POWERBROADCAST) {
      if (wparam == PBT_APMSUSPEND) {
        session_events_channel_->InvokeMethod("suspend", nullptr);
      } else if (wparam == PBT_APMRESUMEAUTOMATIC || wparam == PBT_APMRESUMESUSPEND) {
        session_events_channel_->InvokeMethod("resumed", nullptr);
      }
    }
  }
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
