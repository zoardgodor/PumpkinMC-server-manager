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

switch $argv[1]
    case "--help" "-h"
        echo "Usage: fish pmcm.fish [options]"
        echo "Options:"
        echo "  --help, -h      Show this help message"
        echo "  --install-pumpkin, -ip  Install PumpkinMC"
        echo "  --start, -s    Start PumpkinMC"
        echo "  --stop, -st    Stop PumpkinMC"
        echo "  --restart, -r  Restart PumpkinMC"
        echo "  --send-command, -sc Send a command to the server"
        echo "  --status, -st Show the status of PumpkinMC"
        exit
    case "--install-pumpkin" "-ip"
        pumpkind
        exit
    case "--start" "-s"
        set ofile (path dirname (status filename))/pumpkin
        if not test -f "$ofile"
            echo "PumpkinMC is not installed. Please use -ip option to install it"
            exit
        end
        "$ofile" >/dev/null 2>&1 &
        echo "PumpkinMC has been started"
        exit
    case "--stop" "-st"
        if not pkill -f pumpkin
            echo "PumpkinMC is not running."
            exit
        end
        echo "PumpkinMC has been stopped"
        exit
    case "--restart" "-r"
        set ofile (path dirname (status filename))/pumpkin
        if not test -f "$ofile"
            echo "PumpkinMC is not installed. Please use -ip option to install it"
            exit
        end
        if not pkill -f pumpkin
            echo "PumpkinMC is not running."
            exit
        end
        "$ofile" >/dev/null 2>&1 &
        echo "PumpkinMC has been restarted"
        exit
end

# Jegyzetek magamnak:
# megcsinálni hgogy  a szerver ne a jelenlkegi módon álljon le, hanem stop parancsot kuldjon a console-nak.
# többi case megcsinálása
