### Added by Zplugin's installer
if [[ -r "$HOME/.zinit/bin/zinit.zsh" ]]; then
  source "$HOME/.zinit/bin/zinit.zsh"
elif [[ -r "$HOME/.local/share/zinit/zinit.git/zinit.zsh" ]]; then
  source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
else
  print -u2 'Zinit not installed; skipping Zsh plugins.'
  return 0
fi
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit
### End of Zplugin installer's chunk

zinit ice depth='1'
zinit load zdharma-continuum/zinit-annex-readurl

# z-a-bin-gem-node
zinit light zdharma-continuum/zinit-annex-bin-gem-node

z_lucid() {
	zinit ice lucid ver'master' "$@"
}

zi0a() {
	z_lucid wait'0a' "$@"
}

zi_program() {
	zi0a as'program' "$@"
}

# Load z.lua on the first directory change, command or completion.
zinit ice lucid depth='1' trigger-load'_zsh_load_zlua'
zinit light skywind3000/z.lua

autoload -Uz add-zsh-hook
_zsh_zlua_first_use() {
  _zsh_load_zlua || return
  zicdreplay
  add-zsh-hook -d chpwd _zsh_zlua_first_use
  _zlua_precmd
}
add-zsh-hook chpwd _zsh_zlua_first_use
_zlua() { _zsh_zlua_first_use || return; _zlua "$@" }
_zsh_zlua_complete() { _zsh_zlua_first_use || return; _zlua_zsh_fzf_complete "$@" }
alias z='_zlua' zz='z -i' zc='z -c' zf='z -I' zb='z -b'
alias zbi='z -b -i' zbf='z -b -I' zh='z -I -t .' zzc='zz -c'

# Load highlighting after other wait=0 plugins, initializing completions once.
zinit ice lucid wait='0c' atinit='zicompinit; zicdreplay; (( $+parameters[ZLUA_SCRIPT] )) || compdef _zsh_zlua_complete _zlua z'
zinit light zdharma-continuum/fast-syntax-highlighting

zinit ice lucid depth='1' wait='0'
zinit load MichaelAquilina/zsh-you-should-use

# 自动建议
zinit ice lucid wait="0" atload='_zsh_autosuggest_start'
zinit light zsh-users/zsh-autosuggestions

# 补全
zi for \
    blockf \
    lucid \
    wait \
  zsh-users/zsh-completions \
  nix-community/nix-zsh-completions

# 加载 OMZ 框架及部分插件
zinit snippet OMZ::lib/completion.zsh
zinit snippet OMZ::lib/history.zsh
zinit snippet OMZ::lib/key-bindings.zsh
zinit snippet OMZ::lib/theme-and-appearance.zsh
zinit snippet OMZ::plugins/sudo/sudo.plugin.zsh
zinit snippet OMZ::plugins/git/git.plugin.zsh
zinit wait lucid for \
  OMZP::extract \
  OMZP::docker-compose \
  OMZP::docker/docker.plugin.zsh

# Load shell integration from the installed fzf.
if (( $+commands[fzf] )); then
  eval "$(fzf --zsh)"

  # Keep history search on fzf after OMZ key bindings are loaded.
  bindkey -M emacs '^R' fzf-history-widget
  bindkey -M viins '^R' fzf-history-widget
  bindkey -M vicmd '^R' fzf-history-widget
fi

# == forgit
forgit_add=gai
forgit_diff=gdi
forgit_log=glgi
forgit_checkout_commit=gcoi

# A first paired character loads autopair and still inserts that character.
zinit ice lucid trigger-load'autopair-init'
zinit light hlissner/zsh-autopair
_zsh_autopair_first_key() {
  autopair-init || return
  _zsh_autosuggest_start
  zle autopair-insert
}
zle -N _zsh_autopair_first_key
for _zsh_pair_key in '(' '[' '{' '"' "'" '`'; do
  bindkey "$_zsh_pair_key" _zsh_autopair_first_key
done
unset _zsh_pair_key

# Keep the shortcuts available while deferring forgit until its first command.
zinit ice lucid trigger-load'_zsh_load_forgit'
zinit light wfxr/forgit
() {
  local name target
  for name target in \
    gai forgit::add gdi forgit::diff glgi forgit::log \
    gcoi forgit::checkout::commit grh forgit::reset::head gi forgit::ignore \
    gcf forgit::checkout::file gcb forgit::checkout::branch gct forgit::checkout::tag \
    gbd forgit::branch::delete grc forgit::revert::commit gclean forgit::clean \
    gss forgit::stash::show gsp forgit::stash::push gcp forgit::cherry::pick::from::branch \
    grb forgit::rebase gfu forgit::fixup gbl forgit::blame; do
    alias "$name=$target"
    functions[$target]="_zsh_load_forgit || return; $target \"\$@\""
  done
  for target in forgit::cherry::pick forgit::ignore::update forgit::ignore::get \
    forgit::ignore::list forgit::ignore::clean; do
    functions[$target]="_zsh_load_forgit || return; $target \"\$@\""
  done
}

zinit wait'1' lucid for \
  atload'zicdreplay' \
    OMZP::colored-man-pages \
  as"completion" atload'zicdreplay' \
    OMZP::kubectl

# zinit ice as"completion"
# zinit snippet https://github.com/docker/cli/blob/master/contrib/completion/zsh/_docker

# nnn cd on quit
# see: https://github.com/jarun/nnn/blob/master/misc/quitcd/quitcd.bash_zsh
zinit ice pick"misc/quitcd/quitcd.bash_zsh"
zinit load jarun/nnn

# kubectl-aliasis
# see: https://github.com/ahmetb/kubectl-aliases
zinit ice wait'0' lucid pick".kubectl_aliases"
zinit light ahmetb/kubectl-aliases

## Git extension

# git-open has a manpage that I want in my MANPATH
zi_program has'git' atclone"cp git-open.1.md $HOME/.local/man/man1/git-open.1" atpull'%atclone'
zinit light paulirish/git-open

zinit as"null" wait"1" lucid for \
    sbin    Fakerr/git-recall \
    sbin    paulirish/git-recent \
    sbin    davidosomething/git-my \
    sbin atload"export _MENU_THEME=legacy" \
            arzzen/git-quick-stats \
    sbin    iwata/git-now \
    make"PREFIX=$ZPFX install" \
            tj/git-extras \
    sbin"bin/git-dsf;bin/diff-so-fancy" \
            zdharma-continuum/zsh-diff-so-fancy \
   sbin"git-url;git-guclone" make"GITURL_NO_CGITURL=1" \
            zdharma-continuum/git-url

# 加载 pure 主题
# zinit light romkatv/powerlevel10k

# Limit prompt initialization and refreshes to the sections used daily.
SPACESHIP_PROMPT_ORDER=(dir git exec_time async line_sep jobs exit_code char)
zinit light spaceship-prompt/spaceship-prompt
