# Kata: GUI with tkinter - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+ with Tk (Debian/Ubuntu: sudo apt install python3-tk)
#
# One window with the common controls. Every control writes what you did to
# the log box at the bottom. By default the kata clicks/types itself, prints
# the log and closes. To use it yourself:
#
#   python3 kata_30_gui_tkinter.py gui
#
# Key concepts:
# - Build widgets, then mainloop() waits for events and calls your callbacks
# - Every widget has a parent; grid(row, column) places it inside that parent
# - Tk variables (StringVar, IntVar, BooleanVar) hold a control's value:
#   var.get() reads it, var.set() changes the control
# - command=fn for buttons and friends, widget.bind("<Event>", fn) for the rest
# - after(ms, fn) runs fn later on the GUI thread (timers)
#
# THEORY
#
# Event-driven programming
#   A GUI inverts control: you don't call the steps in order. You register
#   callbacks and hand control to the event loop (mainloop), which waits for
#   events (clicks, keys, redraw requests, timers) and calls your code. The
#   same idea as the observer (kata 22) and asyncio (kata 27).
#
# Never block the loop
#   While a callback runs, nothing redraws and no clicks are handled: the
#   window "freezes". Split long work into pieces with after(), or run it in a
#   thread (kata 26) and pass results back through a queue that an after()
#   timer polls. Only the main thread may touch Tk widgets.
#
# What tkinter is
#   A Python wrapper around Tcl/Tk: tkinter embeds a Tcl interpreter and turns
#   each widget call into a Tcl command. tk.* are the classic widgets; ttk.*
#   are themed widgets that look native and are styled with ttk.Style.
#
# The widget tree
#   Every widget has a parent, back to the root Tk() window. Destroying a
#   parent destroys all its children. Frames group widgets into sub-layouts.
#
# Geometry managers
#   pack stacks widgets along a side, grid places them in rows and columns,
#   place uses exact coordinates. Never mix pack and grid in the same parent.
#   sticky= stretches a widget inside its cell; columnconfigure/rowconfigure
#   weight= decides who gets extra space when the window grows.
#
# Tk variables
#   StringVar/IntVar/BooleanVar are really Tcl variables. A widget bound to one
#   updates in both directions: change the widget and the variable changes,
#   call set() and the widget changes. var.trace_add("write", fn) runs fn on
#   every change, a built-in observer.
#
# Events
#   Pattern format <Modifier-Type-Detail>: <Button-1>, <Control-q>, <Return>.
#   <<Double brackets>> are virtual events that widgets generate themselves. A
#   bind() callback gets an Event object (e.widget, e.x, e.keysym); a command=
#   callback gets no arguments.
#
# Callbacks made in a loop
#   Watch out for late binding (kata 06): `command=lambda: say(s)` in a loop
#   would always see the last s. The radio buttons here avoid that by reading
#   size.get(); otherwise use lambda s=s: ...
#
# Other toolkits
#   PySide6/PyQt (large, professional), Kivy (touch), Dear PyGui, or a web UI
#   served by Python (kata 29).

import sys
import tkinter as tk
from tkinter import messagebox, ttk

root = tk.Tk()
root.title("Controls kata")

log = tk.Text(root, height=8, width=50)  # Multi-line text box


def say(msg: str) -> None:
    log.insert("end", msg + "\n")  # "end" = after the last character
    log.see("end")  # Scroll to it


# Label + Entry: one line of text input
name = tk.StringVar(value="Alice")
ttk.Label(root, text="Name:").grid(row=0, column=0, sticky="w")
entry = ttk.Entry(root, textvariable=name)
entry.grid(row=0, column=1, sticky="ew")
entry.bind("<Return>", lambda e: say(f"Enter pressed: {name.get()}"))  # bind gets an event

# Button: command callback takes no arguments
greet = ttk.Button(root, text="Greet", command=lambda: say(f"Hello, {name.get()}!"))
greet.grid(row=0, column=2)

# Checkbutton: on/off
dark = tk.BooleanVar()
ttk.Checkbutton(root, text="Dark mode", variable=dark,
                command=lambda: say(f"dark = {dark.get()}")).grid(row=1, column=0, sticky="w")

# Radiobuttons: pick one, they share a variable
size = tk.StringVar(value="M")
for col, s in enumerate("SML", start=1):
    ttk.Radiobutton(root, text=s, value=s, variable=size,
                    command=lambda: say(f"size = {size.get()}")).grid(row=1, column=col, sticky="w")

# Combobox: dropdown list
color = ttk.Combobox(root, values=["red", "green", "blue"], state="readonly")
color.current(0)
color.grid(row=2, column=1, sticky="ew")
color.bind("<<ComboboxSelected>>", lambda e: say(f"color = {color.get()}"))  # <<virtual event>>
ttk.Label(root, text="Color:").grid(row=2, column=0, sticky="w")

# Scale (slider) + Spinbox: numbers
volume = tk.IntVar(value=50)
ttk.Label(root, text="Volume:").grid(row=3, column=0, sticky="w")
ttk.Scale(root, from_=0, to=100, variable=volume,
          command=lambda v: say(f"volume = {float(v):.0f}")).grid(row=3, column=1, sticky="ew")
count = tk.IntVar(value=1)
ttk.Spinbox(root, from_=1, to=10, textvariable=count, width=4,
            command=lambda: say(f"count = {count.get()}")).grid(row=3, column=2)

# Listbox: list of items, react to selection
fruits = tk.Listbox(root, height=3)
for f in ["apple", "banana", "cherry"]:
    fruits.insert("end", f)
fruits.grid(row=4, column=1, sticky="ew")
fruits.bind("<<ListboxSelect>>", lambda e: say(f"picked {fruits.get(fruits.curselection())}")
            if fruits.curselection() else None)
ttk.Label(root, text="Fruit:").grid(row=4, column=0, sticky="nw")


# Dialog: messagebox blocks until the user answers
def ask() -> None:
    ok = messagebox.askyesno("Question", "Clear the log?")
    if ok:
        log.delete("1.0", "end")  # "1.0" = line 1, char 0


ttk.Button(root, text="Clear...", command=ask).grid(row=4, column=2, sticky="n")

log.grid(row=5, column=0, columnspan=3, sticky="nsew", pady=(8, 0))
root.columnconfigure(1, weight=1)  # Column 1 and the log grow with the window
root.rowconfigure(5, weight=1)


# Keyboard shortcut on the whole window
root.bind("<Control-q>", lambda e: root.destroy())


def demo() -> None:
    """Drive the controls from code, like a user would."""
    name.set("Bob")                          # Typing = setting the variable
    greet.invoke()                           # Click a button from code
    dark.set(True); say(f"dark = {dark.get()}")  # .set() does NOT call command=
    size.set("L"); say(f"size = {size.get()}")
    color.current(2); color.event_generate("<<ComboboxSelected>>")
    volume.set(80); say(f"volume = {volume.get()}")
    fruits.selection_set(1); fruits.event_generate("<<ListboxSelect>>")
    root.update()                            # Process pending events now
    print(log.get("1.0", "end").strip())
    root.after(1000, root.destroy)           # Timer: close after 1 s


if __name__ == "__main__":
    print("=== Tkinter GUI Kata ===\n")
    if sys.argv[1:] != ["gui"]:
        root.after(100, demo)  # Run once the window is up
    root.mainloop()            # Blocks until the window is closed
