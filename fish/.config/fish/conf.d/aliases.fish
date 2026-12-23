alias godoc-http='echo "Starting webserver on port: 6060" && godoc -http=:6060'

alias dc='docker compose'

alias gitlog='git log --oneline --all --graph'
alias git-add-ignore-whitespace='git diff -U0 -w --no-color --src-prefix=a/ --dst-prefix=b/ | git apply --cached --ignore-whitespace --unidiff-zero -'

alias myip="curl -sS https://ifconfig.io"

alias sshuttle_home='sshuttle --dns -r jumpbox 0.0.0.0/0'

alias local_http='echo "Serving files in current dir on http://localhost:8127/" && webfsd -F -i 127.0.0.1 -p 8127 -r ./'

# Copy stdin to clipboard
alias cb="fish_clipboard_copy"

# Copy contents of a file
function cbf
    cat "$argv[1]" | fish_clipboard_copy
end

# Copy SSH public key
alias cbssh="cbf ~/.ssh/id_rsa.pub"

# Copy current working directory
alias cbwd="pwd | fish_clipboard_copy"

# Copy most recent command in bash history
alias cbhs="cat $HISTFILE | tail -n 1 | fish_clipboard_copy"

function cert_info
    echo -n | openssl s_client -showcerts -servername "$argv[1]" -connect "$argv[1]":443 2>/dev/null | openssl x509 -inform pem -noout -text
end

alias userctl="systemctl --user"

alias brownnoise="sox -q -c 2 -r 32000 -n -d -D synth 12:00:00 brownnoise vol 0.5 tremolo 0.0625 50 fade t 3"

alias worldtime='curl -sS -H "x-rapidapi-host: world-time-api3.p.rapidapi.com" -H "x-rapidapi-key: $WORLDTIME_API_KEY" https://world-time-api3.p.rapidapi.com/ip | jq -r .datetime'

# Path of the dotfiles repo, found through the stowed nvim lockfile symlink
function __dotfiles_repo
    set -l lockfile (path resolve ~/.config/nvim/lazy-lock.json)
    git -C (path dirname $lockfile) rev-parse --show-toplevel
end

# Rebuild treesitter parsers whose revision no longer matches the installed nvim-treesitter.
# Lazy's build hook runs :TSUpdate asynchronously, so a headless +qa quits before it compiles;
# this waits for it instead. Stale parsers break the newer queries ("Impossible pattern").
function __nvim_ts_update
    nvim --headless "+lua require('nvim-treesitter').update():wait(10 * 60 * 1000)" +qa
end

# Pull dotfiles and restore nvim plugins and mason packages to their lockfile versions.
# Use on secondary machines; plugin updates happen on the main machine only.
function dotsync --description 'Pull dotfiles and restore nvim plugins and mason packages'
    set -l repo (__dotfiles_repo)
    or return

    git -C $repo pull --ff-only
    and nvim --headless "+Lazy! restore" +qa
    and __nvim_ts_update
    and nvim --headless "+MasonLockRestore" +qa
end

# Update nvim plugins and mason packages, then show the lockfile changes to commit.
# Use on the main machine; dotsync brings the other machines up to the same versions.
function dotupdate --description 'Update nvim plugins and mason packages'
    set -l repo (__dotfiles_repo)
    or return

    nvim --headless "+Lazy! sync" +qa
    and __nvim_ts_update
    and nvim --headless "+MasonLockUpdate" +qa
    and git -C $repo diff --stat -- nvim/.config/nvim/lazy-lock.json nvim/.config/nvim/mason-lock.json
end
