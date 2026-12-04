# Load the shell dotfiles, and then some:
# * ~/.path can be used to extend `$PATH`.
# * ~/.extra can be used for other settings you don’t want to commit.

# Load PATH for all login shells (including non-interactive ones)
[ -r ~/.path ] && [ -f ~/.path ] && source ~/.path

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

for file in ~/.{bash_prompt,exports,aliases,functions,extra,extras-google}; do
	[ -r "$file" ] && [ -f "$file" ] && source "$file";
done;
unset file;

# Set up pyenv properly
eval "$(pyenv init --path)"
eval "$(pyenv init -)"
eval "$(pyenv virtualenv-init -)"

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# Case-insensitive globbing (used in pathname expansion)
shopt -s nocaseglob;

# Append to the Bash history file, rather than overwriting it
shopt -s histappend;

# Autocorrect typos in path names when using `cd`
shopt -s cdspell;

# Enable some Bash 4 features when possible:
# * `autocd`, e.g. `**/qux` will enter `./foo/bar/baz/qux`
# * Recursive globbing, e.g. `echo **/*.txt`
for option in autocd globstar; do
	shopt -s "$option" 2> /dev/null;
done;

# Add tab completion for many Bash commands
if [ -f /etc/bash_completion ]; then
	source /etc/bash_completion;
fi;

# Enable tab completion for `g` by marking it as an alias for `git`
if type _git &> /dev/null && [ -f /usr/local/etc/bash_completion.d/git-completion.bash ]; then
	complete -o default -o nospace -F _git g;
fi;

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
[ -e "$HOME/.ssh/config" ] && complete -o "default" -o "nospace" -W "$(grep "^Host" ~/.ssh/config | grep -v "[?*]" | cut -d " " -f2- | tr ' ' '\n')" scp sftp ssh;

# Add Cargo to the path
. "$HOME/.cargo/env"

# Load nvm if installed
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Active fzf for fuzzy searching
[ -f ~/.fzf.bash ] && source ~/.fzf.bash

eval "$(zoxide init --cmd cd bash)"

# Fall back to systemd's user ssh-agent socket if no agent is already set
if [ -z "${SSH_AUTH_SOCK+x}" ] && [ -n "$XDG_RUNTIME_DIR" ] && [ -S "${XDG_RUNTIME_DIR}/openssh_agent" ]; then
	export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR}/openssh_agent"
fi
