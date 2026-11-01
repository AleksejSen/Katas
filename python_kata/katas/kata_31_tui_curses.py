# Kata: TUI with curses - Brief code, verbose comments
#
# REQUIREMENTS:
# - Linux/macOS (curses is not in the Windows Python; pip install windows-curses)
#
# A todo list in the terminal: move with j/k or the arrow keys, space ticks an
# item, a adds one (typed in the status bar), d deletes, q quits. The clock in
# the title bar ticks while it waits for keys. By default the kata starts the
# app in a pseudo-terminal, types keys into it, prints the final screen and
# exits. To use it yourself:
#
#   python3 kata_31_tui_curses.py tui
#
# Key concepts:
# - curses.wrapper(main) sets the terminal up, calls main(stdscr) and ALWAYS
#   restores it, even on an exception
# - Draw into a buffer (erase, addstr), then refresh() sends only what changed
# - Coordinates are (y, x) = (row, column), origin top-left; getmaxyx() = size
# - get_wch() returns a str for a typed character, an int for special keys
#   (curses.KEY_UP, KEY_RESIZE...); with timeout() it can also time out
# - Colors are pairs: init_pair(n, fg, bg), then use color_pair(n) | A_BOLD
#
# THEORY
#
# What a terminal is
#   A terminal shows a grid of characters. The program writes bytes; most are
#   printed, escape sequences like "\x1b[2J" (clear) or "\x1b[5;10H" (move the
#   cursor) control it. Keys come back as bytes too: an arrow key is several
#   bytes such as "\x1b[A". Every terminal type speaks a slightly different
#   dialect, described in the terminfo database and chosen by $TERM.
#
# What curses does
#   curses hides the dialects. You draw into an in-memory copy of the screen;
#   refresh() compares it with what is on the terminal and sends the fewest
#   escape sequences to update it. keypad(True) turns multi-byte key sequences
#   into single KEY_* codes. Python's curses wraps the C library ncurses.
#
# Terminal modes
#   Normally the terminal is "cooked": the kernel collects a whole line,
#   handles backspace and echoes what you type, and the program only sees it
#   after Enter. A TUI needs every key at once: wrapper() switches to cbreak
#   mode (keys arrive immediately, Ctrl-C still works) with echo off, and
#   switches back at the end. If a program dies without restoring, the shell
#   looks broken: type `reset` and press Enter.
#
# The alternate screen
#   initscr() switches to a second screen buffer, endwin() switches back. That
#   is why vim, less and htop leave your scrollback untouched when they quit.
#
# The main loop
#   Like a GUI (kata 30), a TUI is event-driven: draw, wait for a key, update
#   the state, repeat. Keeping the state (App) apart from the drawing (draw)
#   makes the logic easy to follow and to test. timeout(ms) makes the wait
#   give up after ms, so the loop can update the clock; timeout(-1) waits
#   forever.
#
# Windows
#   stdscr is the whole screen. newwin() makes an independent window,
#   derwin() a window inside another one that shares its characters. Each has
#   its own coordinates, so a box can draw at (0, 0) wherever it sits.
#
# Gotchas
#   - Writing outside the window raises curses.error. Writing the bottom-right
#     cell does too (the cursor would move past the end), so clip lines.
#   - The terminal can be resized at any time: you get KEY_RESIZE, getmaxyx()
#     returns the new size, and you must redraw.
#   - print() inside curses corrupts the screen: log to a file instead.
#   - Box-drawing lines (box() with no arguments) are "alternate charset"
#     characters; instr() reads them back as letters like q and x. This kata
#     uses ASCII borders so the printed screenshot stays readable.
#
# Other libraries
#   curses.textpad.Textbox (simple editable box, standard library), or on PyPI:
#   urwid, prompt_toolkit, blessed, Textual (widgets and CSS styling), Rich
#   (colored output, no input loop).

import curses
import os
import sys
import time
from dataclasses import dataclass, field

HELP = "a add  space tick  d del  q quit"


@dataclass
class Todo:
    text: str
    done: bool = False


@dataclass
class App:
    """All the state. draw() only reads it, the key handlers only change it."""
    todos: list[Todo] = field(default_factory=lambda: [
        Todo("Learn curses"), Todo("Write kata"), Todo("Drink coffee")])
    cursor: int = 0   # Index of the selected todo
    top: int = 0      # Index of the first visible todo (scrolling)
    running: bool = True


def put(win: curses.window, y: int, x: int, text: str, attr: int = 0) -> None:
    """addstr clipped to the window: never write past the right edge."""
    h, w = win.getmaxyx()
    if 0 <= y < h and x < w - 1:
        win.addstr(y, x, text[:w - 1 - x], attr)


def draw(scr: curses.window, app: App, status: str = HELP) -> None:
    scr.erase()  # Clear the buffer; nothing is sent until refresh()
    h, w = scr.getmaxyx()
    if h < 6 or w < 24:
        put(scr, 0, 0, "Window too small")
        scr.refresh()
        return

    # Title bar: one reversed line across the top, clock on the right
    clock = time.strftime("%H:%M:%S")
    put(scr, 0, 0, f" Todo kata{clock:>{w - 11}}", curses.color_pair(1) | curses.A_BOLD)

    # The list lives in a sub-window with its own (0, 0) at its top-left corner
    body = scr.derwin(h - 2, w, 1, 0)
    body.border("|", "|", "-", "-", "+", "+", "+", "+")  # box() would use line chars
    rows = h - 4  # Inside the border

    # Scroll so the cursor stays visible: a viewport onto the list
    if app.cursor < app.top:
        app.top = app.cursor
    elif app.cursor >= app.top + rows:
        app.top = app.cursor - rows + 1

    for row, i in enumerate(range(app.top, min(app.top + rows, len(app.todos)))):
        todo = app.todos[i]
        attr = curses.color_pair(2) if todo.done else 0
        if i == app.cursor:
            attr |= curses.A_REVERSE  # Highlight: swap foreground and background
        put(body, row + 1, 2, f"[{'x' if todo.done else ' '}] {todo.text}".ljust(w - 5), attr)
    if not app.todos:
        put(body, 1, 2, "Nothing to do. Press a.", curses.A_DIM)

    # Status bar on the last line
    done = sum(t.done for t in app.todos)
    put(scr, h - 1, 0, f"{done}/{len(app.todos)} done  {status}", curses.color_pair(3))
    scr.refresh()  # Send the differences to the terminal


def prompt(scr: curses.window, label: str) -> str | None:
    """A tiny line editor in the status bar. Enter -> text, Esc -> None."""
    curses.curs_set(1)  # Show the cursor while typing
    scr.timeout(-1)     # Block: no clock updates while editing
    text = ""
    try:
        while True:
            h, w = scr.getmaxyx()
            line = label + text
            scr.move(h - 1, 0)
            scr.clrtoeol()  # Clear from the cursor to the end of the line
            put(scr, h - 1, 0, line, curses.A_BOLD)
            scr.move(h - 1, min(len(line), w - 2))
            key = scr.get_wch()
            match key:
                case "\n" | "\r" | curses.KEY_ENTER:
                    return text.strip() or None
                case "\x1b":                                # Esc
                    return None
                case "\x7f" | "\b" | curses.KEY_BACKSPACE:  # Terminals differ
                    text = text[:-1]
                case str() if key.isprintable():
                    text += key
                case _:
                    pass  # Ignore other special keys
    finally:
        curses.curs_set(0)
        scr.timeout(1000)


def handle(scr: curses.window, app: App, key: str | int) -> None:
    """Update the state for one key (pattern matching, kata 17)."""
    last = len(app.todos) - 1
    match key:
        case "q":
            app.running = False
        case "j" | curses.KEY_DOWN:
            app.cursor = min(app.cursor + 1, last)
        case "k" | curses.KEY_UP:
            app.cursor = max(app.cursor - 1, 0)
        case " " if app.todos:
            app.todos[app.cursor].done ^= True
        case "a":
            if text := prompt(scr, "New todo: "):
                app.todos.append(Todo(text))
                app.cursor = len(app.todos) - 1
        case "d" if app.todos:
            del app.todos[app.cursor]
            app.cursor = max(0, min(app.cursor, len(app.todos) - 1))
        case curses.KEY_RESIZE:
            pass  # Nothing to change: the next draw() reads the new size


def main(scr: curses.window) -> list[str]:
    """Called by curses.wrapper. Returns a text copy of the last screen."""
    curses.curs_set(0)         # Hide the cursor
    curses.set_escdelay(25)    # Esc alone: don't wait 1 s for more bytes
    if curses.has_colors():
        curses.use_default_colors()  # -1 = the terminal's own color
        curses.init_pair(1, curses.COLOR_BLACK, curses.COLOR_CYAN)   # Title
        curses.init_pair(2, curses.COLOR_GREEN, -1)                  # Done
        curses.init_pair(3, curses.COLOR_YELLOW, -1)                 # Status
    scr.timeout(1000)          # get_wch gives up after 1 s -> clock ticks

    app = App()
    while app.running:
        draw(scr, app)
        try:
            key = scr.get_wch()
        except curses.error:   # Timed out: no key, just redraw
            continue
        handle(scr, app, key)

    draw(scr, app, "bye")
    h, _ = scr.getmaxyx()
    # instr(y, x) reads characters back from the screen buffer
    return [scr.instr(y, 0).decode().rstrip() for y in range(h)]


# Keys the demo types: down, tick, add "Buy milk" (with a typo fixed by
# backspace), up, delete, quit
DEMO_KEYS = "j a" + "Buy mlk" + "\x7f\x7f" + "ilk\n" + "k" + "d" + "q"


def demo() -> None:
    """Run the app in a pseudo-terminal and type keys into it.

    A pty is a pair of file descriptors that behaves like a terminal: the
    child sees a real terminal on its stdin/stdout, the parent holds the other
    end and can read the screen output and write keystrokes (this is how
    terminal emulators, ssh and tmux work)."""
    import fcntl
    import pty
    import select
    import struct
    import termios

    rd, wr = os.pipe()          # Side channel for the screenshot
    pid, fd = pty.fork()
    if pid == 0:                # Child: stdin/stdout are the pty now
        os.close(rd)
        os.environ["TERM"] = "xterm-256color"
        # Set the terminal size: rows, columns (pixel sizes unused)
        fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack("HHHH", 11, 44, 0, 0))
        try:
            shot = curses.wrapper(main)
            os.write(wr, "\n".join(shot).encode())
        finally:
            os._exit(0)         # Don't run the parent's code in the child

    os.close(wr)
    sent = False
    while True:
        # Keep reading the child's output, or it blocks when the pty is full
        ready, _, _ = select.select([fd], [], [], 0.3)
        if not ready:           # Quiet: first screen is drawn
            if not sent:
                os.write(fd, DEMO_KEYS.encode())  # "Typing"
                sent = True
            continue
        try:
            if not os.read(fd, 4096):
                break
        except OSError:         # EIO: the child closed the terminal
            break
    os.waitpid(pid, 0)
    print(f"Typed: {DEMO_KEYS!r}\n")
    print(os.read(rd, 65536).decode())


if __name__ == "__main__":
    print("=== Curses TUI Kata ===\n")
    if sys.argv[1:] == ["tui"]:
        curses.wrapper(main)
    else:
        demo()
