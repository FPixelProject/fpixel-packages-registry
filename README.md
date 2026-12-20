# fpixel-packages-registry

Remote GitHub package-registry voor FPixel v3, beheerd met [`fpixel-packages-cli`](https://github.com/FPixelProject/fpixel-packages-cli) en direct uitgelezen door `fpixel-launcher`.

## EULA-veilige opzet
Deze repository bevat **géén** Minecraft `client.jar`, assets of andere Mojang-binaries.
- `fpixel-minecraft-base` bevat uitsluitend de officiële Mojang manifest-verwijzing voor versie **`26.3`** en patch-hooks.
- `fpixel-package-loader` wordt door de launcher lokaal bovenop de door de speler/Mojang opgehaalde base-versie geladen.

## Structuur
```text
registry.json
packages/
├── fpixel-minecraft-base/
│   ├── fpixel-package.json
│   ├── metadata.json
│   └── releases/26.3.0.json
└── fpixel-package-loader/
    ├── fpixel-package.json
    ├── metadata.json
    └── releases/0.1.0.json
```
