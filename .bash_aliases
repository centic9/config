#
#
#
#
#
#
# These settings are handled by the config-project,
# make sure to commit changes there
#
#
#
#
#
#

# Collection of useful aliases and other stuff that I usually adjust in .bashrc

function as_func() {
    apt-cache search $1 | sort
}

function asn_func() {
    apt-cache search --names-only $1 | sort
}

function au_func() {
    # also ask Akregator to persist it's database, this is a workaround for bugs
    # https://bugs.kde.org/show_bug.cgi?id=210408
    # https://bugs.kde.org/show_bug.cgi?id=199232
    # https://bugs.kde.org/show_bug.cgi?id=196633
    # https://bugs.kde.org/show_bug.cgi?id=185507
    # I didn't have a better place to put this so it is executed as part of the d-bus session
    #dbus-send --session --dest=org.kde.akregator --type=method_call /Akregator  org.kde.akregator.part.saveSettings

    # Use --allow-releaseinfo-change to accept change of source-settings
    sudo apt-get update "$@" && sudo apt-get dist-upgrade "$@"
}

function __debuild_prepare_func() {
    apt-get source "$@" && sudo apt-get build-dep "$@" && cd "$1"*/ && fakeroot debian/rules binary
}

function _usbmount() {
    #echo "Looking at $1"
    mount $1 2> /dev/null && (echo "Mounting $1 " && nautilus $1 2> /dev/null &)
}

function _usbumount() {
    #echo "Looking at $1"
    mount | grep $1 && (echo "Unmounting $1" && umount $1)
}

function _u_func() {
    # open the given file in a text editor
    # use graphical text editor 'geany' if available, otherwise 'vi'
    if [[ -x /usr/bin/geany ]]
    then
        /usr/bin/geany -l 1 "$@" &
    elif [[ -x /usr/bin/gnome-text-editor ]]
    then
        /usr/bin/gnome-text-editor "$@" &
    else
        vi "$@"
    fi
}

function __gradle_func() {
    EXISTS=0
    if [[ -f build.gradle ]];then
      EXISTS=1
    elif [[ -f build.gradle.kts ]];then
      EXISTS=1
    fi

    if [[ "${EXISTS}" -eq 0 ]];then
      echo "Did not find a file 'build.gradle(.kts)?', cannot run Gradle build"
    elif [[ -f gradlew ]]
    then
        dos2unix -q ./gradlew
        chmod a+x ./gradlew

        GRADLE_OPTS="-Xms128m -Xmx400m" nice -n 10 ./gradlew "$@"
         #| \
  #perl -pe'$m|=/BUILD .*SUCCESS/; END {exit!$m}' && \
  #(which notify-send > /dev/null && notify-send --icon=face-cool "`basename $(pwd)`: gradle $*" "Build SUCCESS" ; exit 0) || \
  #(which notify-send > /dev/null && notify-send --icon=face-crying "`basename $(pwd)`: gradle $*" "Build FAILED" ; exit 1)
    elif [[ -f ../gradlew ]]
    then
    	echo "Using gradle from parent-directory"

        dos2unix -q ../gradlew
        chmod a+x ../gradlew

        GRADLE_OPTS="-Xms128m -Xmx400m" nice -n 10 ../gradlew "$@"
         #| \
  #perl -pe'$m|=/BUILD .*SUCCESS/; END {exit!$m}' && \
  #(which notify-send > /dev/null && notify-send --icon=face-cool "`basename $(pwd)`: gradle $*" "Build SUCCESS" ; exit 0) || \
  #(which notify-send > /dev/null && notify-send --icon=face-crying "`basename $(pwd)`: gradle $*" "Build FAILED" ; exit 1)
    else
    	echo "Using global gradle as no local gradle wrapper was found"

        GRADLE_OPTS="-Xms128m -Xmx400m" nice -n 10 gradle "$@"
    #     | \
  #perl -pe'$m|=/BUILD .*SUCCESS/; END {exit!$m}' && \
  #(which notify-send > /dev/null && notify-send --icon=face-cool "`basename $(pwd)`: gradle $*" "Build SUCCESS" ; exit 0) || \
  #(which notify-send > /dev/null && notify-send --icon=face-crying "`basename $(pwd)`: gradle $*" "Build FAILED" ; exit 1)
    fi
}

function __gradle8_func() {
    export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
    export PATH=$JAVA_HOME/bin:$PATH
    java -version
    which java

    __gradle_func "$@"
}

function __gradle11_func() {
    export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
    export PATH=$JAVA_HOME/bin:$PATH
    java -version
    which java

    __gradle_func "$@"
}

function __gradle17_func() {
    export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
    export PATH=$JAVA_HOME/bin:$PATH
    java -version
    which java

    __gradle_func "$@"
}

function __gradle21_func() {
    export JAVA_HOME=/opt/jdk/21/jdk-21-ea+0.1
    export PATH=$JAVA_HOME/bin:$PATH
    java -version
    which java

    __gradle_func "$@"
}

function __gnome_open_func() {
    # there are different tools for opening files with the
    # associated application, use one that is available or
    # fail if none is found
    OPTION=

    # prefer gio as xdg-mime uses incorrect applications with
    # no way to debug why it happens
    if [[ -x /usr/bin/gio ]]; then
        TOOL=/usr/bin/gio
        OPTION="open"
    elif [[ -x /usr/bin/xdg-open ]]; then
        # see "xdg-mime" to investigate associated mime-type
        # xdg-mime query filetype test.html
        # xdg-mime query default application/xhtml+xml
        # use env-var XDG_UTILS_DEBUG_LEVEL=3 for debug-output
        TOOL=/usr/bin/xdg-open
    elif [[ -x /usr/bin/gnome-open ]]; then
        TOOL=/usr/bin/gnome-open
    elif [[ -x /usr/bin/kde-open ]]; then
        TOOL=/usr/bin/kde-open
    elif [[ -x /usr/bin/kde-open ]]; then
        TOOL=/usr/bin/kde-open5
    elif [[ -x /usr/bin/mimeopen ]]; then
        TOOL=/usr/bin/mimeopen
    else
        echo Did not find any tool for opening files "$@" according to their type
        return
    fi

    echo "Using open-tool ${TOOL} ${OPTION}"

    for i in "$@"
    do
        echo ${i}
        ${TOOL} ${OPTION} "${i}"
        sleep 1
    done
}

function __mplay_func() {
    smplayer "$@"
    # -cache-min 30 -cache 512 "$@"
    # -actions "pl_shuffle true pl_repeat true"
}

function __podman_func() {
    if [ -x /usr/bin/podman ]; then
        podman "$@"
    elif [ -x /usr/bin/docker ]; then
        docker "$@"
    else
        echo "Could not find podman or docker executable"
    fi
}

alias as="as_func"
alias asn="asn_func"
alias ap="apt-cache showpkg"
alias ai="sudo apt-get install"
alias apurge="sudo apt-get purge"
alias au="au_func"
alias lcdoff="xset dpms force off"
alias apo="apt-cache policy"
alias u="_u_func"
alias iotop="iotop -o -d 5 -P -k"
alias ll="ls -al"
alias mplay="__mplay_func"

# git aliases, http://www.catonmat.net/blog/git-aliases/
alias ga='git add'
alias gp='git push'
alias gl='git log'
alias gst='git status'
alias gd='git diff'
alias gdc='git diff --cached'
alias gm='git commit -m'
alias gma='git commit -am'
alias gb='git branch -a'
alias gco='git checkout'
alias gra='git remote add'
alias grr='git remote rm'
alias gpu='git pull'
alias gcl='git clone'
alias svndiff='svn diff --diff-cmd diff -x -uw '
alias iot='sudo iotop -d 30 -o -P -k'
alias ifwatch='sudo watch --differences=cumulative --interval=30 ifconfig'
alias usbmount='for i in b c d e f;do _usbmount /usb$i;done;mount | grep usb'
alias usbumount='for i in a b c d e f;do _usbumount /usb$i;done;mount | grep usb'
alias debuildnew='debuild "-i(.git|.svn|.travis.yml|.idea|cmake-build-debug)" -S -sa'
alias debuildexisting='debuild "-i(.git|.svn|.travis.yml|.idea|cmake-build-debug)" -S -sd'
alias debuildprepare='__debuild_prepare_func'
alias doc='sudo docker'
alias g='__gradle_func'
alias g8='__gradle8_func'
alias g11='__gradle11_func'
alias g17='__gradle17_func'
alias g21='__gradle21_func'
alias o='__gnome_open_func'
alias git-import-orig='gbp import-orig'
alias git-import-dsc='gbp import-dsc'
alias git-import-dscs='gbp import-dscs'
alias vaml='vi -c "set syntax:yaml" -'
alias vson='vi -c "set syntax:json" -'
alias pg='ps -aux | grep'
alias psm='ps -aef --sort start_time | grep -v lasdasjd ; echo ; echo -n "procs: " ; ps -aef | wc -l ; echo -n "pkgs:  " ; dpkg --list | wc -l ; echo ; df -h --exclude-type=devtmpfs'
alias kc='minikube kubectl --'
alias kubectl='minikube kubectl --'
alias bcroot='QT_GRAPHICSSYSTEM=native sudo -E bcompare'
alias p='__podman_func'
alias kvm-unload="sudo rmmod kvm_intel kvm"
alias kvm-load="sudo modprobe -a kvm_intel kvm"

# * If on master: gbin branch1 <-- this will show you what's in branch1 and not in master
# * If on master: gbout branch1 <-- this will show you what's in master that's not in branch 1
function parse_git_branch {
  git branch --no-color 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/\1/'
}

function gbin {
  echo branch \($1\) has these commits and \($(parse_git_branch)\) does not
      git log ..$1 --no-merges --format='%h | Author:%an | Date:%ad | %s' --date=local
}

function gbout {
  echo branch \($(parse_git_branch)\) has these commits and \($1\) does not
      git log $1.. --no-merges --format='%h | Author:%an | Date:%ad | %s' --date=local
}

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/bin" ] ; then
    PATH="$HOME/bin:$PATH"
fi

# Raspberry Pi can not run JDK 11 or newer
if [[ `uname --machine` == "armv6l" ]];then
  export TERM=linux
  export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-armhf
# Raspberry has the JDK in a different directory depending on hardware architecture
elif [[ `uname --machine` == "armv7l" ]];then
  export TERM=linux
  export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-armhf
# Raspberry Pi OS 64-bit has a different location for the JVM
elif [[ `uname --machine` == "aarch64" ]];then
  export TERM=linux
  # Some Raspberry Pi have different "flavour" of java installed ?!
  if [[ -d /usr/lib/jvm/java-17-openjdk-arm64 ]];then
    export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64
   else
    export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-armhf
   fi
elif [ -f /etc/apache2/sites-available/corpora.conf ];then
  # TikaVM only has AdoptOpenJDK, unfortunately the hostname is not set properly
  # thus we resort to a check on existence of a specific file...
  export TERM=linux
  export JAVA_HOME=/usr/lib/jvm/temurin-17-jdk-amd64
  export PATH=$JAVA_HOME/bin:$PATH
elif [[ ${JAVA_HOME} == "/usr/lib/jvm/java-11-openjdk-amd64" ]];then
  # Used to allow starting a 2nd instance of bash with JDK 11 set
  echo Keeping JAVA_HOME: $JAVA_HOME
# Use JDK 17 on ZBox
elif [[ `hostname` == "zbox" ]];then
  export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
elif [[ -d /usr/lib/jvm/java-21-openjdk-amd64 ]];then
  export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
else
  export TERM=xterm
  export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
fi

# Some tools support using a specific version of Java based on these environment variables
export JAVA_HOME8=/usr/lib/jvm/java-8-openjdk-amd64
export JAVA_HOME11=/usr/lib/jvm/java-11-openjdk-amd64
export JAVA_HOME17=/usr/lib/jvm/java-17-openjdk-amd64

export DEBEMAIL=dominik.stadler@gmx.at
export DEBFULLNAME="Dominik Stadler (Ubuntu key)"

# see http://pkg-perl.alioth.debian.org/howto/quilt.html
export QUILT_PATCHES=debian/patches

# Instruct LibreOffice to use different UI which is much faster
# requires package libreoffice-kf6 to be installed
# https://askubuntu.com/questions/1375082/libreoffice-7-2-calc-slow-on-ubuntu-21-10
# https://ask.libreoffice.org/t/calc-and-writer-ver-7-0-are-extremely-slow/58522/5
# https://bugs.launchpad.net/ubuntu/+source/libreoffice/+bug/1940836
# https://wiki.documentfoundation.org/Development/Environment_variables
export SAL_USE_VCLPLUGIN=kf6

# Some dialogs look very bad if GTK_IM_MODULE=xim
# So let's try to revert to ibus irrespective to what ~/.xinputrc contains
# See https://askubuntu.com/questions/1321202/where-are-gtk-im-module-and-gtk-modules-set
export GTK_IM_MODULE="ibus"

# color for manpages, see http://tuxarena.blogspot.com/2009/06/6-bash-productivity-tips.html
export LESS_TERMCAP_mb=$'\E[01;31m' # begin blinking
export LESS_TERMCAP_md=$'\E[01;38;5;74m' # begin bold
export LESS_TERMCAP_me=$'\E[0m' # end mode
export LESS_TERMCAP_se=$'\E[0m' # end standout-mode
export LESS_TERMCAP_so=$'\E[38;5;246m' # begin standout-mode - info box export LESS_TERMCAP_ue=$'\E[0m' # end underline
export LESS_TERMCAP_us=$'\E[04;38;5;146m' # begin underline

wiki() { dig +short txt $1.wp.dg.cx; }
memtop() { ps aux | sort -nk +4 | tail; }

# On TikaVM, there is only de_DE
if [ -f /etc/apache2/sites-available/corpora.conf ];then
    export LANGUAGE="de_DE:de"
    export LANG=de_DE.UTF-8
    export LC_CTYPE=de_DE.UTF-8
else
    export LANGUAGE="de_AT:de"
    export LANG=de_AT.UTF-8
    export LC_CTYPE=de_AT.UTF-8
fi

export EDITOR=vi

# Seems to be used by LXDE: https://forums.freebsd.org/threads/lxde-localization.79632/
export MM_CHARSET=UTF-8

# Set default Keyboard click speed and repeat rate
# https://askubuntu.com/questions/846030/how-to-set-keyboard-repeat-delay-and-speed-in-ubuntu-gnome-16-10
if [ -e /usr/bin/gsettings ]; then
    # we can only perform this if the schema is available
    /usr/bin/gsettings list-schemas | grep org.gnome.desktop.peripherals.keyboard > /dev/null
    RET=$?
    if [ ${RET} -eq 0 ]; then
        #echo "Setting keyboard repeat to 30 and delay to 180"

        # Sometimes the delay is not set properly if it does not "change", thus first set it to a different value
        /usr/bin/gsettings set org.gnome.desktop.peripherals.keyboard delay 170

        # Note: 150 leads to unwanted double keystrokes
        /usr/bin/gsettings set org.gnome.desktop.peripherals.keyboard repeat-interval 30
        /usr/bin/gsettings set org.gnome.desktop.peripherals.keyboard delay 180
    else
        echo "Cannot set keyboard refresh, schema org.gnome.desktop.peripherals.keyboard is missing"
    fi
else
    echo "Cannot set keyboard refresh, gsettings not found"
fi

# On Debian/Mate the gsettings do not have effect, so we also use xset if available
# to set it
if [ -e /usr/bin/xset -a -n "${DISPLAY}" ]; then
    xset r rate 300 30
fi

# Try to disable visible bell from popping up or changing things like the konsole taskbar icon
# See https://www.ibiblio.org/pub/Linux/docs/HOWTO/Visual-Bell for more details
set bell-style none

# See
# https://askubuntu.com/questions/67283/is-it-possible-to-make-writing-to-bash-history-immediate
# https://unix.stackexchange.com/questions/1288/preserve-bash-history-in-multiple-terminal-windows

# Avoid duplicates and set larger history size
export HISTCONTROL=ignoredups:erasedups  # no duplicate entries
export HISTSIZE=100000                   # big big history
export HISTFILESIZE=100000               # big big history

# keep history from all terminal windows
shopt -s histappend

# immediately persist history after each command
PROMPT_COMMAND="history -a;$PROMPT_COMMAND"
