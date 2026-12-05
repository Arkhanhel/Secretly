#include "drag_out.h"

#include <flutter/standard_method_codec.h>
#include <ole2.h>
#include <shlobj.h>

#include <string>
#include <utility>
#include <variant>
#include <vector>

namespace {

std::wstring Utf8ToWide(const std::string& text) {
  if (text.empty()) return std::wstring();
  const int length = ::MultiByteToWideChar(
      CP_UTF8, 0, text.data(), static_cast<int>(text.size()), nullptr, 0);
  if (length <= 0) return std::wstring();
  std::wstring wide(static_cast<size_t>(length), L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, text.data(),
                        static_cast<int>(text.size()), &wide[0], length);
  return wide;
}

// Зажата ли ОСНОВНАЯ кнопка. GetAsyncKeyState смотрит на физические кнопки,
// поэтому у левши (кнопки поменяны местами) основная — правая.
bool PrimaryButtonDown() {
  const int key = ::GetSystemMetrics(SM_SWAPBUTTON) ? VK_RBUTTON : VK_LBUTTON;
  return (::GetAsyncKeyState(key) & 0x8000) != 0;
}

// Объект данных Проводника для файлов ОДНОЙ папки (Dart кладёт выдачу в
// одну подпапку): то же, что Проводник отдаёт при перетаскивании своих
// файлов, — с CF_HDROP, именами и картинкой.
HRESULT CreateFileDataObject(HWND owner, const std::vector<std::wstring>& paths,
                             IDataObject** out) {
  *out = nullptr;
  std::vector<PIDLIST_ABSOLUTE> absolute;
  for (const auto& path : paths) {
    PIDLIST_ABSOLUTE pidl = nullptr;
    if (SUCCEEDED(::SHParseDisplayName(path.c_str(), nullptr, &pidl, 0,
                                       nullptr)) &&
        pidl != nullptr) {
      absolute.push_back(pidl);
    }
  }
  HRESULT hr = E_FAIL;
  if (!absolute.empty()) {
    IShellFolder* parent = nullptr;
    PCUITEMID_CHILD first = nullptr;
    hr = ::SHBindToParent(absolute[0], IID_IShellFolder,
                          reinterpret_cast<void**>(&parent), &first);
    if (SUCCEEDED(hr) && parent != nullptr) {
      std::vector<PCUITEMID_CHILD> children;
      for (PIDLIST_ABSOLUTE pidl : absolute) {
        children.push_back(
            reinterpret_cast<PCUITEMID_CHILD>(::ILFindLastID(pidl)));
      }
      hr = parent->GetUIObjectOf(owner, static_cast<UINT>(children.size()),
                                 children.data(), IID_IDataObject, nullptr,
                                 reinterpret_cast<void**>(out));
      parent->Release();
    }
  }
  for (PIDLIST_ABSOLUTE pidl : absolute) ::CoTaskMemFree(pidl);
  return hr;
}

flutter::EncodableValue Answer(const char* text) {
  return flutter::EncodableValue(std::string(text));
}

}  // namespace

DragOutChannel::DragOutChannel(flutter::BinaryMessenger* messenger) {
  // Перетаскиванию нужен OLE, а не только COM (main.cpp зовёт лишь
  // CoInitializeEx). Повторный вызов на том же потоке безвреден — счётчик.
  ole_initialized_ = SUCCEEDED(::OleInitialize(nullptr));
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "secretly/drag_out",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) { HandleMethodCall(call, std::move(result)); });
}

DragOutChannel::~DragOutChannel() {
  channel_->SetMethodCallHandler(nullptr);
  if (ole_initialized_) ::OleUninitialize();
}

void DragOutChannel::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() != "startDrag") {
    result->NotImplemented();
    return;
  }
  std::vector<std::wstring> paths;
  if (const auto* args =
          std::get_if<flutter::EncodableMap>(call.arguments())) {
    const auto it = args->find(flutter::EncodableValue(std::string("paths")));
    if (it != args->end()) {
      if (const auto* list = std::get_if<flutter::EncodableList>(&it->second)) {
        for (const auto& value : *list) {
          if (const auto* text = std::get_if<std::string>(&value)) {
            std::wstring wide = Utf8ToWide(*text);
            if (!wide.empty() &&
                ::GetFileAttributesW(wide.c_str()) != INVALID_FILE_ATTRIBUTES) {
              paths.push_back(wide);
            }
          }
        }
      }
    }
  }
  if (paths.empty() || dragging_ || !ole_initialized_) {
    result->Success(Answer("cancelled"));
    return;
  }
  if (!PrimaryButtonDown()) {
    result->Success(Answer("released"));
    return;
  }
  POINT cursor = {};
  ::GetCursorPos(&cursor);
  // Окно Flutter под курсором — главное или окно просмотра.
  HWND view = ::WindowFromPoint(cursor);
  IDataObject* data = nullptr;
  if (FAILED(CreateFileDataObject(view, paths, &data)) || data == nullptr) {
    result->Success(Answer("cancelled"));
    return;
  }
  dragging_ = true;
  DWORD effect = DROPEFFECT_NONE;
  // Источник перетаскивания и картинку даёт Проводник.
  const HRESULT hr =
      ::SHDoDragDrop(view, data, nullptr, DROPEFFECT_COPY, &effect);
  data->Release();
  dragging_ = false;
  if (view != nullptr && ::IsWindow(view)) {
    POINT at = {};
    ::GetCursorPos(&at);
    ::ScreenToClient(view, &at);
    ::PostMessageW(view, WM_LBUTTONUP, 0,
                   MAKELPARAM(static_cast<short>(at.x),
                              static_cast<short>(at.y)));
  }
  const bool dropped = hr == DRAGDROP_S_DROP && effect != DROPEFFECT_NONE;
  result->Success(Answer(dropped ? "dropped" : "cancelled"));
}
