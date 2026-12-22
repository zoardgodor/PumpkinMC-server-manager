function pumpkind
    if test (uname -s) != "Linux"
        echo "Use linux to run this script."
        exit
    end
    set -l archi (uname -m)
    set -l asset

    switch $archi
        case "x86_64"
            set asset "pumpkin-X64-Linux"
        case aarch64 arm64
            set asset "pumpkin-ARM64-Linux"
        case "*"
            echo "Unsupported architecture: $archi"
            exit
        end
        if not type -q curl
            read -P "curl is not installed. Do you want to install it now? (y/n): " response
            if test "$response" = "y"
                if type -q apt
                    sudo apt update && sudo apt install curl -y
                else if type -q dnf
                    sudo dnf install curl -y
                else if type -q pacman
                    sudo pacman -S curl
                else
                    echo "Error during installation. Please install curl manually."
                    exit
                end
            else
                echo "Please install curl manually"
                exit
            end
        end
        if type -q ldd
            if ldd --version 2>&1 | string match -qi '*musl*'
                echo "Please install glibc to use PumpkinMC."
                exit
            end
        end
        
        set ofile (path dirname (status filename))/pumpkin

        if test -f $ofile
            read -P "PumpkinMC is already installed. Do you want to overwrite it? (y/n): " over
            if test "$over" != "y"
                exit
            end
        end

        echo "Downloading PumpkinMC for $archi..."
        if not curl -fL "https://github.com/Pumpkin-MC/Pumpkin/releases/latest/download/$asset" -o $ofile
            echo "Error downloading PumpkinMC. Please try again later."
            exit
        end
        chmod +x $ofile
        echo "PumpkinMC has been downloaded"
end

function tmux1
    if not type -q tmux
        read -P "tmux is not installed. Do you want to install it now? (y/n): " tmux
        if test "$tmux" = "y"
            if type -q apt
                sudo apt update && sudo apt install tmux -y
            else if type -q dnf
                sudo dnf install tmux -y
            else if type -q pacman
                sudo pacman -S tmux
            else
                echo "Error during installation. Please install tmux manually."
                exit
            end
        else
            echo "Please install tmux manually"
            exit
        end
    end
end

switch $argv[1]
    case "--help" "-h"
        echo "Usage: fish pmcm.fish [options]"
        echo "Options:"
        echo "  --help, -h      Show this help message"
        echo "  --install-pumpkin, -ip  Install PumpkinMC"
        echo "  --start, -s    Start PumpkinMC"
        echo "  --stop, -st    Stop PumpkinMC"
        echo "  --restart, -r  Restart PumpkinMC"
        echo "  --send-command, -sc   Send a command to the server. Usage: fish pmcm.fish -sc "[COMMAND]""
        echo "  --status, -sta Show the status of PumpkinMC"
        echo "  --open-console, -oc Open the console of PumpkinMC"
        echo "  --kill, -k     Kill the PumpkinMC server. Use only if the server is not responding"
        echo "  --settings, -set Open server settings file in nano"
        echo "  --reset, -res Reset the selected part of the server."
        echo "  --update, -u Update PumpkinMC to the latest version"
        echo "  --pumpkin-version, -pv Show PumpkinMC and Minecraft versions"
        echo "  --clear-logs, -cl Delete the logs folder"
        echo "  --delete, -d    Delete every the server files and settings. Everything will be deleted."
        echo "  --pinggy, -pg   Start a pinggy tunnel for the server with ssh. With this, others can connect to your server without port forwarding."
        exit
    case "--install-pumpkin" "-ip"
        pumpkind
        exit
    case "--start" "-s"
        tmux1
        if tmux has-session -t pumpkin 2>/dev/null
            echo "PumpkinMC is already running."
            exit
        end
        set ofile (path dirname (status filename))/pumpkin
        if not test -f "$ofile"
            echo "PumpkinMC is not installed. Please use -ip option to install it"
            exit
        end
        tmux new-session -d -s pumpkin "$ofile" >/dev/null 2>&1
        echo "PumpkinMC has been started"
        exit
    case "--stop" "-st"
        tmux1
        if not tmux send-keys -t pumpkin "stop" C-m
            echo "PumpkinMC is not running."
            exit
        end
        echo "PumpkinMC has been stopped"
        exit
    case "--restart" "-r"
    tmux1
        set ofile (path dirname (status filename))/pumpkin
        if not test -f "$ofile"
            echo "PumpkinMC is not installed. Please use -ip option to install it"
            exit
        end
        if not tmux send-keys -t pumpkin "stop" C-m
            echo "PumpkinMC is not running."
            exit
        end
        sleep 5
        tmux new-session -d -s pumpkin "$ofile" >/dev/null 2>&1
        echo "PumpkinMC has been restarted"
        exit
    case "--send-command" "-sc"
        if test -z "$argv[2]"
            echo "Please provide a command to send to the server."
            exit
        end
        tmux1
        if tmux has-session -t pumpkin 2>/dev/null
        tmux send-keys -t pumpkin "$argv[2]" C-m
        echo "Command sent to PumpkinMC: $argv[2]"
        exit
        else
            echo "PumpkinMC is not running."
        end
    case "--status" "-sta"
        if tmux has-session -t pumpkin 2>/dev/null
            echo "PumpkinMC is running."
        else
            echo "PumpkinMC is not running."
        end
    case "--open-console" "-oc"
        tmux1
        if tmux has-session -t pumpkin 2>/dev/null
            echo "To leave the console, press Ctrl+B, then D."
            sleep 3
            read -P "Press Enter to open the console..."
            tmux attach-session -t pumpkin
        else
            echo "PumpkinMC is not running."
        end
    case "--kill" "-k"
        tmux1
        if tmux has-session -t pumpkin 2>/dev/null
            read -P "Are you sure you want to kill PumpkinMC? This may cause data corruption. (y/n): " kill
            if test "$kill" != "y"
                echo "Kill operation cancelled."
                exit
            end
            set panepid (tmux list-panes -t pumpkin -F '#{pane_pid}' | head -n 1)
            if test -n "$panepid"
                set pane_pgid (ps -o pgid= -p $panepid | string trim)
                if test "$pane_pgid" = "$panepid"
                    command kill -KILL -- -$pane_pgid 2>/dev/null
                else
                    command kill -KILL $panepid 2>/dev/null
                end
            end
            tmux kill-session -t pumpkin
            echo "PumpkinMC has been killed."
            exit
        else
            echo "PumpkinMC is not running."
        end
    case "--settings" "-set"
        if not type -q nano
            read -P "nano is not installed. Do you want to install it now? (y/n): " nano
            if test "$nano" = "y"
                if type -q apt
                    sudo apt update && sudo apt install nano -y
                else if type -q dnf
                    sudo dnf install nano -y
                else if type -q pacman
                    sudo pacman -S nano
                else
                    echo "Failed to install nano. Please install it manually."
                    exit
                end
            else
                echo "Please install nano manually."
                exit
            end
        end
        set pumpkintoml (path dirname (status filename))/pumpkin.toml
        if not test -f "$pumpkintoml"
            echo "PumpkinMC settings file not found."
            exit
        end
        nano "$pumpkintoml"
    case "--reset" "-res"
    if tmux has-session -t pumpkin 2>/dev/null
        echo "PumpkinMC is currently running. Please stop the server before resetting."
        exit
    end
        echo "1. Full Reset (Deletes all server files and settings and reinstalls PumpkinMC)"
        echo "2. Reset Settings (Deletes the pumpkin.toml file)"
        echo "3. Reset World (Deletes the world folder)"
        read -P "Please select an option (1-3) or enter 'q' to cancel: " reset
        if test -z "$reset"
            echo "No option selected. Exiting."
            exit
        end
        switch $reset
            case "1"
                rm -rf (path dirname (status filename))/pumpkin.toml (path dirname (status filename))/world (path dirname (status filename))/data (path dirname (status filename))/logs (path dirname (status filename))/plugins (path dirname (status filename))/nethernet-key.der (path dirname (status filename))/pumpkin
                echo "All server files have been deleted. Reinstalling PumpkinMC..."
                pumpkind
                echo "Done"
            case "2"
                rm -f (path dirname (status filename))/pumpkin.toml
                echo "PumpkinMC settings file has been deleted."
                echo "Starting PumpkinMC will create a new settings file."
            case "3"
                rm -rf (path dirname (status filename))/world
                echo "PumpkinMC world folder has been deleted."
            case "q"
                echo "Exiting..."
                exit
            case "*"
                echo "Exiting..."
                exit
            end
    case "--update" "-u"
        if test -f (path dirname (status filename))/pumpkin
            echo "PumpkinMC is already installed. Updating to the latest version..."
        else
            echo "PumpkinMC is not installed. Installing the latest version..."
        end
        if tmux has-session -t pumpkin 2>/dev/null
            echo "PumpkinMC is currently running. Please stop the server before updating."
            exit
        end
        echo "Updating PumpkinMC to the latest version..."
        rm -f (path dirname (status filename))/pumpkin
        pumpkind
        echo "PumpkinMC has been updated to the latest version."
    case "--pumpkin-version" "-pv"
        set ofile (path dirname (status filename))/pumpkin
        if not test -f "$ofile"
            echo "PumpkinMC is not installed. Please use -ip option to install it"
            exit
        end
        set pumpkinv
        set minecraftv
        set scriptdir (path dirname (status filename))
        set logfile "$scriptdir/logs/latest.log"
        if not test -f "$logfile"; and test -f logs/latest.log
            set logfile logs/latest.log
        end
        if test -f "$logfile"
            while read -l line
                if test -z "$pumpkinv"; and string match -qi '*pumpkin*' -- "$line"
                    set pumpkinv (string match -r '[0-9]+\.[0-9]+(\.[0-9]+)?(\+[0-9]+(\.[0-9]+)?-[0-9]+(\.[0-9]+)?)?' -- "$line" | head -n 1)
                end
                if test -z "$minecraftv"
                    set minecraftv (string match -ri 'minecraft[^0-9]*([0-9]+\.[0-9]+(\.[0-9]+)?)' -- "$line" | head -n 1)
                end
            end < "$logfile"
        end
        if test -z "$minecraftv"; and test -n "$pumpkinv"
            set minecraftv (string match -r '[0-9]+\.[0-9]+-[0-9]+\.[0-9]+' -- "$pumpkinv" | head -n 1)
        end
        if test -n "$pumpkinv"
            echo "Installed PumpkinMC version: $pumpkinv"
        else
            echo "Installed PumpkinMC version: unavailable in logs. Please start the server at least once to generate the logs."
        end
        if test -n "$minecraftv"
            echo "Minecraft version: $minecraftv"
        else
            echo "Minecraft version: unavailable in logs. Please start the server at least once to generate the logs."
        end
    case "--clear-logs" "-cl"
        if tmux has-session -t pumpkin 2>/dev/null
            echo "PumpkinMC is currently running. Please stop the server before clearing logs."
            exit
        end
        rm -rf (path dirname (status filename))/logs
        echo "Logs folder has been deleted."
    case "--delete" "-d"
        if tmux has-session -t pumpkin 2>/dev/null
            echo "PumpkinMC is currently running. Please stop the server before deleting."
            exit
        end
        read -P "Are you sure you want to delete all server files and settings? This action cannot be undone. (y/n): " delete
        if test "$delete" != "y"
            echo "Delete operation cancelled."
            exit
        end
        rm -rf (path dirname (status filename))/pumpkin.toml (path dirname (status filename))/world (path dirname (status filename))/data (path dirname (status filename))/logs (path dirname (status filename))/plugins (path dirname (status filename))/nethernet-key.der (path dirname (status filename))/pumpkin
        echo "All server files and settings have been deleted."
    case "--pinggy" "-pg"
        if not type -q ssh
            read -P "ssh is not installed. Do you want to install it now? (y/n): " ssh
            if test "$ssh" = "y"
                if type -q apt
                    sudo apt update && sudo apt install openssh-client -y
                else if type -q dnf
                    sudo dnf install openssh-clients -y
                else if type -q pacman
                    sudo pacman -S openssh
                else
                    echo "Failed to install ssh. Please install it manually."
                exit
                end
            else
                echo "Please install ssh manually."
                exit
            end
        end
        clear
        echo "Do not close this terminal window. Otherwise, the tunnel will be stopped."
        echo ""
        echo "The tunnel are going to turn off after 60 minutes. You can restart it, but you will get a new address."
        echo ""
        echo "This will start a tcp tunnel on port 25565, but bedrock players will not be able to connect."
        
        sleep 2

        echo ""
        echo "First, you will need to enter yes, if it asks you to confirm the authenticity of the host."
        echo ""
echo "Share the adress that appears after 'tcp://'"
        sleep 1

        read -P "Press Enter to continue..."
        ssh -p 443 -R0:127.0.0.1:25565 tcp@free.pinggy.io
    case "*"
        echo "Unknown option: $argv[1]"
        echo ""
        echo "Please use --help or -h to see the available options."
end
