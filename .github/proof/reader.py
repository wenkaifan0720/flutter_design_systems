"""What a screen reader is told of an app on Windows, page by page.

  python reader.py <exe or standard.ps1> <folder for the texts> [--pages a,b] [--name app] [--nvda nvda.exe log]

Without --nvda it writes the tree that Windows' UI Automation shows of each page, what each key and each press tells a reader, and the
app's own semantics beside it. With --nvda it presses the same keys and writes what NVDA says.
"""
import ctypes, json, os, re, subprocess, sys, threading, time, traceback
from ctypes import wintypes

sys.coinit_flags = 0  # No message loop of our own for the calls.
import comtypes, comtypes.client
from comtypes import COMError
from comtypes.automation import VARIANT

comtypes.client.GetModule('UIAutomationCore.dll')
comtypes.client.GetModule('oleacc.dll')
from comtypes.gen import UIAutomationClient as U
from comtypes.gen.Accessibility import IAccessible

user, oleacc = ctypes.WinDLL('user32', use_last_error=True), ctypes.WinDLL('oleacc')
user.SetProcessDPIAware()

# The steps of each page. key: one or more with +; type: letters; click: the mouse on the named part; do: the reader's own press;
# walk: Tab so many times; tree: both trees; wait: milliseconds.
STEPS = {
    'buttons': ['tree', 'walk 12', 'do Save draft', 'do Grid', 'click Save options', 'tree', 'key down', 'key enter', 'tree'],
    'toggles': ['tree', 'walk 8', 'do Reminders', 'do Email receipt', 'do All alerts', 'do Courier', 'tree'],
    'segments': ['tree', 'walk 6', 'do Month', 'do Activity', 'do Search', 'click Month', 'key left', 'tree'],
    'menus': ['tree', 'walk 1', 'key enter', 'tree', 'key down', 'key down', 'key enter', 'tree', 'click Photo options', 'tree', 'do Dates', 'key down', 'key down', 'key down', 'key down', 'key escape'],
    'menubar': ['tree', 'key alt', 'tree', 'key down', 'tree', 'key down', 'key enter', 'tree', 'key f10', 'key escape'],
    'fields': ['tree', 'walk 10', 'click Draft title', 'type Ab', 'tree', 'click Sample password', 'type xyz', 'click Search titles', 'type tra', 'click Copies', 'key up', 'click Project name', 'type a', 'tree', 'click Destination', 'type l', 'tree', 'key down', 'key enter', 'click Paper size', 'tree', 'key down', 'key enter', 'tree'],
    'lists': ['tree', 'walk 10', 'do Post', 'do Trips', 'do Files', 'click Files', 'key right', 'key down', 'tree'],
    'messages': ['tree', 'do Edit', 'tree', 'do Ada', 'click Ben', 'tree'],
    'tables': ['tree', 'walk 8', 'do Units', 'do Item', 'click Pens', 'key down', 'do A-105', 'tree'],
    'sheet': ['tree', 'walk 1', 'key enter', 'wait 900', 'tree', 'walk 2', 'key escape', 'wait 700', 'tree'],
    'panels': ['tree', 'click Sharing details', 'wait 500', 'tree', 'key escape', 'wait 400', 'click File actions', 'wait 500', 'tree', 'key escape', 'wait 400', 'click File details', 'wait 500', 'tree'],
    'alert': ['tree', 'walk 1', 'key enter', 'wait 900', 'tree', 'walk 3', 'key escape', 'wait 700', 'tree'],
    'toasts': ['tree', 'do Save draft', 'wait 500', 'tree', 'wait 5500', 'tree', 'do Go offline', 'wait 500', 'tree', 'do Complete next file', 'do More', 'tree'],
    'sliders': ['tree', 'walk 5', 'click Volume', 'key right', 'key right', 'tree'],
    'palette': ['tree', 'walk 1', 'key enter', 'wait 600', 'tree', 'key down', 'key down', 'key up', 'type res', 'tree', 'key enter', 'wait 500', 'tree'],
    'dates': ['tree', 'walk 6', 'tree'],
    'bars': ['tree', 'walk 8', 'click Packing list', 'wait 400', 'tree', 'key escape', 'tree'],
    'off': ['tree', 'walk 6', 'do Guests', 'key right', 'key up', 'tree'],
    'sidebar': ['tree', 'walk 3', 'do Sent', 'click Drafts', 'key up', 'tree'],
    # Windows' own controls.
    'standard': ['tree', 'walk 20', 'do Keep a copy', 'do Courier', 'do Bold', 'do Trips', 'do Activity', 'tree', 'key alt', 'key down', 'tree', 'key down', 'key escape', 'key escape', 'do Delete photo', 'wait 600', 'tree', 'key escape'],
}
KEYS = {'tab': 9, 'enter': 13, 'escape': 27, 'space': 32, 'end': 35, 'home': 36, 'left': 37, 'up': 38, 'right': 39, 'down': 40, 'delete': 46, 'f10': 0x79, 'alt': 0x12, 'ctrl': 0x11, 'shift': 0x10}
FAR = {35, 36, 37, 38, 39, 40, 46}

uia = None
TYPES = {v: k[4:-13] for k, v in vars(U).items() if k.startswith('UIA_') and k.endswith('ControlTypeId')}
CAN = {k[6:-26]: v for k, v in vars(U).items() if re.fullmatch(r'UIA_Is\w+PatternAvailablePropertyId', k)}


def text_of(call, number):
    words = ctypes.create_unicode_buffer(200)
    call(number, words, 200)
    return words.value


def states(bits):
    return ' '.join(text_of(oleacc.GetStateTextW, 1 << i) for i in range(30) if bits & (1 << i))


def get(part, prop):
    try:
        return part.GetCurrentPropertyValue(prop)
    except COMError:
        return None


def describe(part):
    """One line: what UI Automation says of [part], and what the older way says."""
    kind = TYPES.get(get(part, U.UIA_ControlTypePropertyId), '?')
    local = get(part, U.UIA_LocalizedControlTypePropertyId)
    out = [f'{kind}' + (f' ({local})' if local and local.replace(' ', '').lower() != kind.lower() else ''), json.dumps(get(part, U.UIA_NamePropertyId) or '', ensure_ascii=False)]
    can = [n for n, p in CAN.items() if get(part, p)]
    if 'Value' in can:
        out.append(f'value={json.dumps(get(part, U.UIA_ValueValuePropertyId), ensure_ascii=False)}' + (' read-only' if get(part, U.UIA_ValueIsReadOnlyPropertyId) else ''))
    if 'RangeValue' in can:
        out.append(f'range={get(part, U.UIA_RangeValueValuePropertyId)} of {get(part, U.UIA_RangeValueMinimumPropertyId)} to {get(part, U.UIA_RangeValueMaximumPropertyId)}')
    if 'Toggle' in can:
        out.append('toggle=' + {0: 'off', 1: 'on', 2: 'mixed'}.get(get(part, U.UIA_ToggleToggleStatePropertyId), '?'))
    if 'ExpandCollapse' in can:
        out.append('expands=' + {0: 'collapsed', 1: 'expanded', 2: 'partly', 3: 'leaf'}.get(get(part, U.UIA_ExpandCollapseExpandCollapseStatePropertyId), '?'))
    if 'SelectionItem' in can:
        out.append('selected' if get(part, U.UIA_SelectionItemIsSelectedPropertyId) else 'not selected')
    for name, prop in (('help', U.UIA_HelpTextPropertyId), ('key', U.UIA_AcceleratorKeyPropertyId), ('access', U.UIA_AccessKeyPropertyId), ('status', U.UIA_ItemStatusPropertyId), ('about', 30159), ('id', U.UIA_AutomationIdPropertyId)):
        said = get(part, prop)
        if said:
            out.append(f'{name}={json.dumps(said, ensure_ascii=False)}')
    level, live, first, size = get(part, 30173), get(part, 30135), get(part, 30152), get(part, 30153)
    if isinstance(level, int) and level > 80050: out.append(f'heading {level - 80050}')
    if live: out.append('live ' + {1: 'polite', 2: 'assertive'}.get(live, str(live)))
    if first: out.append(f'{first} of {size}')
    if get(part, 30174): out.append('dialog')
    if get(part, U.UIA_IsPasswordPropertyId): out.append('password')
    if not get(part, U.UIA_IsEnabledPropertyId): out.append('OFF')
    if get(part, U.UIA_HasKeyboardFocusPropertyId): out.append('FOCUS')
    if not get(part, U.UIA_IsKeyboardFocusablePropertyId): out.append('no focus')
    if get(part, U.UIA_IsOffscreenPropertyId): out.append('off screen')
    if not get(part, U.UIA_IsControlElementPropertyId): out.append('raw only')
    out.append('can ' + ('+'.join(n for n in can if n != 'LegacyIAccessible') or 'nothing'))
    if 'LegacyIAccessible' in can:
        role, state = get(part, 30095), get(part, 30096)
        value, about, press, key = get(part, 30093), get(part, 30094), get(part, 30100), get(part, 30098)
        out.append('| ' + text_of(oleacc.GetRoleTextW, role or 0) + (f' [{states(state)}]' if state else '') + (f' value={json.dumps(value, ensure_ascii=False)}' if value else '') + (f' about={json.dumps(about, ensure_ascii=False)}' if about else '') + (f' press={press}' if press else '') + (f' key={key}' if key else ''))
    box = get(part, U.UIA_BoundingRectanglePropertyId)
    if box: out.append('@' + ','.join(str(round(n)) for n in box))
    return ' '.join(out)


def parts(root):
    walker = uia.RawViewWalker
    todo = [(root, 0)]
    while todo:
        part, depth = todo.pop()
        yield part, depth
        kids, kid = [], None
        try:
            kid = walker.GetFirstChildElement(part)
            while kid and len(kids) < 400:
                kids.append((kid, depth + 1))
                kid = walker.GetNextSiblingElement(kid)
        except COMError:
            pass
        todo.extend(reversed(kids))


# What is told as it happens.
EVENTS = {0x2: 'ALERT', 0x3: 'foreground', 0x4: 'menu start', 0x5: 'menu end', 0x6: 'popup start', 0x7: 'popup end', 0x10: 'dialog start', 0x11: 'dialog end', 0x8000: 'create', 0x8001: 'destroy', 0x8002: 'show', 0x8003: 'hide', 0x8004: 'reorder', 0x8005: 'FOCUS', 0x8006: 'selection', 0x8007: 'selection add', 0x8008: 'selection remove', 0x8009: 'selection within', 0x800A: 'state', 0x800C: 'name', 0x800D: 'description', 0x800E: 'value', 0x8013: 'invoked', 0x8014: 'text selection', 0x8019: 'LIVE REGION'}
told, ours = [], set()
HOOK = ctypes.WINFUNCTYPE(None, wintypes.HANDLE, wintypes.DWORD, wintypes.HWND, wintypes.LONG, wintypes.LONG, wintypes.DWORD, wintypes.DWORD)


def heard(_, event, window, thing, child, thread, when):
    if event not in EVENTS or thing == -9: return
    owner = wintypes.DWORD()
    user.GetWindowThreadProcessId(window, ctypes.byref(owner))
    if owner.value not in ours: return
    line = f'{EVENTS[event]}' + ('' if thing == -4 else f' (object {thing})')
    try:
        found, which = ctypes.POINTER(IAccessible)(), VARIANT()
        if oleacc.AccessibleObjectFromEvent(window, thing, child, ctypes.byref(found), ctypes.byref(which)) == 0 and found:
            role = found.accRole(which)
            line += f': {text_of(oleacc.GetRoleTextW, role) if isinstance(role, int) else role} {json.dumps(found.accName(which) or "", ensure_ascii=False)}'
            state = found.accState(which)
            if isinstance(state, int) and state: line += f' [{states(state)}]'
            value = found.accValue(which)
            if value: line += f' value={json.dumps(value, ensure_ascii=False)}'
    except Exception as fault:
        line += f' ({type(fault).__name__})'
    told.append(line)


def listen():
    comtypes.CoInitializeEx(0)
    global _kept
    _kept = HOOK(heard)
    user.SetWinEventHook(1, 0x7FFFFFFF, None, _kept, 0, 0, 0)
    message = wintypes.MSG()
    while user.GetMessageW(ctypes.byref(message), None, 0, 0) > 0:
        user.DispatchMessageW(ctypes.byref(message))


def press(code, down):
    user.keybd_event(code, user.MapVirtualKeyW(code, 0), (1 if code in FAR else 0) | (0 if down else 2), 0)
    time.sleep(.03)


def key(names):
    codes = [KEYS.get(n) or ord(n.upper()) for n in names.split('+')]
    for c in codes: press(c, True)
    for c in reversed(codes): press(c, False)


def typed(words):
    for letter in words:
        code = user.VkKeyScanW(ord(letter))
        if code >> 8 & 1: press(0x10, True)
        press(code & 255, True), press(code & 255, False)
        if code >> 8 & 1: press(0x10, False)


def window_of(pid):
    found = []

    def each(window, _):
        owner = wintypes.DWORD()
        user.GetWindowThreadProcessId(window, ctypes.byref(owner))
        if owner.value == pid and user.IsWindowVisible(window) and user.GetWindowTextLengthW(window):
            name = ctypes.create_unicode_buffer(100)
            user.GetWindowTextW(window, name, 100)
            if name.value in ('Reader', 'Standard controls', 'liquid_glass_design_ui_example'): found.append(window)
        return True

    user.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, wintypes.HWND, wintypes.LPARAM)(each), 0)
    return found[0] if found else None


def named(root, name):
    """The part called [name] that can be pressed, or else any; the last one is the one on top."""
    all_, good = [], []
    for part, _ in parts(root):
        said = (get(part, U.UIA_NamePropertyId) or '').strip()
        if said == name or said.split('\n')[0].strip() == name:
            all_.append(part)
            if get(part, 30100) or get(part, U.UIA_IsInvokePatternAvailablePropertyId): good.append(part)
    return (good or all_ or [None])[-1]


def photograph(to):
    try:
        from PIL import ImageGrab
        ImageGrab.grab().save(to, quality=80)
    except Exception as fault:
        print('no picture:', fault)


def page(app, name, folder, tag, nvda):
    out = open(os.path.join(folder, f'{tag}_{name}.txt'), 'w', encoding='utf-8')
    say = lambda line='': (out.write(line + '\n'), out.flush())
    ask = os.path.join(folder, f'ask_{tag}_{name}.txt')
    env = dict(os.environ, READER_PAGE=name, READER_ASK=ask)
    command = [app] if app.endswith('.exe') else ['powershell', '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', app]
    run = subprocess.Popen(command, env=env)
    ours.add(run.pid)
    spoken = [os.path.getsize(nvda) if nvda else 0]

    def since():
        if not nvda: return []
        with open(nvda, encoding='utf-8', errors='replace') as log:
            log.seek(spoken[0])
            words = log.read()
            spoken[0] = log.tell()
        return [l.strip() for l in words.splitlines() if l.startswith(('Speaking ', 'Speaking:'))]

    try:
        until, window = time.time() + 60, None
        while not window and time.time() < until:
            time.sleep(.2)
            window = window_of(run.pid)
        if not window: return say('NO WINDOW')
        time.sleep(2.5)
        box = wintypes.RECT()
        user.GetWindowRect(window, ctypes.byref(box))
        user.SetForegroundWindow(window)
        user.SetCursorPos(box.left + 300, box.top + 12)
        user.mouse_event(2, 0, 0, 0, 0), user.mouse_event(4, 0, 0, 0, 0)
        time.sleep(.5)
        root = uia.ElementFromHandle(window)
        list(parts(root))  # The first question turns the app's semantics on.
        time.sleep(1.5)
        since()
        pictures = 0
        for step in STEPS[name]:
            verb, _, what = step.partition(' ')
            if verb == 'tree':
                if nvda: continue
                pictures += 1
                say(f'\n===== tree {pictures}')
                for part, depth in parts(root): say('  ' * depth + describe(part))
                photograph(os.path.join(folder, f'{tag}_{name}_{pictures}.jpg'))
                if app.endswith('.exe'):
                    own = os.path.join(folder, 'own.txt')
                    if os.path.exists(own): os.remove(own)
                    with open(ask + '.new', 'w') as f: f.write(own)
                    os.replace(ask + '.new', ask)
                    until = time.time() + 5
                    while os.path.exists(ask) and time.time() < until: time.sleep(.05)
                    say('----- the app\'s own')
                    say(open(own, encoding='utf-8').read() if os.path.exists(own) else 'NO ANSWER')
                continue
            times = int(what) if verb == 'walk' else 1
            for turn in range(times):
                told.clear()
                say(f'\n> {step}' if verb != 'walk' else f'\n> Tab {turn + 1}')
                if verb == 'walk': key('tab')
                elif verb == 'key': key(what)
                elif verb == 'type': typed(what)
                elif verb == 'wait': time.sleep(int(what) / 1000)
                else:
                    part = named(root, what)
                    if not part:
                        say('  NOT FOUND')
                        continue
                    if verb == 'do':
                        try:
                            pattern = part.GetCurrentPattern(10018).QueryInterface(U.IUIAutomationLegacyIAccessiblePattern)
                            pattern.DoDefaultAction()
                        except Exception as fault: say(f'  CANNOT: {fault}')
                    else:
                        left, top, wide, high = get(part, U.UIA_BoundingRectanglePropertyId)
                        user.SetCursorPos(int(left + wide / 2), int(top + high / 2))
                        time.sleep(.1)
                        user.mouse_event(2, 0, 0, 0, 0), time.sleep(.05), user.mouse_event(4, 0, 0, 0, 0)
                time.sleep(1.1 if nvda else .6)
                if nvda:
                    for line in since(): say('  ' + line)
                    continue
                for line in list(told)[:40]: say('  ' + line)
                try: say('  = ' + describe(uia.GetFocusedElement()))
                except COMError: say('  = no focus')
    except Exception:
        say(traceback.format_exc())
    finally:
        if os.path.exists(ask + '.log'): say('\n----- log\n' + open(ask + '.log', encoding='utf-8').read())
        run.kill()
        run.wait()
        out.close()


def main():
    global uia
    app, folder = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
    rest = sys.argv[3:]
    option = lambda n, d=None: rest[rest.index(n) + 1] if n in rest else d
    os.makedirs(folder, exist_ok=True)
    tag = option('--name', 'app')
    names = option('--pages', ','.join(n for n in STEPS if n != 'standard')).split(',')
    try: uia = comtypes.client.CreateObject(U.CUIAutomation8, interface=U.IUIAutomation)
    except Exception: uia = comtypes.client.CreateObject(U.CUIAutomation, interface=U.IUIAutomation)
    threading.Thread(target=listen, daemon=True).start()
    nvda = None
    if '--nvda' in rest:
        at = rest.index('--nvda')
        nvda = os.path.abspath(rest[at + 2])
        subprocess.Popen([os.path.abspath(rest[at + 1]), '--log-level=12', f'--log-file={nvda}', '--minimal'])
        until = time.time() + 60
        while time.time() < until and not (os.path.exists(nvda) and 'NVDA initialized' in open(nvda, encoding='utf-8', errors='replace').read()): time.sleep(.5)
        time.sleep(3)
    for name in names:
        clock = time.time()
        try: page(app, name, folder, tag, nvda)
        except Exception: traceback.print_exc()
        print(tag, name, round(time.time() - clock, 1), 's', flush=True)


main()
