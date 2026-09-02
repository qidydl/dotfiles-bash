#
# ~/.bash_profile: Local configuration file for bash
#
# This is a cross-computer file, so it includes things that may already be set on certain machines.
#
# Some things obtained from https://github.com/mrzool/bash-sensible

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

### Script variables ###

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/bin" ] ; then
   export PATH="$HOME/bin:$PATH"
fi

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/.local/bin" ] ; then
   export PATH="$HOME/.local/bin:$PATH"
fi

### Set up aliases ###
alias ls="/bin/ls --color -shF --group-directories-first"
alias ll="/bin/ls --color -lhF --group-directories-first"
alias less="less -M"
alias pps="ps xawf -eo pid,user,time,nice,tty,cgroup,args"
alias zextract="tar zxvf"
alias zcreate="tar zcvf"
alias more="less"
alias psgrep="pps | grep"
alias reload="source ~/.bashrc"
alias stack="dirs -l"

### Set up environment ###
export EDITOR="vim"
export HISTCONTROL="erasedups:ignoreboth" # don't put duplicate lines or lines starting with space in history
export HISTIGNORE="&:[ ]*:l[sl]:[bf]g:exit:history:clear" # ignore repeated, space-started, and casual commands
export HISTTIMEFORMAT="%F %T " # use standard ISO 8601 timestamp
export HISTSIZE="100000" # larger history size
export HISTFILESIZE="409600" # larger history size
export PROMPT_COMMAND="history -a" # record each line to history as it gets issues

shopt -s cdable_vars # enable cd to an environment variable containing a path
shopt -s cdspell # correct spelling errors in arguments to cd
shopt -s checkhash # re-check PATH if command not found in command hash
shopt -s checkwinsize # updated window size after every command
shopt -s cmdhist # enable multiline historization as a single line
shopt -s histappend # append to the history file, don't overwrite it
if ((BASH_VERSINFO[0] >= 4))
then
   shopt -s dirspell # correct spelling errors during tab-completion
   shopt -s globstar # recursive globbing (enables ** to recurse directories)
fi

bind "set completion-ignore-case on" # perform file completion case-insensitive
bind "set completion-map-case on" # treat hyphens and underscores as equivalent
bind "set mark-symlinked-directories on" # add trailing slash when autocompleting symlinks to directories
bind "set show-all-if-ambiguous on" # display matches for ambiguous patterns on first tab press

# Enable incremental history search with up/down arrows
# See: https://codeinthehole.com/tips/the-most-important-command-line-tip-incremental-history-searching-with-inputrc/
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
bind '"\e[C": forward-char'
bind '"\e[D": backward-char'

# Set the default permissions for new files
umask 022

# Set the LS_COLORS environment variable
if command -v dircolors >/dev/null 2>&1
then
   eval "$(dircolors -b)"
fi

# Don't allow messages from other users
if command -v mesg >/dev/null 2>&1
then
   if [ -t 0 ] # verify stdin is a tty to avoid error messages via ssh
   then
      mesg n
   fi
fi

# make less more friendly for non-text input files, see lesspipe(1)
if command -v lesspipe >/dev/null 2>&1
then
   eval "$(lesspipe)"
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
   if [ -f /usr/share/bash-completion/bash_completion ]; then
      . /usr/share/bash-completion/bash_completion
   elif [ -f /etc/bash_completion ]; then
      . /etc/bash_completion
   fi
fi

### Set up prompt ###
ARROW="▒"
JOBS=" ✶"
GREENBG="\[\e[30;42m\]"
GREENFG="\[\e[32;43m\]"
YELLOWBG="\[\e[30;43m\]"
YELLOWFG="\[\e[33;44m\]"
BLUEBG="\[\e[30;44m\]"
WHITE="\[\e[97m\]"
NORMAL="\[\e[0m\]"
TITLEBAR=""

# Only include titlebar for GUIs
# Also, only use fancy colors in GUIs
case "$TERM" in
   xterm*|terminator)
      TITLEBAR="\[\e]0;\u@\h:\w\007\]"
      GREENBG="\[\e[30;48;5;70m\]"
      GREENFG="\[\e[38;5;70;48;5;178m\]"
      YELLOWBG="\[\e[30;48;5;178m\]"
      YELLOWFG="\[\e[38;5;32;48;5;178m\]"
      BLUEBG="\[\e[30;48;5;32m\]"
esac

export PS1="$TITLEBAR$GREENBG$ARROW \u$WHITE@$GREENBG\h\$([[ \$(jobs -l | wc -l) -gt 0 ]] && echo $JOBS) $GREENFG$ARROW$YELLOWBG \w $YELLOWFG$ARROW$BLUEBG \D{%Y-%m-%d %H:%M:%S} $ARROW$NORMAL\n\!$WHITE\\$ $NORMAL"

### Load any custom-defined user settings ###
if [ -f ~/.bashrc.local ]; then
   . ~/.bashrc.local
fi

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.
if [ -f ~/.bash_aliases ]; then
   . ~/.bash_aliases
fi

# Homeshick support, if present
if [ -d ~/.homesick/repos/homeshick ]; then
   # Add in homeshick for dotfiles management
   . ~/.homesick/repos/homeshick/homeshick.sh
   # Also include command completion for homeshick
   . ~/.homesick/repos/homeshick/completions/homeshick-completion.bash
fi
