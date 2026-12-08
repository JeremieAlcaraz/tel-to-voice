# tel-to-voice

A tiny macOS proxy app that opens `tel:` links in **Google Voice** instead of the Phone app.

Built entirely from the command line with Swift Package Manager: **no Xcode needed**.

## Why

Click a phone number in Notion, Slack or Mail, and macOS hands the `tel:` link to the Phone app. Google Voice lives in the browser, and browsers can't register as system-wide `tel:` handlers:

```bash
utiluti url list tel --bundle-id
# typically: com.apple.mobilephone (no other candidate)
```

So tel-to-voice registers itself as the `tel:` handler, turns the number into a Google Voice URL, opens it in your default browser, and quits.

```
Notion / Slack / Mail
    ↓ click on tel:+33...
macOS LaunchServices
    ↓ finds the tel: handler
TelToVoice.app
    ↓ builds https://voice.google.com/u/0/calls?a=nc,+33...
Default browser → Google Voice places the call
```

## Install (2 minutes)

Requirements: macOS 13+, Command Line Tools (`xcode-select --install`) and [`utiluti`](https://github.com/scriptingosx/utiluti) (provided by the Nix dev shell).

```bash
make build && make install && make config && make test
```

| Step | What it does |
|---|---|
| `make build` | Compiles with Swift Package Manager and creates the `.app` bundle |
| `make install` | Copies `TelToVoice.app` to `/Applications` |
| `make config` | Sets the app as the default `tel:` handler |
| `make test` | Opens `tel:+33123456789` to check that Google Voice opens |

## Customize

- **Another Google account:** in `Sources/TelToVoice/main.swift`, change `u/0` to `u/1`, `u/2`… in the Google Voice URL.
- **Your own bundle identifier:** change `BUNDLE_ID` in `build-cli.sh`, rebuild, then `utiluti url set tel <your.bundle.id>`.

## Troubleshooting

- **"Developer cannot be verified"** on first launch: System Settings → Privacy & Security → *Open Anyway*, or `xattr -d com.apple.quarantine /Applications/TelToVoice.app`.
- **See the logs:** run `/Applications/TelToVoice.app/Contents/MacOS/TelToVoice` from a terminal, then `open "tel:+33123456789"`.
- **`utiluti` not found:** run `nix develop` (or `direnv allow` with `use flake`).

## Development

```bash
nix develop                 # dev shell with utiluti
swift build -c release      # binary in .build/release/TelToVoice
./build-cli.sh              # binary + .app bundle
```

## Ideas

- Custom icon
- Pick between several VoIP services (WhatsApp, Skype…)
- Automatic international number formatting

## License

[MIT](LICENSE)
