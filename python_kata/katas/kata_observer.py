# Kata: Observer Pattern - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+
# - No external dependencies
#
# IMPORTS:
# - weakref: WeakSet / WeakMethod so subjects don't keep observers alive
# - collections: defaultdict for the event bus
# - typing: Protocol for the observer interface
#
# The observer pattern lets a subject notify many listeners about changes
# without knowing who they are. In Python you'll mostly see the callback
# flavor (store callables), but the classic interface flavor is shown too.
# Memory caveat: a strong reference from subject to observer keeps the
# observer alive forever - the Python analog of the C++ weak_ptr version.
#
# Key concepts:
# - Classic observer: Protocol interface + attach/detach/notify
# - Weak references: observers disappear when no one else uses them
# - Callback-based events: any callable, unsubscribe via returned handle
# - Event bus: topic -> handlers (publish/subscribe)
# - Property-based observation: notify on attribute change

import gc
import weakref
from collections import defaultdict
from collections.abc import Callable
from typing import Protocol


# === Classic observer with weak references ===
class Observer(Protocol):
    def update(self, temperature: float) -> None: ...


class WeatherStation:
    def __init__(self) -> None:
        # WeakSet drops entries automatically when the observer is garbage collected
        self._observers: weakref.WeakSet[Observer] = weakref.WeakSet()
        self._temperature = 0.0

    def attach(self, obs: Observer) -> None:
        self._observers.add(obs)

    def detach(self, obs: Observer) -> None:
        self._observers.discard(obs)

    # === Property-based notification ===
    @property
    def temperature(self) -> float:
        return self._temperature

    @temperature.setter
    def temperature(self, value: float) -> None:
        self._temperature = value
        for obs in list(self._observers):  # Copy: observers may detach while notified
            obs.update(value)

    def observer_count(self) -> int:
        return len(self._observers)


class Display:
    def __init__(self, name: str) -> None:
        self.name = name

    def update(self, temperature: float) -> None:
        print(f"  [{self.name}] temperature is now {temperature}°C")


class Alarm:
    def __init__(self, threshold: float) -> None:
        self.threshold = threshold

    def update(self, temperature: float) -> None:
        if temperature > self.threshold:
            print(f"  [Alarm] {temperature}°C exceeds {self.threshold}°C!")


# === Callback-based event ===
class Event[T]:
    """A signal: subscribe callables, emit values. Returns an unsubscribe function."""

    def __init__(self) -> None:
        self._handlers: list[Callable[[T], None]] = []

    def subscribe(self, handler: Callable[[T], None]) -> Callable[[], None]:
        self._handlers.append(handler)
        return lambda: self._handlers.remove(handler)

    def emit(self, value: T) -> None:
        for handler in list(self._handlers):
            handler(value)


# === Event bus (pub/sub by topic) ===
class EventBus:
    def __init__(self) -> None:
        self._subs: defaultdict[str, list[Callable[..., None]]] = defaultdict(list)

    def on(self, topic: str) -> Callable[[Callable[..., None]], Callable[..., None]]:
        # Used as a decorator: @bus.on("user.created")
        def register(handler: Callable[..., None]) -> Callable[..., None]:
            self._subs[topic].append(handler)
            return handler

        return register

    def publish(self, topic: str, **payload: object) -> int:
        for handler in self._subs.get(topic, []):
            handler(**payload)
        return len(self._subs.get(topic, []))


def main() -> None:
    print("=== Observer Pattern Kata ===\n")

    print("--- Classic observer ---")
    station = WeatherStation()
    lobby, alarm = Display("Lobby"), Alarm(30)
    station.attach(lobby)
    station.attach(alarm)
    station.temperature = 25
    station.temperature = 35
    station.detach(alarm)
    station.temperature = 40
    print()

    print("--- Weak references ---")
    temp_display = Display("Temporary")
    station.attach(temp_display)
    print(f"  observers: {station.observer_count()}")
    del temp_display  # Last strong reference gone
    gc.collect()  # CPython frees immediately via refcounting; collect() for other impls
    print(f"  observers after del: {station.observer_count()}\n")

    print("--- Callback events ---")
    on_click: Event[tuple[int, int]] = Event()
    log: list[tuple[int, int]] = []
    unsubscribe_print = on_click.subscribe(lambda pos: print(f"  clicked at {pos}"))
    on_click.subscribe(log.append)  # Any callable works, including bound methods
    on_click.emit((10, 20))
    unsubscribe_print()
    on_click.emit((30, 40))
    print(f"  log received both: {log}\n")

    print("--- Event bus ---")
    bus = EventBus()

    @bus.on("user.created")
    def send_welcome(name: str, **_: object) -> None:
        print(f"  email: welcome {name}!")

    @bus.on("user.created")
    def audit(name: str, role: str = "user") -> None:
        print(f"  audit: created {name} as {role}")

    n = bus.publish("user.created", name="alice", role="admin")
    print(f"  delivered to {n} handlers; unknown topic -> {bus.publish('nope')} handlers")


if __name__ == "__main__":
    main()
