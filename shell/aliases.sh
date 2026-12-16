#!/bin/sh

#alias definitions
alias cd..="cd .."
alias gits="git status"

alias les="less"

alias quit="exit"
alias :q="exit"
alias :qa="exit"
alias :q!="exit"
alias :qw="exit"

if [ -n "$(type nvim 2>/dev/null)" ]; then
  alias vimdiff='nvim -d'
  alias vim="nvim -p"
  alias vi="nvim -p"
else
  alias vim="vim -p"
  alias vi="vim -p"
fi

alias yt-dlp='yt-dlp -o "%(title)s.%(ext)s"'
alias yt-audio='yt-dlp -o "%(title)s.%(ext)s" --extract-audio'
alias yt-mp3='yt-dlp -o "%(title)s.%(ext)s" --extract-audio --audio-format mp3'
alias music-gain="find ~/Music -iname '*.mp3' -execdir mp3gain -q -k -p {} \+"
alias music-fix="find ~/Music -print0 | xargs -P 0 -0 nice -n 19 mp3val -f -si"

alias grep="grep --color=auto"
alias ls='ls --color=auto'

alias fuck="sudo !!"
alias fu='sudo "$BASH" -c "$(history -p !!)"'

# open any file wihtout the knowledge of what type it is
alias of="xdg-open"

# sudo aliases
if [ -n "$(type sudo 2>/dev/null)" ] && [ "$USER" != 'root' ]; then
	#create sudo aliases WITHOUT leading s
	for sudo in fwupdmgr mount umount iftop iotop fsadm lvchange lvconvert lvcreate lvdisplay lvextend lvm lvmchange lvmconf lvmconfig lvmdiskscan lvmdump lvmetad lvmsadc lvmsar lvreduce lvremove lvrename lvresize lvs lvscan pvchange pvck pvcreate pvdisplay pvmove pvremove pvresize pvs pvscan vgcfgbackup vgcfgrestore vgchange vgck vgconvert vgcreate vgdisplay vgexport vgextend vgimport vgimportclone vgmerge vgmknodes vgreduce vgremove vgrename vgs vgscan vgsplit;
	do
		type "${sudo}" > /dev/null 2>&1 && alias "${sudo}"="sudo ${sudo}";
	done
	unset sudo
fi

alias pwedit="sudo vim -p /etc/{passwd,group,shadow,gshadow}"
alias cmdlist='find $(echo $PATH | tr ":" "\n") | awk -F / "{print \$NF}" | sort -u'
alias makepasswd='makepasswd --minchars=10 --maxchars=25 --count=10'
alias ssh-keygen-secure="ssh-keygen -o -a 64 -t ed25519"
alias shuttle='sshuttle --dns -r uberspace 0/0'

sync-progress() {
  local d w d0= t0=$SECONDS el rate eta
  while true; do
    read -r d w < <(awk '/^Dirty:/{d=$2} /^Writeback:/{w=$2} END{print d, w}' /proc/meminfo)
    : "${d0:=$d}"
    el=$(( SECONDS - t0 )); rate=0; eta='--'
    if (( el > 0 && d0 > d )); then
      rate=$(( (d0 - d) / el ))                       # KiB/s, average since start
      eta=$(( d / rate )); eta="$(( eta / 60 ))m$(( eta % 60 ))s"
    fi
    awk -v d="$d" -v w="$w" -v r="$rate" -v e="$eta" 'BEGIN {
      printf "\r\033[K\033[1mDirty\033[0m %8.1f MiB   \033[1mWriteback\033[0m %6.1f MiB   \033[36m%6.1f MiB/s\033[0m   ETA %s",
        d/1024, w/1024, r/1024, e }'
    sleep 2
  done
}

alias vnc-temp='x11vnc -display :0 -nap -wait 50 -noxdamage -forever -rfbauth ~/.vnc/passwd -speeds 50,1,1'

alias notify='notify-send Terminal "Process has been finished"'

# xorg
alias screen-off-x='xset -display :0.0 dpms force off'
alias screen-update-x="xrandr --auto"

# wayland:
alias pdfpc="pdfpc --wayland-workaround"
alias screen-off-wl="swayidle timeout 1 'swaymsg \"output * dpms off\"' resume 'swaymsg \"output * dpms on\"; pkill -n swayidle'"
alias use-x11="QT_QPA_PLATFORM=xcb"

# DEBIAN:
alias sag='sudo apt-get'
alias key-renew='apt-key adv --keyserver keyserver.ubuntu.com --recv-keys'
alias key-repair-all='wget -q http://archive.getdeb.net/getdeb-archive.key -O- | sudo apt-key add - '

# ARCH:
alias pacman-update='sudo pacman -Syu'
alias aur-update='yay -Syua'

# NIX:
nixpkgs-build() {
    if [ "$#" -lt 1 ]; then
        echo "Usage: nixpkgs-build <package> [parameters...]"
        return 1
    fi

    pkg=$1
    shift

    if command -v nom >/dev/null 2>&1; then
        nom build ".#$pkg" "$@"
    else
        nix build ".#$pkg" "$@"
    fi
}
alias nixpkgs-review-fast-merge='nixpkgs-review post-result && nixpkgs-review approve && nixpkgs-review merge'

# DOTFILES:
alias dotfile-update-submodules='cd ~/.dotfiles/ && git submodule foreach git pull origin HEAD'

# ESP32:
alias esp32-flash="esptool --chip esp32 -p /dev/ttyUSB? write_flash -z 0x1000"
alias esp32-mount="mpy-fuse --port /dev/ttyUSB? --baud 115200"
alias esp32-terminal="screen /dev/ttyUSB? 115200"

# TEE:
alias ttime_green="sh -c \"sleep 180 && notify-send -u critical 'The tea is ready'\" &"
alias ttime_black="sh -c \"sleep 300 && notify-send -u critical 'The tea is ready'\" &"

# IPv6 ping
if [ -d /sys/class/net ]; then
    for INTERFACE in /sys/class/net/*; do
        [ -e "$INTERFACE" ] || break # incase it is empty
        INTERFACE=$(basename "$INTERFACE")
        alias "ping-all-$INTERFACE"="ping -6 ff02::1%$INTERFACE"
        alias "ping-routes-$INTERFACE"="ping -6 ff02::2%$INTERFACE"
    done
fi

alias sort-by-size="du -hsc * | sort -hk1"
#END alias-definitions
