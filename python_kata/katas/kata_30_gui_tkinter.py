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
