# Connect a foreground job to your wallpaper

Enable the plugin using the [three-job demo](README.md#light-the-signal-lamps). Run the wrapper on the desktop where the wallpaper is visible. Choose any mapping you like.

| Slot | Example job | Lantern Deep | Scarlet Raven | Cinder Sky |
| --- | --- | --- | --- | --- |
| violet | Plan | Mainmast | Left banner | Left lamp |
| amber | Build | Foremast | Middle banner | Middle lamp |
| teal | Review | Bowsprit | Right banner | Right lamp |

## Wrap one task

Keep the extracted folder in a permanent location. From that folder, print the full wrapper path.

```bash
realpath ./cinder-run
```

In your task runner, set the executable to `bash`. Put the absolute path from above and the slot before the original executable and arguments. This example runs a test job from a project with a Makefile.

```bash
bash "/path/to/cinder-run" teal make test
```

For a shell hook that receives the job as arguments, save this as a script, change the path, and use it as the job launcher.

```bash
#!/usr/bin/env bash
exec bash "/path/to/cinder-run" amber "$@"
```

The command must stay in the foreground for the duration of the job. For an interactive agent, wrap its individual task command. Wrapping an entire chat lights the signal while the chat waits for input. For a remote task, wrap the local client that waits for it.

## How it works

The wrapper holds a shared file lock in `$XDG_RUNTIME_DIR` and returns the job’s exit code. Overlapping jobs in a slot share the signal until the last exits. The plugin samples locks roughly every 1.2 seconds, so brief tasks may pass unseen. Idle lock files can remain. The indicator conveys activity only. No agent output, credentials or network endpoint is needed.

Lantern Deep 1.0, Scarlet Raven 1.1 and Cinder Sky 1.1 use the same three locks. Enable each theme’s plugin once. Keep one wrapper path in your job launcher even when you switch themes.

To stop signalling, remove the wrapper prefix from your command. To turn off the overlay run `omarchy-plugin-disable nismerf.cinder-sky`.
