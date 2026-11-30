[[ -o interactive ]] || return

HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY

# 允许输入行注释
setopt interactive_comments

## plugins
# 自动跳转(关闭警告)
zmodload zsh/zle
export _ZO_DOCTOR=0
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
source ~/.local/share/zsh/themes/powerlevel10k.git/powerlevel10k.zsh-theme
# 补全路径：必须在 compinit 之前
fpath=(~/.local/share/zsh/plugins/zsh-completions.git/src $fpath)
# 补全系统初始化
autoload -Uz compinit && compinit -u
compinit
# fzf-tab：必须在 compinit 之后，且在 autosuggestions 之前
source ~/.local/share/zsh/plugins/fzf-tab.git/fzf-tab.plugin.zsh
zstyle ':completion:*' menu no          # 让 fzf-tab 接手，关掉原生菜单
zstyle ':completion:*:descriptions' format '[%d]'
# 历史建议
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
# 语法高亮：永远放最后，否则 ZLE 钩子会被覆盖
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

## 基于上键的历史命令筛选
autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
# 使用 terminfo（安全写法）
if (( ${+terminfo[kcuu1]} )); then
  bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
fi
if (( ${+terminfo[kcud1]} )); then
  bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
fi
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
# 配置补全样式：不区分大小写
# 'm:{a-zA-Z}={A-Za-z}' 表示将小写映射为大写，大写映射为小写，实现双向忽略
# 'r:|[._-]=* r:|=*' 等后续参数用于增强模糊匹配的灵活性
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

## 自定义 widget：清屏 + 清空滚动缓冲区（保留命令历史, 但输出永久消失）
clear-screen-and-scrollback() {
  # 1. 清可见屏 + 清滚动区（核心）
  printf '\e[H\e[2J\e[3J'
  # 2. 重绘提示符（避免光标/提示符错位）
  zle .reset-prompt
  zle -R
}
# 注册 widget
zle -N clear-screen-and-scrollback
# 绑定到 Ctrl+L（覆盖默认）
bindkey '^L' clear-screen-and-scrollback

# 添加钩子供自定义脚本使用
autoload -U add-zsh-hook

## ---------- 自定义可加载的脚本 ----------
find $HOME/.local/shell/env -mindepth 1 | while read line; do source "$line"; done
find $HOME/.local/shell/rc -mindepth 1 | while read line; do source "$line"; done
unset line


# >>> dev-sidecar env >>>
# managed by dev-sidecar, do not edit this block manually
export ELECTRON_MIRROR='https://npmmirror.com/mirrors/electron/'
export ELECTRON_BUILDER_BINARIES_MIRROR='https://npmmirror.com/mirrors/electron-builder-binaries/'
export PHANTOMJS_CDNURL='https://npmmirror.com/mirrors/phantomjs'
export CHROMEDRIVER_CDNURL='https://npmmirror.com/mirrors/chromedriver'
export SASS_BINARY_SITE='https://npmmirror.com/mirrors/node-sass'
export NVM_NODEJS_ORG_MIRROR='https://npmmirror.com/mirrors/node'
export OPERADRIVER='https://npmmirror.com/mirrors/operadriver'
export PYTHON_MIRROR='https://npmmirror.com/mirrors/python'
# <<< dev-sidecar env <<<
