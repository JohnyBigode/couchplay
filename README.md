# CouchPlay

**One PC. Your phones. A room full of players.**

CouchPlay is my final CTeSP project at ISTEC Porto. The idea is to host party games on a PC and use phones as controllers over the same local network, without needing a dedicated controller for each player.

## Project status

- **Tested locally:** The Godot host accepted WebSocket connections and registered two browser test clients as separate players.
- **In this repository:** This public snapshot contains the Godot host project and Flutter controller starter app. The networking prototype tested locally is not in this checkout yet, so the two apps do not connect out of the box.
- **Next:** Connect the Flutter controller to the Godot host, then use a small game to test real controller input.

## Repository layout

| Folder | Role |
| --- | --- |
| [`host_godot/`](host_godot/) | Godot project for the PC host |
| [`controller_flutter/`](controller_flutter/) | Flutter project for the phone controller |

## Run the starter projects

**PC host:** Import `host_godot/project.godot` in Godot 4.7. This snapshot does not have a main scene configured yet.

**Phone controller:** With Flutter installed and a device or emulator available, run:

```sh
cd controller_flutter
flutter pub get
flutter run
```

This launches the Flutter starter screen, not a working controller yet.

## How the connection was tested

In the local prototype, the PC host listens for WebSocket connections on port `9080`. For a phone-to-PC test, both devices should be on the same local network, and the phone should connect to `ws://<PC-LAN-IP>:9080` rather than `localhost`. For the two-client test on the PC itself, two browser tabs connected to `ws://127.0.0.1:9080` and sent `JOIN` messages with different client IDs. The host logs showed two separate players.

These steps describe the local prototype and require the networking code; they do not run against the public starter checkout as-is.
