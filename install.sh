#!/bin/sh
#
# This script will replace some local config-files of the current
# user with symbolic links to the files of this project
#

set -eu

echo "Installing symbolic links for default config files"

test -L ~/.bash_aliases && mv ~/.bash_aliases /tmp/.bash_aliases.sav
ln -sf `pwd`/.bash_aliases ~/

test -L ~/.dput.cf && mv ~/.dput.cf /tmp/.dput.cf.sav
ln -sf `pwd`/.dput.cf ~/

test -L ~/.xinitrc && mv ~/.xinitrc /tmp/.xinitrc.sav
ln -sf `pwd`/.xinitrc ~/

test -L ~/.Xmodmap && mv ~/.Xmodmap /tmp/.Xmodmap.sav
ln -sf `pwd`/.Xmodmap ~/

test -L ~/.toprc && mv ~/.toprc /tmp/.toprc.sav
ln -sf `pwd`/.toprc ~/

mkdir -p ~/.config/procps
test -L ~/.config/procps/toprc && mv ~/.config/procps/toprc /tmp/toprc.sav
ln -sf `pwd`/.toprc ~/.config/procps/toprc

test -L ~/.gitconfig && mv ~/.gitconfig /tmp/.gitconfig.sav
ln -sf `pwd`/.gitconfig ~/

test -L ~/.gitk && mv ~/.gitk /tmp/.gitk.sav
ln -sf `pwd`/.gitk ~/

test -L ~/.Rprofile && mv ~/.Rprofile /tmp/.Rprofile.sav
ln -sf `pwd`/.Rprofile ~/

test -L ~/.xbindkeysrc && mv ~/.xbindkeysrc /tmp/.xbindkeysrc.sav
ln -sf `pwd`/.xbindkeysrc ~/

test -L ~/.gnomerc && mv ~/.gnomerc /tmp/.gnomerc.sav
ln -sf `pwd`/.gnomerc ~/

test -L ~/.mailcap && mv ~/.mailcap /tmp/.mailcap.sav
ln -sf `pwd`/.mailcap ~/

test -L ~/.npmrc && mv ~/.npmrc /tmp/.npmrc.sav
ln -sf `pwd`/.npmrc ~/

test -L ~/.config/gpsprune.config && mv ~/.config/gpsprune.config /tmp/gpsprune.config.sav
ln -sf `pwd`/gpsprune.config ~/.config/

mkdir -p ~/.config/autostart
test -L ~/.config/autostart/KeyboardRefreshRate.desktop && mv ~/.config/autostart/KeyboardRefreshRate.desktop /tmp/KeyboardRefreshRate.desktop
ln -sf `pwd`/KeyboardRefreshRate.desktop ~/.config/autostart/

test -L ~/.config/liquidpromptrc && mv ~/.config/liquidpromptrc /tmp/liquidpromptrc
ln -sf `pwd`/liquidpromptrc ~/.config/liquidpromptrc

test -L ~/.gdbinit && mv ~/.gdbinit /tmp/.gdbinit.sav
ln -sf `pwd`/.gdbinit ~/

mkdir -p ~/.local/share/konsole/
test -L ~/.local/share/konsole/Default-DoSt.profile && mv ~/.local/share/konsole/Default-DoSt.profile /tmp/Default-DoSt.profile.sav
ln -sf `pwd`/konsole-Default-DoSt.profile ~/.local/share/konsole/Default-DoSt.profile

test -L ~/.wgetrc && mv ~/.wgetrc /tmp/.wgetrc.sav
ln -sf `pwd`/.wgetrc ~/

# https://www.enricozini.org/blog/2020/debian/mime-type-associations/
test -L ~/.config/mimeapps.list && mv ~/.config/mimeapps.list /tmp/mimeapps.list.sav
ln -sf `pwd`/mimeapps.list ~/.config/
