#!/bin/sh

DIR="$( CDPATH= cd -- "$( dirname -- "$0" )" && pwd )"
# Yes, I am slef, not self
SLEF=$(basename "$0")
USAGE="
$SLEF [-h|--help] [-c|--copy] [--disable-bash] [--disable-git] [--disable-p10k]
$(printf %${#SLEF}s '') [--disable-powerline] [--disable-tmux] [--disable-zsh]

Simple installer script for my dotfiles. By default all options are enabled and
linked unless --copy is specified or they are explicitly disabled. Please view
the README.md or view the project at https://github.com/BigE/dotfiles for more
details.

    -h|--help           Display this message and exit
    -c|--copy           Copy files instead of linking them
    --disable-bash      Disable installing of bash specific scripts
    --disable-git       Disable installing of git configuration files
    --disable-p10k      Disable installing of p10k config
    --disable-powerline Disable installing of the powerline config
    --disable-tmux      Disable installing of the tmux config
    --disable-zsh       Disable installing of zsh specific scripts
"

if [ "$PWD" != "$DIR" ]
then
    echo "ERROR: Script must be run from same directory, use cd command below"
    echo "cd $DIR"
    echo "$USAGE"
    exit 1;
fi

SRC_DIR="${DIR}/src"

# default options
EG_ACTION="linking"
EG_COPY=0
EG_ENABLE_BASH=1
EG_ENABLE_GIT=1
EG_ENABLE_P10K=1
EG_ENABLE_POWERLINE=1
EG_ENABLE_TMUX=1
EG_ENABLE_VIM=1
EG_ENABLE_ZSH=1

install_files() {
    dest="$1"
    shift
    for src in "$@"; do
        [ -e "$src" ] || [ -L "$src" ] || continue
        if [ -d "$dest" ]; then
            target="${dest%/}/$(basename "$src")"
        else
            target="$dest"
        fi

        if [ "$EG_COPY" -eq 1 ]; then
            [ -L "$target" ] && rm -f "$target"
            cp -RPf "$src" "$dest"
        else
            [ -L "$target" ] && rm -f "$target"
            if [ -d "$target" ] && [ -d "$src" ]; then
                echo "WARNING: $target is a real directory; skipping symlink"
                continue
            fi
            ln -sf "$src" "$target"
        fi
    done
}

for arg in "$@"; do
    case "$arg" in
        -h|--help)
            echo "$USAGE"
            exit 0;
        ;;
        -c|--copy)
            EG_ACTION="copying"
            EG_COPY=1
        ;;
        --disable-bash)
            EG_ENABLE_BASH=0
        ;;
        --disable-git)
            EG_ENABLE_GIT=0
        ;;
        --disable-p10k)
            EG_ENABLE_P10K=0
        ;;
        --disable-powerline)
            EG_ENABLE_POWERLINE=0
        ;;
        --disable-tmux)
            EG_ENABLE_TMUX=0
        ;;
        --disable-zsh)
            EG_ENABLE_ZSH=0
        ;;
        *)
            echo "ERROR: unknown argument $arg"
            echo "$USAGE"
            exit 1
        ;;
    esac
done

# ensure we're up to date
git submodule update --init

if [ "$EG_ENABLE_BASH" -eq 1 ] || [ "$EG_ENABLE_ZSH" -eq 1 ]; then
    echo "checking for .shellrc and subdirs"
    [ -d "$HOME/.shellrc" ] || (echo "creating $HOME/.shellrc" && mkdir "$HOME/.shellrc")
    [ -d "$HOME/.shellrc/env.d" ] || (echo "creating $HOME/.shellrc/env.d" && mkdir "$HOME/.shellrc/env.d")
    [ -d "$HOME/.shellrc/login.d" ] || (echo "creating $HOME/.shellrc/login.d" && mkdir "$HOME/.shellrc/login.d")
    [ -d "$HOME/.shellrc/rc.d" ] || (echo "creating $HOME/.shellrc/rc.d" && mkdir "$HOME/.shellrc/rc.d")
    echo "$EG_ACTION common shell files"
    install_files "$HOME/.shellrc/env.d/" "$SRC_DIR"/shellrc/env.d/*.sh
    install_files "$HOME/.shellrc/login.d/" "$SRC_DIR"/shellrc/login.d/*.sh
    install_files "$HOME/.shellrc/rc.d/" "$SRC_DIR"/shellrc/rc.d/*.sh
fi

if [ "$EG_ENABLE_BASH" -eq 1 ]; then
    echo "$EG_ACTION bash shell files"
    install_files "$HOME/.bash_profile" "$SRC_DIR/bash_profile"
    install_files "$HOME/.bashrc" "$SRC_DIR/bashrc"
    install_files "$HOME/.shellrc/env.d/" "$SRC_DIR"/shellrc/env.d/*.bash
    #install_files "$HOME/.shellrc/login.d/" "$SRC_DIR"/shellrc/login.d/*.bash
    install_files "$HOME/.shellrc/rc.d/" "$SRC_DIR"/shellrc/rc.d/*.bash
fi

if [ "$EG_ENABLE_ZSH" -eq 1 ]; then
    echo "$EG_ACTION zsh shell files"
    if [ "$EG_ENABLE_P10K" -eq 1 ]; then
        install_files "$HOME/.p10k.zsh" "$SRC_DIR/p10k.zsh"
    fi
    install_files "$HOME/.zshenv" "$SRC_DIR/zshenv"
    install_files "$HOME/.zprofile" "$SRC_DIR/zprofile"
    install_files "$HOME/.zshrc" "$SRC_DIR/zshrc"
    install_files "$HOME/.shellrc/env.d/" "$SRC_DIR"/shellrc/env.d/*.zsh
    #install_files "$HOME/.shellrc/login.d/" "$SRC_DIR"/shellrc/login.d/*.zsh
    install_files "$HOME/.shellrc/rc.d/" "$SRC_DIR"/shellrc/rc.d/*.zsh
fi

if [ "$EG_ENABLE_GIT" -eq 1 ]; then
    echo "$EG_ACTION git config and ignore"
    install_files "$HOME/.gitconfig" "$SRC_DIR/gitconfig"
    install_files "$HOME/.gitignore" "$SRC_DIR/gitignore"
fi

if [ "$EG_ENABLE_POWERLINE" -eq 1 ]; then
    echo "$EG_ACTION powerline config"
    POWERLINE_DIR="$HOME/.config/dotfiles/powerline"
    if [ ! -d "$POWERLINE_DIR/colorschemes/tmux/" ]; then
        echo "creating powerline colorschemes folder"
        mkdir -p "$POWERLINE_DIR/colorschemes/tmux/"
    fi

    if [ ! -d "$POWERLINE_DIR/themes/tmux/" ]; then
        echo "creating powerline theme folder"
        mkdir -p "$POWERLINE_DIR/themes/tmux/"
    fi

    if [ ! -d "$POWERLINE_DIR/segments/" ]; then
        echo "creating powerline segments folder"
        mkdir -p "$POWERLINE_DIR/segments/"
    fi

    install_files "$POWERLINE_DIR/config.json" "$SRC_DIR/config/powerline/config.json"
    install_files "$POWERLINE_DIR/colorschemes/tmux/" "$SRC_DIR"/config/powerline/colorschemes/tmux/*.json
    install_files "$POWERLINE_DIR/themes/tmux/" "$SRC_DIR"/config/powerline/themes/tmux/*.json
    install_files "$POWERLINE_DIR/segments/" "$SRC_DIR/config/powerline/segments/custom_arch_updates.py"

    # Warn about legacy symlinks in ~/.config/powerline that could shadow the new layer
    for old_link in \
        "$HOME/.config/powerline/config.json" \
        "$HOME/.config/powerline/colorschemes/tmux/"*.json \
        "$HOME/.config/powerline/themes/tmux/"*.json \
        "$HOME/.config/powerline/segments/custom_arch_updates.py"
    do
        [ -L "$old_link" ] || continue
        old_target=$(readlink "$old_link" 2>/dev/null)
        case "$old_target" in
            "$SRC_DIR/config/powerline/"*)
                echo "WARNING: legacy symlink $old_link -> $old_target should be removed"
            ;;
        esac
    done
fi

if [ "$EG_ENABLE_TMUX" -eq 1 ]; then
    echo "$EG_ACTION tmux config"
    install_files "$HOME/.tmux.conf" "$SRC_DIR/tmux.conf"
fi

if [ "$EG_ENABLE_VIM" -eq 1 ]; then
    echo "$EG_ACTION vim config"
    install_files "$HOME/.gvimrc" "$SRC_DIR/gvimrc"

    if [ ! -d "$HOME/.vim" ]; then
        echo "creating .vim folder"
        mkdir "$HOME/.vim"
    fi

    install_files "$HOME/.vim/" "$SRC_DIR/vim/colors"
    install_files "$HOME/.vim/" "$SRC_DIR/vim/pack"
    install_files "$HOME/.vimrc" "$SRC_DIR/vimrc"
fi
