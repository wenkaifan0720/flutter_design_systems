"""Types into a date, a time and a date with a time as three keyboards do, and writes what they hold and every error.

  python dates.py <exe> <name> <folder>
"""
import ctypes, os, subprocess, sys, time
from ctypes import wintypes

user = ctypes.WinDLL('user32', use_last_error=True)
user.SetProcessDPIAware()


class Key(ctypes.Structure):
    _fields_ = [('code', wintypes.WORD), ('scan', wintypes.WORD), ('flags', wintypes.DWORD), ('time', wintypes.DWORD), ('extra', ctypes.c_size_t)]


class Mouse(ctypes.Structure):
    _fields_ = [('x', wintypes.LONG), ('y', wintypes.LONG), ('data', wintypes.DWORD), ('flags', wintypes.DWORD), ('time', wintypes.DWORD), ('extra', ctypes.c_size_t)]


class Either(ctypes.Union):
    _fields_ = [('key', Key), ('mouse', Mouse)]


class Input(ctypes.Structure):
    _fields_ = [('kind', wintypes.DWORD), ('of', Either)]


def send(code, scan, flags):
    one = Input(1, Either(key=Key(code, scan, flags, 0, 0)))
    if user.SendInput(1, ctypes.byref(one), ctypes.sizeof(Input)) != 1: print('NOT SENT', ctypes.get_last_error())
    time.sleep(.04)


def by_keyboard(letter):
    code = user.VkKeyScanW(ord(letter)) & 255
    scan = user.MapVirtualKeyW(code, 0)
    send(code, scan, 0), send(code, scan, 2)


def by_touch(letter):
    """As the touch keyboard, a pen and dictation: a character without a key (VK_PACKET)."""
    send(0, ord(letter), 4), send(0, ord(letter), 4 | 2)


def without_scan(letter):
    """A key without a place on a keyboard, as remote desktops send it."""
    code = user.VkKeyScanW(ord(letter)) & 255
    send(code, 0, 0), send(code, 0, 2)


def window_of(pid):
    found = []

    def each(window, _):
        owner = wintypes.DWORD()
        user.GetWindowThreadProcessId(window, ctypes.byref(owner))
        name = ctypes.create_unicode_buffer(100)
        user.GetWindowTextW(window, name, 100)
        if owner.value == pid and user.IsWindowVisible(window) and name.value == 'dates_app': found.append(window)
        return True

    user.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, wintypes.HWND, wintypes.LPARAM)(each), 0)
    return found[0] if found else None


def photograph(to):
    try:
        from PIL import ImageGrab
        ImageGrab.grab().save(to, quality=85)
    except Exception as fault:
        print('no picture:', fault)


WANTED = ['date 2027-01-02', 'time 21:30', 'both 2027-01-02T21:30']
exe, name, folder = os.path.abspath(sys.argv[1]), sys.argv[2], os.path.abspath(sys.argv[3])
os.makedirs(folder, exist_ok=True)
out = open(os.path.join(folder, name + '.txt'), 'w', encoding='utf-8')


def say(line):
    print(line, flush=True)
    out.write(line + '\n')


for way, letter_by in (('tab', None), ('keyboard', by_keyboard), ('touch', by_touch), ('no_scan', without_scan)):
    log = os.path.join(folder, f'{name}_{way}.log')
    if os.path.exists(log): os.remove(log)
    run = subprocess.Popen([exe], env=dict(os.environ, PROOF_LOG=log))
    try:
        until, window = time.time() + 60, None
        while time.time() < until and not (window and os.path.exists(log) and 'READY' in open(log, encoding='utf-8').read()):
            time.sleep(.2)
            window = window_of(run.pid)
        if not window:
            say(f'{name} {way}: NO WINDOW')
            continue
        time.sleep(1)
        corner = wintypes.POINT(0, 0)
        user.ClientToScreen(window, ctypes.byref(corner))
        user.SetForegroundWindow(window)

        def click(x, y):
            user.SetCursorPos(corner.x + x, corner.y + y)
            time.sleep(.1)
            user.mouse_event(2, 0, 0, 0, 0), time.sleep(.05), user.mouse_event(4, 0, 0, 0, 0)
            time.sleep(.3)

        if way == 'tab':
            click(500, 400)
            for _ in range(13):
                send(9, 15, 0), send(9, 15, 2)
                time.sleep(.2)
        else:
            for y, words in ((40, '01022027'), (120, '0930p'), (200, '010220270930p')):
                click(40, y)
                for letter in words:
                    letter_by(letter)
                    time.sleep(.12)
        time.sleep(.6)
        photograph(os.path.join(folder, f'{name}_{way}.jpg'))
    finally:
        run.kill()
        run.wait()
    lines = [l for l in open(log, encoding='utf-8').read().splitlines() if l != 'READY']
    errors = [l for l in lines if l.startswith('ERROR')]
    held = [l for l in lines if not l.startswith('ERROR')]
    good = not errors and (way == 'tab' or held == WANTED)
    say(f'{name} {way}: {"GOOD" if good else "WRONG"}; {len(errors)} errors; held {held}')
    for error in sorted(set(errors)): say('    ' + error[:200])
out.close()
