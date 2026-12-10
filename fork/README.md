# Remote Desktop

Joshua's fork of [RustDesk](https://github.com/rustdesk/rustdesk), with a redesigned Mac and iPhone interface.

## Branches

- `main`: Remote Desktop. Everything we ship.
- `master`: untouched mirror of RustDesk's master. Not used for builds.

## Staying current with RustDesk

```
fork/sync-upstream.sh --check   # is there a new RustDesk release?
fork/sync-upstream.sh           # merge it, rebuild, and publish if everything passes
```

We follow RustDesk's release tags, not their in-progress master. The script merges a release into `sync/<version>`, regenerates the Rust to Dart bridge, builds the Rust core and the Mac app, signs it, and only then moves `main` forward and pushes. If the merge conflicts, `main` is left alone and the script lists the files.

## Keeping merges easy

Our changes are kept to a few places, so upstream updates rarely touch them:

- `flutter/lib/common.dart`: the `Sys` colors and the `MyTheme` theme
- `flutter/lib/common/widgets/sys.dart`: shared components (Plate, SysIconButton, NoticePlate, StatusDot)
- `src/fork.rs`: the display name, "Remote Desktop"
- Restyled screens: desktop home, connection page, peer tabs, settings, tab bar, remote toolbar, mobile connect

When fixing the look, change the shared pieces, not single screens.

## Name

People see "Remote Desktop". Internally the app is still named RustDesk, because that name sets the settings folder, the device ID, the background service and the install paths. Changing it would give every install a new ID.
