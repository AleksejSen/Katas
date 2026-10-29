# Kata: Observer Pattern - Brief code, verbose comments
#
# A subject keeps a list of listeners and calls them when something changes.
# It doesn't need to know who they are. In Python listeners are usually just
# callables (functions, lambdas, bound methods).
#
# Key concepts:
# - subscribe(handler) adds a listener, emit(value) calls them all
# - Return an unsubscribe function so listeners can leave
# - Loop over a COPY of the list: a handler may unsubscribe while running
# - A property setter can notify on every change
# - Event bus: listeners per topic name (publish/subscribe)

from collections import defaultdict


class Event:
    def __init__(self) -> None:
        self.handlers = []

    def subscribe(self, handler):
        self.handlers.append(handler)
        return lambda: self.handlers.remove(handler)  # Call it to unsubscribe

    def emit(self, value) -> None:
        for handler in list(self.handlers):
            handler(value)


class WeatherStation:
    def __init__(self) -> None:
        self.changed = Event()
        self._temperature = 0.0

    @property
    def temperature(self) -> float:
        return self._temperature

    @temperature.setter
    def temperature(self, value: float) -> None:
        self._temperature = value
        self.changed.emit(value)  # Tell everyone


class Display:
    def __init__(self, name: str) -> None:
        self.name = name

    def update(self, temperature: float) -> None:
        print(f"  [{self.name}] {temperature}°C")


class EventBus:
    def __init__(self) -> None:
        self.topics = defaultdict(list)

    def on(self, topic: str):  # Used as a decorator: @bus.on("user.created")
        def register(handler):
            self.topics[topic].append(handler)
            return handler
        return register

    def publish(self, topic: str, **data) -> None:
        for handler in self.topics[topic]:
            handler(**data)


print("=== Observer Pattern Kata ===\n")

station = WeatherStation()
lobby = Display("Lobby")
station.changed.subscribe(lobby.update)  # Bound method as the handler
stop_alarm = station.changed.subscribe(lambda t: t > 30 and print(f"  [Alarm] {t}°C is too hot!"))
station.temperature = 25
station.temperature = 35
stop_alarm()  # Unsubscribe
print("alarm unsubscribed")
station.temperature = 40

bus = EventBus()


@bus.on("user.created")
def send_welcome(name: str) -> None:
    print(f"  email: welcome {name}!")


@bus.on("user.created")
def audit(name: str) -> None:
    print(f"  audit: created {name}")


print()
bus.publish("user.created", name="alice")
bus.publish("nobody.listens", name="bob")  # No handlers: nothing happens
