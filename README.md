# PumpkinMC-server-manager
PumpkinMC server manager written in fish

You need to install these:

Debian:
```bash
sudo apt update && sudo apt install curl tmux fish nano -y
```

Fedora
```bash
sudo dnf install curl tmux fish nano -y
```

Arch
```bash
sudo pacman -S curl tmux fish nano
```

## Usage:

Make it executable:
```bash
chmod +x pmcm.fish
```

Execute:
```bash
fish pmcm.fish [option]
```

## Options:

*--help, -h*

Show a help message

*--install-pumpkin, -ip*

Install PumpkinMC. Downloads the PumpkinMC linux binary from github.

*--start, -s*

Start the MC server with tmux

*--stop, -st*

Stop the PumpkinMC server

*--restart, -r  Restart PumpkinMC

Restart the server

*--send-command, -sc*

You can use this to send a command to the server. If the command produces any output, the script will not display it.

Usage: fish pmcm.fish -sc "COMMAND"
(Always enclose the command in quotation marks (""))

*--status, -sta*

It displays whether the server is running.

*--open-console, -oc*

It will open the console of the server. If you want to exit from the console, Press CTRL+B then D. If you press CTRL+C, the server will stop.

*--kill, -k*

Kill the PumpkinMC server. Use only if the server is not responding.

*--settings, -set*

Open server settings file in nano. (pumpkin.toml)

*--reset, -res*

Reset the selected part of the server.

It will ask what you want to reset: the entire server, the world folder, or the settings.

*--update, -u*

Update PumpkinMC to the latest version.

*--pumpkin-version, -pv*

Show PumpkinMC and Minecraft version.

You need to start the server at least once for the script to be able to show this. If you run it after an update but haven't started the server since then, it will show the old version.

*--clear-logs, -cl*

Delete the logs folder. Use this to free up some space

*--delete, -d*

Delete every server files and settings. Everything will be deleted

*--pinggy, -pg*

Start a tcp pinggy tunnel for the server with ssh. With this, others can connect to your server without port forwarding.

The tunnel are going to turn off after 60 minutes. You can restart it, but you will get a new address.

This will start a tcp tunnel on port 25565, but bedrock players will not be able to connect.

## About

This script is created by Zoárd Gódor

PumpkinMC website: https://pumpkinmc.org/