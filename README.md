# Shojy's Dalamud plugins

A custom plugin repository for [Dalamud](https://github.com/goatcorp/Dalamud), for Final Fantasy XIV.

## Installing

1. In game, type `/xlsettings` and open the **Experimental** tab.
2. Under **Custom Plugin Repositories**, paste this address, press **+**, then save:

   ```
   https://raw.githubusercontent.com/shojys-mods/dalamud-plugins/main/repo.json
   ```

3. Type `/xlplugins` and search for the plugin you want.

These plugins are not reviewed by the Dalamud team. Please report problems on the plugin's own page, below.

## Plugins

| Plugin | What it does |
|---|---|
| [Harvester](https://github.com/shojys-mods/harvester) | Plans gathering rotations, and performs them when asked. |
| [Unified Hotbars](https://github.com/shojys-mods/unified-hotbars) | Keeps hotbars in step between your characters. |

## Maintaining

`repo.json` is written by `Update-Listing.ps1` from each plugin's latest GitHub release. Do not edit it by hand.

- **After a plugin release:** run **Update listing** from the Actions tab, or wait up to six hours or so. GitHub stops the
  timer after 60 days without activity here.
- **To add a plugin:** add it to `plugins.json` and to the table above. Its repository must be public, and its latest
  release must have `latest.zip` and the plugin's manifest (the only `.json` file) attached.
- **Never rename or move this repository, its `main` branch or `repo.json`.** Dalamud ties each installed plugin to the
  exact address, so anyone who has one would stop getting updates.

## Licence

[MIT](LICENSE). Each plugin has its own licence, in its own repository.
