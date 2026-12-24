/* ctrlc.exe CMD...: starts it in a console of its own and sends Ctrl-C there after a second. For port.sh. */
#include <windows.h>
#include <stdio.h>
#include <string.h>
static BOOL WINAPI stay(DWORD e) { (void)e; return TRUE; }
int main(int n, char **a) {
  char cmd[4000] = ""; STARTUPINFOA s = { .cb = sizeof s }; PROCESS_INFORMATION p; DWORD code = 99;
  for (int i = 1; i < n; i++) { strcat(cmd, "\""); strcat(cmd, a[i]); strcat(cmd, "\" "); }
  FreeConsole();
  if (!AllocConsole()) return printf("no console\n"), 1;
  SetConsoleCtrlHandler(NULL, FALSE); /* a program inherits it if its parent ignores Ctrl-C, as GitHub's does */
  if (!CreateProcessA(NULL, cmd, NULL, NULL, TRUE, 0, NULL, NULL, &s, &p)) return printf("cannot start\n"), 1;
  Sleep(1500); SetConsoleCtrlHandler(stay, TRUE);
  if (!GenerateConsoleCtrlEvent(CTRL_C_EVENT, 0)) printf("no event %lu\n", GetLastError());
  if (WaitForSingleObject(p.hProcess, 5000) != WAIT_OBJECT_0) { printf("still running\n"); TerminateProcess(p.hProcess, 77); }
  GetExitCodeProcess(p.hProcess, &code); printf("exit %lu\n", code); return 0;
}
