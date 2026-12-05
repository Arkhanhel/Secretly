#ifndef RUNNER_DRAG_OUT_H_
#define RUNNER_DRAG_OUT_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>

// Перетаскивание файлов из переписки наружу (02.12.2026) — канал
// `secretly/drag_out`, Dart-половина в `desktop_drag_out.dart`.
//
// Как в Telegram Desktop: снимок, ролик или файл утаскиваются мышью в
// Проводник, на рабочий стол или в другую программу. Flutter решает, ЧТО
// тащить (копия под настоящим именем во временной папке), а здесь Проводник
// сам собирает объект данных для этих файлов (CF_HDROP и всё, что нужно
// приёмникам) и ведёт перетаскивание — `SHDoDragDrop` с картинкой файла.
//
// 🔴 КНОПКУ УЖЕ ОТПУСТИЛИ — НЕ ТАЩИМ. Вызов из Flutter приходит чуть позже
// движения мыши; если кнопка к тому времени отпущена, OLE «бросил» бы файл
// туда, где стоит курсор, — обычно в наше же окно. Отвечаем `released`.
//
// 🔴 ПОСЛЕ БРОСКА — «ОТПУСКАНИЕ» ДЛЯ FLUTTER. Цикл перетаскивания забирает
// WM_LBUTTONUP себе, и Flutter считал бы кнопку зажатой. По окончании окну
// Flutter под курсором отправляется отпускание кнопки.
class DragOutChannel {
 public:
  explicit DragOutChannel(flutter::BinaryMessenger* messenger);
  ~DragOutChannel();

  DragOutChannel(const DragOutChannel&) = delete;
  DragOutChannel& operator=(const DragOutChannel&) = delete;

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  bool ole_initialized_ = false;
  bool dragging_ = false;
};

#endif  // RUNNER_DRAG_OUT_H_
