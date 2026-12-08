#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

namespace {

// 窗口标题：和 MaterialApp.title 保持一致，也是单实例查找用的键。
constexpr wchar_t kWindowTitle[] = L"可道 · 长篇小说工作台";

// 任务栏分组与跳转列表的身份标识。用固定 AppUserModelID 而不是让系统按 exe
// 路径推导，是为了让 MSIX 打包版、便携版、调试版在任务栏上归成同一个应用，
// 钉在开始菜单/任务栏的快捷方式也不会因为换目录而变成新实例。
constexpr wchar_t kAppUserModelId[] = L"Kedao.Mopu.Desktop";

// 单实例互斥体：文档型桌面应用的惯例是「再点一次图标 = 把已有窗口拉到前台」，
// 而不是开出第二个窗口各改各的文件。用 Local\ 前缀限制在当前登录会话内。
constexpr wchar_t kInstanceMutex[] = L"Local\\KedaoMopu.SingleInstance";

// 首屏尺寸（物理像素，非 DPI 感知时由 Win32Window::Create 按显示器缩放）。
constexpr unsigned int kInitialWidth = 1360;
constexpr unsigned int kInitialHeight = 900;

void SetAppUserModelId() {
  // 动态取函数而不是链接 Shell32，避免为这一个调用改 runner 的链接配置。
  using SetAppIdFn = HRESULT(WINAPI*)(PCWSTR);
  HMODULE shell32 = ::LoadLibraryW(L"shell32.dll");
  if (shell32 == nullptr) {
    return;
  }
  auto set_app_id =
      reinterpret_cast<SetAppIdFn>(::GetProcAddress(shell32, "SetCurrentProcessExplicitAppUserModelID"));
  if (set_app_id != nullptr) {
    set_app_id(kAppUserModelId);
  }
  ::FreeLibrary(shell32);
}

// 已有实例就唤醒它的窗口并退出本进程。
bool BringExistingInstanceToFront() {
  HWND existing = ::FindWindowW(nullptr, kWindowTitle);
  if (existing == nullptr) {
    return false;
  }
  if (::IsIconic(existing)) {
    ::ShowWindow(existing, SW_RESTORE);
  }
  ::SetForegroundWindow(existing);
  return true;
}

// 把窗口摆到主显示器工作区中央（避开任务栏）。
void CenterOnWorkArea(HWND window) {
  RECT window_rect;
  if (!::GetWindowRect(window, &window_rect)) {
    return;
  }
  const int width = window_rect.right - window_rect.left;
  const int height = window_rect.bottom - window_rect.top;

  RECT work_area;
  if (!::SystemParametersInfoW(SPI_GETWORKAREA, 0, &work_area, 0)) {
    return;
  }
  const int x = work_area.left + ((work_area.right - work_area.left) - width) / 2;
  const int y = work_area.top + ((work_area.bottom - work_area.top) - height) / 2;
  ::SetWindowPos(window, nullptr, x, y, 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // 单实例：先抢互斥体，已存在则唤醒旧窗口后直接退出。
  HANDLE instance_mutex = ::CreateMutexW(nullptr, TRUE, kInstanceMutex);
  if (instance_mutex != nullptr && ::GetLastError() == ERROR_ALREADY_EXISTS) {
    BringExistingInstanceToFront();
    ::CloseHandle(instance_mutex);
    // 没找到窗口（旧进程正在退出）也直接返回，避免两个进程同时开库。
    return EXIT_SUCCESS;
  }

  SetAppUserModelId();

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(kInitialWidth, kInitialHeight);
  if (!window.Create(kWindowTitle, origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  // Create() 之后才拿得到 HWND，这里再居中；比在 Create 里算物理坐标更稳，
  // 因为 Create 会按显示器 DPI 对传入尺寸再缩放一次。
  CenterOnWorkArea(window.GetHandle());

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  if (instance_mutex != nullptr) {
    ::ReleaseMutex(instance_mutex);
    ::CloseHandle(instance_mutex);
  }
  return EXIT_SUCCESS;
}
