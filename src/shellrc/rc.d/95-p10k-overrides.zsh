# Powerlevel10k overrides applied after ~/.p10k.zsh has been sourced so the
# `p10k configure` command won't wipe them.

(( $+functions[p10k] )) || return

# =============================================================================
# Prompt layout
# =============================================================================

# The list of segments shown on the left. Fill it with the most important segments.
typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
  # =========================[ Line #1 ]=========================
  os_icon                 # os identifier
  ssh                     # ssh session
  context_joined          # user@hostname
  dir                     # current directory
  vcs                     # git status
  # =========================[ Line #2 ]=========================
  newline                 # \n
  prompt_char             # prompt symbol
)

# Mutate the right prompt in place so upstream additions (e.g. yazi) are preserved.
# Remove context (shown on the left as context_joined).
POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=("${(@)POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS:#context}")

# Re-enable load and ram on Line #1 (before todo).
() {
  local idx=$POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS[(i)todo]
  POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
    "${(@)POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS[1,idx-1]}"
    load
    ram
    "${(@)POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS[idx,-1]}"
  )
}

# Add incognito history indicator before per_directory_history.
() {
  local idx=$POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS[(i)per_directory_history]
  POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
    "${(@)POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS[1,idx-1]}"
    incognito
    "${(@)POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS[idx,-1]}"
  )
}

# =============================================================================
# Multiline frame ornaments
# =============================================================================

# Use the shorter braket for the prompt
typeset -g POWERLEVEL9K_MULTILINE_LAST_PROMPT_PREFIX='%244F╰'

# =============================================================================
# VCS icons & formatter
# =============================================================================

typeset -g POWERLEVEL9K_VCS_COMMIT_ICON='@'
typeset -g POWERLEVEL9K_VCS_COMMITS_AHEAD_ICON='⇡'
typeset -g POWERLEVEL9K_VCS_COMMITS_BEHIND_ICON='⇣'
typeset -g POWERLEVEL9K_VCS_PUSH_COMMITS_AHEAD_ICON='⇢'
typeset -g POWERLEVEL9K_VCS_PUSH_COMMITS_BEHIND_ICON='⇠'
typeset -g POWERLEVEL9K_VCS_REMOTE_BRANCH_ICON=':'
typeset -g POWERLEVEL9K_VCS_STAGED_ICON='+'
typeset -g POWERLEVEL9K_VCS_STASHES_ICON='*'
typeset -g POWERLEVEL9K_VCS_TAG_ICON='#'
typeset -g POWERLEVEL9K_VCS_UNSTAGED_ICON='!'
typeset -g POWERLEVEL9K_VCS_UNTRACKED_ICON='?'

if [[ $POWERLEVEL9K_MODE == (nerdfont-complete|nerdfont-v3) ]]; then
  typeset -g POWERLEVEL9K_VCS_COMMIT_ICON='\uE729'
  typeset -g POWERLEVEL9K_VCS_COMMITS_AHEAD_ICON='\uf0aa '
  typeset -g POWERLEVEL9K_VCS_COMMITS_BEHIND_ICON='\uf0ab '
  typeset -g POWERLEVEL9K_VCS_PUSH_COMMITS_AHEAD_ICON='\uf0a9 '
  typeset -g POWERLEVEL9K_VCS_PUSH_COMMITS_BEHIND_ICON='\uf0a8 '
  typeset -g POWERLEVEL9K_VCS_REMOTE_BRANCH_ICON='\uE728'
  typeset -g POWERLEVEL9K_VCS_STAGED_ICON='\uf055 '
  typeset -g POWERLEVEL9K_VCS_STASHES_ICON='\uf01c '
  typeset -g POWERLEVEL9K_VCS_TAG_ICON=' \uf02b'
  typeset -g POWERLEVEL9K_VCS_UNSTAGED_ICON='\uf06a '
  typeset -g POWERLEVEL9K_VCS_UNTRACKED_ICON='\uf059 '
fi

function my_git_formatter() {
  emulate -L zsh

  if [[ -n $P9K_CONTENT ]]; then
    # If P9K_CONTENT is not empty, use it. It's either "loading" or from vcs_info (not from
    # gitstatus plugin). VCS_STATUS_* parameters are not available in this case.
    typeset -g my_git_format=$P9K_CONTENT
    return
  fi

  # Styling for different parts of Git status.
  local       meta='%7F' # white foreground
  local      clean='%0F' # black foreground
  local   modified='%0F' # black foreground
  local  untracked='%0F' # black foreground
  local conflicted='%1F' # red foreground

  local res

  if [[ -n $VCS_STATUS_LOCAL_BRANCH ]]; then
    local branch=${(V)VCS_STATUS_LOCAL_BRANCH}
    # If local branch name is at most 32 characters long, show it in full.
    # Otherwise show the first 12 … the last 12.
    # Tip: To always show local branch name in full without truncation, delete the next line.
    (( $#branch > 32 )) && branch[13,-13]="…"  # <-- this line
    res+="${clean}${(g::)POWERLEVEL9K_VCS_BRANCH_ICON}${branch//\%/%%}"
  fi

  if [[ -n $VCS_STATUS_TAG
        # Show tag only if not on a branch.
        # Tip: To always show tag, delete the next line.
        #&& -z $VCS_STATUS_LOCAL_BRANCH  # <-- this line
      ]]; then
    local tag=${(V)VCS_STATUS_TAG}
    # If tag name is at most 32 characters long, show it in full.
    # Otherwise show the first 12 … the last 12.
    # Tip: To always show tag name in full without truncation, delete the next line.
    (( $#tag > 32 )) && tag[13,-13]="…"  # <-- this line
    res+="${meta}${(g::)POWERLEVEL9K_VCS_TAG_ICON}${clean}${tag//\%/%%}"
  fi

  # Display the current Git commit if there is no branch and no tag.
  # Tip: To always display the current Git commit, delete the next line.
  [[ -z $VCS_STATUS_LOCAL_BRANCH && -z $VCS_STATUS_TAG ]] &&  # <-- this line
    res+="${meta}${(g::)POWERLEVEL9K_VCS_COMMIT_ICON}${clean}${VCS_STATUS_COMMIT[1,8]}"

  # Show tracking branch name if it differs from local branch.
  if [[ -n ${VCS_STATUS_REMOTE_BRANCH:#$VCS_STATUS_LOCAL_BRANCH} ]]; then
    res+="${meta}${(g::)POWERLEVEL9K_VCS_REMOTE_BRANCH_ICON}${clean}${(V)VCS_STATUS_REMOTE_BRANCH//\%/%%}"
  fi

  # Display "wip" if the latest commit's summary contains "wip" or "WIP".
  if [[ $VCS_STATUS_COMMIT_SUMMARY == (|*[^[:alnum:]])(wip|WIP)(|[^[:alnum:]]*) ]]; then
    res+=" ${modified}wip"
  fi

  if (( VCS_STATUS_COMMITS_AHEAD || VCS_STATUS_COMMITS_BEHIND )); then
    # ⇣42 if behind the remote.
    (( VCS_STATUS_COMMITS_BEHIND )) && res+=" ${clean}${(g::)POWERLEVEL9K_VCS_COMMITS_BEHIND_ICON}${VCS_STATUS_COMMITS_BEHIND}"
    # ⇡42 if ahead of the remote; no leading space if also behind the remote: ⇣42⇡42.
    (( VCS_STATUS_COMMITS_AHEAD && !VCS_STATUS_COMMITS_BEHIND )) && res+=" "
    (( VCS_STATUS_COMMITS_AHEAD  )) && res+="${clean}${(g::)POWERLEVEL9K_VCS_COMMITS_AHEAD_ICON}${VCS_STATUS_COMMITS_AHEAD}"
  elif [[ -n $VCS_STATUS_REMOTE_BRANCH ]]; then
    # Tip: Uncomment the next line to display '=' if up to date with the remote.
    # res+=" ${clean}="
  fi

  # ⇠42 if behind the push remote.
  (( VCS_STATUS_PUSH_COMMITS_BEHIND )) && res+=" ${clean}${(g::)POWERLEVEL9K_VCS_PUSH_COMMITS_BEHIND_ICON}${VCS_STATUS_PUSH_COMMITS_BEHIND}"
  (( VCS_STATUS_PUSH_COMMITS_AHEAD && !VCS_STATUS_PUSH_COMMITS_BEHIND )) && res+=" "
  # ⇢42 if ahead of the push remote; no leading space if also behind: ⇠42⇢42.
  (( VCS_STATUS_PUSH_COMMITS_AHEAD  )) && res+="${clean}${(g::)POWERLEVEL9K_VCS_PUSH_COMMITS_AHEAD_ICON}${VCS_STATUS_PUSH_COMMITS_AHEAD}"
  # *42 if have stashes.
  (( VCS_STATUS_STASHES        )) && res+=" ${clean}${(g::)POWERLEVEL9K_VCS_STASHES_ICON}${VCS_STATUS_STASHES}"
  # 'merge' if the repo is in an unusual state.
  [[ -n $VCS_STATUS_ACTION     ]] && res+=" ${conflicted}${VCS_STATUS_ACTION}"
  # ~42 if have merge conflicts.
  (( VCS_STATUS_NUM_CONFLICTED )) && res+=" ${conflicted}~${VCS_STATUS_NUM_CONFLICTED}"
  # +42 if have staged changes.
  (( VCS_STATUS_NUM_STAGED     )) && res+=" ${modified}${(g::)POWERLEVEL9K_VCS_STAGED_ICON}${VCS_STATUS_NUM_STAGED}"
  # !42 if have unstaged changes.
  (( VCS_STATUS_NUM_UNSTAGED   )) && res+=" ${modified}${(g::)POWERLEVEL9K_VCS_UNSTAGED_ICON}${VCS_STATUS_NUM_UNSTAGED}"
  # ?42 if have untracked files. It's really a question mark, your font isn't broken.
  # See POWERLEVEL9K_VCS_UNTRACKED_ICON above if you want to use a different icon.
  # Remove the next line if you don't want to see untracked files at all.
  (( VCS_STATUS_NUM_UNTRACKED  )) && res+=" ${untracked}${(g::)POWERLEVEL9K_VCS_UNTRACKED_ICON}${VCS_STATUS_NUM_UNTRACKED}"
  # "─" if the number of unstaged files is unknown. This can happen due to
  # POWERLEVEL9K_VCS_MAX_INDEX_SIZE_DIRTY (see below) being set to a non-negative number lower
  # than the number of files in the Git index, or due to bash.showDirtyState being set to false
  # in the repository config. The number of staged and untracked files may also be unknown
  # in this case.
  (( VCS_STATUS_HAS_UNSTAGED == -1 )) && res+=" ${modified}─"

  typeset -g my_git_format=$res
}
functions -M my_git_formatter 2>/dev/null

# =============================================================================
# Context
# =============================================================================

# Context format when running with privileges: user@hostname.
typeset -g POWERLEVEL9K_CONTEXT_ROOT_TEMPLATE="%n@${${(%):-%M}%${EG_DOMAIN_SUFFIX:-}}"
# Context format when in SSH without privileges: user@hostname.
typeset -g POWERLEVEL9K_CONTEXT_{REMOTE,REMOTE_SUDO}_TEMPLATE="%n@${${(%):-%M}%${EG_DOMAIN_SUFFIX:-}}"
# Default context format (no privileges, no SSH): user@hostname.
typeset -g POWERLEVEL9K_CONTEXT_TEMPLATE="%n@${${(%):-%M}%${EG_DOMAIN_SUFFIX:-}}"

# Always show context (src/p10k.zsh sets these empty to hide local/non-root context).
unset POWERLEVEL9K_CONTEXT_{DEFAULT,SUDO}_{CONTENT,VISUAL_IDENTIFIER}_EXPANSION

# =============================================================================
# Incognito
# =============================================================================

typeset -g POWERLEVEL9K_INCOGNITO_FOREGROUND=0
typeset -g POWERLEVEL9K_INCOGNITO_BACKGROUND=5
typeset -g POWERLEVEL9K_INCOGNITO_ICON='*'

if [[ $POWERLEVEL9K_MODE == (nerdfont-complete|nerdfont-v3) ]]; then
  typeset -g POWERLEVEL9K_INCOGNITO_ICON='\uf21b'
fi

function prompt_incognito() {
  p10k segment -e -c '${ZSH_INCOGNITO:-}' -i "${(g::)POWERLEVEL9K_INCOGNITO_ICON}" -t 'incognito'
}

# =============================================================================
# Segment overrides
# =============================================================================

# Show Python version next to the virtual environment name.
typeset -g POWERLEVEL9K_VIRTUALENV_SHOW_PYTHON_VERSION=true

# Uncomment any of the following to hide the segment when set to "system"
# (previous 2023 config used false; current p10k template defaults to true).
# typeset -g POWERLEVEL9K_ASDF_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_PYENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_GOENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_NODENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_NVM_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_RBENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_LUAENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_JENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_PLENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_PHPENV_SHOW_SYSTEM=false
# typeset -g POWERLEVEL9K_SCALAENV_SHOW_SYSTEM=false

# Reload p10k so the overrides take effect (works even with DISABLE_HOT_RELOAD=true).
(( ! $+functions[p10k] )) || p10k reload
