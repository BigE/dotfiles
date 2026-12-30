#!/bin/sh


# Set generic environment variables here

# language
[ -z "$LC_ALL" ] && export LC_ALL="$LANG"

# EDITOR
if [ -z "$EDITOR" ] && command -v vim > /dev/null; then
	EDITOR="$(which vim)"
	export EDITOR
fi

# default history memory size
[ -z "$HISTSIZE" ] && export HISTSIZE=10000

# pyenv
[ -z "$PYENV_ROOT" ] && export PYENV_ROOT="${HOME}/.pyenv"

# virtualenv
[ -z "$PROJECT_HOME" ] && export PROJECT_HOME="${HOME}/Projects"
[ -z "$PROJECT_HOME" ] && export WORKON_HOME="${HOME}/.virtualenv"

# homebrew
if [ -n "$OSTYPE" ] && expr "$OSTYPE" : 'darwin' > /dev/null; then
	if command -v arch > /dev/null && [ "$(arch)" = "arm64" ] && [ -f /opt/homebrew/bin/brew ]; then
		export BREW_LOCATION="/opt/homebrew/bin/brew"
	elif command -v arch > /dev/null && [ "$(arch)" = "i386" ] && [ -d /usr/local/bin/brew ]; then
		export BREW_LOCATION="/usr/local/bin/brew"
	elif ! command -v arch > /dev/null && [ -d /usr/local/bin/brew ]; then
		export BREW_LOCATION="/usr/local/bin/brew"
	fi
fi

# This is used with zsh/p10k and tmux for the hostname display. If a suffix is
# set, it will be stripped from the hostname.
[ -z "$EG_DOMAIN_SUFFIX" ] && export EG_DOMAIN_SUFFIX=""

# Layer dotfiles Powerline defaults below local overrides in ~/.config/powerline.
# Preserve /etc/xdg when XDG_CONFIG_DIRS is unset per the XDG spec.
case ":${XDG_CONFIG_DIRS:-}:" in
	*":${HOME}/.config/dotfiles:"*) ;;
	*)
		if [ -n "$XDG_CONFIG_DIRS" ]; then
			export XDG_CONFIG_DIRS="${HOME}/.config/dotfiles:${XDG_CONFIG_DIRS}"
		else
			export XDG_CONFIG_DIRS="${HOME}/.config/dotfiles:/etc/xdg"
		fi
		;;
esac

# vim: filetype=sh